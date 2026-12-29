# Multi-Tenancy Guide

## When to Use

Any B2B SaaS where each customer (organization, university, company) needs isolated data.

## Strategy: Row-Level Security (RLS)

Single database, shared schema, `TenantId` column on every table.

### Why RLS over separate databases?

| Approach | Pros | Cons |
|----------|------|------|
| **Separate DB per tenant** | Full isolation, easy backup/restore per tenant | Expensive, hard to manage migrations, connection pooling nightmare |
| **Separate schema per tenant** | Good isolation, same DB | Migration complexity, dynamic schema routing |
| **RLS (shared schema)** | Simple, cost-effective, easy migrations | Must be rigorous about filtering, noisy neighbor risk |

For most projects, **RLS is the right default**. Switch to separate DBs only when regulatory requirements demand it.

## Implementation Checklist

### 1. Every Entity Has TenantId

```csharp
public abstract class BaseEntity
{
    public Guid Id { get; set; }
    public Guid TenantId { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
}
```

**No exceptions.** If an entity doesn't have `TenantId`, it's a bug.

### 2. Tenant Resolution Middleware

Resolve tenant from the request before any data access:

```text
Request → TenantMiddleware → Resolve TenantId → Set in context → Continue
```

Where the tenant can come from:

| Source | Example | Can you trust it? |
|--------|---------|-------------------|
| **JWT claim** (default) | `tenant_id` in the access token | Yes, once the token's signature is verified |
| **Subdomain** | `acme.app.com` | No, the caller chooses it |
| **Path** | `/api/tenants/{id}/...` | No, the caller chooses it |
| **Header** | `X-Tenant-Id: <guid>` | No, the caller chooses it |

**Check a tenant the caller chose against the signed-in user's memberships on every request**, before setting it in context. If the user isn't a member, return 403 and log it as a security event. Without this check, anyone can read another tenant's data by changing a header.

### 3. Global Query Filter

In EF Core, apply a global filter so every query is automatically scoped:

```csharp
modelBuilder.Entity<Course>()
    .HasQueryFilter(e => e.TenantId == _currentTenant.Id);
```

This catches the query where a developer forgot to filter. It only works inside EF Core, so it does **not** cover:

- Raw SQL: `ExecuteSql`, `SqlQuery`, Dapper, a `psql` session
- Queries that call `IgnoreQueryFilters()`
- Inserts, and anything else that connects to the database

The database policy in the next step covers those.

### 4. Row-Level Security Policy

PostgreSQL applies the policy to every query from the app's role, whichever tool sent it. Add it to each tenant table in a migration:

```sql
ALTER TABLE "Courses" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Courses" FORCE ROW LEVEL SECURITY; -- the table's owner too

-- USING also checks the rows you insert or update.
-- No tenant set means no rows, not all rows.
CREATE POLICY tenant_isolation ON "Courses"
  USING ("TenantId" = nullif(current_setting('app.tenant_id', true), '')::uuid);
```

The app connects as a role that can't skip the policy. Superusers and roles with `BYPASSRLS` always skip it:

```sql
CREATE ROLE app_user LOGIN NOSUPERUSER NOBYPASSRLS; -- set its password outside the migration
GRANT SELECT, INSERT, UPDATE, DELETE ON "Courses" TO app_user;
```

Set the tenant each time EF Core opens a connection, so a pooled connection never keeps the previous request's tenant:

```csharp
public class TenantConnectionInterceptor(ICurrentTenant tenant) : DbConnectionInterceptor
{
    public override void ConnectionOpened(DbConnection connection, ConnectionEndEventData data)
    {
        using var command = CreateCommand(connection);
        command.ExecuteNonQuery();
    }

    public override async Task ConnectionOpenedAsync(
        DbConnection connection, ConnectionEndEventData data, CancellationToken ct = default)
    {
        await using var command = CreateCommand(connection);
        await command.ExecuteNonQueryAsync(ct);
    }

    private DbCommand CreateCommand(DbConnection connection)
    {
        var command = connection.CreateCommand();
        command.CommandText = "SELECT set_config('app.tenant_id', @tenant, false)";
        var parameter = command.CreateParameter();
        parameter.ParameterName = "tenant";
        parameter.Value = tenant.Id?.ToString() ?? "";
        command.Parameters.Add(parameter);
        return command;
    }
}

// Registration
builder.Services.AddScoped<TenantConnectionInterceptor>();
builder.Services.AddDbContext<AppDbContext>((services, options) => options
    .UseNpgsql(connectionString)
    .AddInterceptors(services.GetRequiredService<TenantConnectionInterceptor>()));
```

- Code that opens its own connection must set `app.tenant_id` itself. If it forgets, it gets no rows.
- Behind PgBouncer in transaction mode, a session setting can reach another request. Set it inside each transaction instead, with `true` as the last argument of `set_config`.
- Cross-tenant admin reports and data migrations use a separate role with `BYPASSRLS`, never the app's role.

### 5. Tenant Scoping in Every Layer

| Layer | How |
|-------|-----|
| **API** | Middleware resolves tenant, sets in scoped service |
| **Application** | Handlers receive tenant from DI, pass to repositories |
| **Infrastructure** | EF global query filter + explicit checks on write |
| **Database** | Row-level security policy on every tenant table |
| **External services** | Prefix keys/buckets with tenant (Redis: `tenant:{id}:...`, MinIO: `tenant-{id}`) |

### 6. Cross-Tenant Prevention

- **Never** expose an API that lists data across tenants (except super-admin)
- **Always** validate that the resource belongs to the current tenant on update/delete
- **Audit** cross-tenant access attempts (log as security event)

## External Service Isolation

| Service | Isolation Strategy |
|---------|-------------------|
| PostgreSQL | Row-level security policy + global query filter on TenantId |
| Redis | Key prefix: `tenant:{tenantId}:...` (see [Cache Key Convention](../conventions/performance.md#cache-key-convention)) |
| MinIO/S3 | Bucket per tenant: `tenant-{tenantId}` |
| Qdrant | Collection per course (already tenant-scoped via course ownership) |
| ClickHouse | TenantId column in every event table |

## Testing Multi-Tenancy

Critical tests to write:

1. **Tenant A cannot see Tenant B's data** — Create data for two tenants, query as each, verify isolation
2. **Missing TenantId fails** — Requests without tenant context should be rejected (401/403)
3. **Write operations validate tenant** — Updating a resource from another tenant should fail
4. **A tenant the user doesn't belong to is refused** — Send another tenant's ID in the header, subdomain or path; expect 403
5. **The policy works without EF** — Connect as the app's role and run raw SQL: only the current tenant's rows come back, no rows without a tenant, and inserting a row for another tenant fails
