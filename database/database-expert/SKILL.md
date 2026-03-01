---
name: database-expert
description: Database performance optimization, schema design, query analysis, and connection management across PostgreSQL, Redis, Prisma, and SQLite. Use for general database architecture decisions, schema design, normalization, indexing strategy, and routing to specific database experts.
---

# Database Expert

General database expertise covering architecture decisions, schema design, and performance patterns. Routes to specific experts for deep optimization work.

## Escalation Rules

Route to specialized skill when the issue is specific to:

- PostgreSQL internals (MVCC, vacuum, advanced indexing, PgBouncer) → `postgresql-expert`
- Redis data structures, eviction, pub/sub → `redis-expert`
- Prisma schema, migrations, ORM patterns → `prisma-expert`
- SQLite WAL, locking, embedded patterns → `sqlite-expert`

Continue here for: schema design, normalization, general indexing, cross-database architecture, connection management basics.

## Schema Design Principles

- Normalize to 3NF by default, denormalize intentionally for performance
- Foreign key constraints always defined and enforced
- Choose appropriate data types - avoid TEXT for short strings, avoid FLOAT for money
- Every table needs a primary key
- Add `NOT NULL` unless null is genuinely meaningful
- Default values on new columns for safe migrations
- Name consistently - pick snake_case or camelCase, never mix

## Indexing Strategy

- Index columns used in WHERE, JOIN, and ORDER BY
- Composite index column order: most selective first, unless serving ORDER BY
- Covering indexes include all SELECT columns to avoid table lookups
- Partial indexes for filtered queries (e.g. `WHERE status = 'active'`)
- Too many indexes hurt write performance - audit regularly
- Always create indexes concurrently in production

## Connection Management

- Connection pooling is essential for PostgreSQL (~9MB per connection)
- Pool size formula: `(cores * 2) + effective_spindle_count` as a starting point
- Always release connections in error paths, not just happy paths
- Set connection timeouts - never wait indefinitely
- Monitor idle connections - they still consume resources

## Transaction Principles

- Keep transactions as short as possible
- Never do external calls (HTTP, email) inside a transaction
- Choose isolation level intentionally - don't default to SERIALIZABLE everywhere
- Implement retry logic for deadlocks
- Rollback on all error paths

## Migration Safety

- Test migrations on production-sized data before deploying
- New columns need default values or be nullable
- Never rename columns directly - add new, migrate data, drop old
- Drop columns in a separate deployment after code no longer references them
- Use `CREATE INDEX CONCURRENTLY` to avoid table locks

## Code Review Checklist

**Schema:**

- [ ] Proper normalization unless intentionally denormalized
- [ ] Foreign key constraints defined
- [ ] Appropriate data types chosen
- [ ] `NOT NULL` where appropriate
- [ ] Default values on new columns
- [ ] Consistent naming convention

**Queries:**

- [ ] No `SELECT *` in production code
- [ ] Pagination on all list queries
- [ ] Batch operations for bulk inserts/updates
- [ ] No N+1 queries
- [ ] Query timeouts configured
- [ ] Indexes match query patterns

**Connections:**

- [ ] Connection pooling configured and sized correctly
- [ ] Connections released in error paths
- [ ] Transaction boundaries clearly defined
- [ ] No long-running transactions
- [ ] Deadlock retry logic implemented

**Migrations:**

- [ ] Tested on production-sized data
- [ ] Rollback plan exists
- [ ] Zero-downtime strategy for large tables
- [ ] Index creation uses CONCURRENTLY
- [ ] No destructive changes in same deploy as code changes

## Common Issues

| Issue                | First Step                              |
| -------------------- | --------------------------------------- |
| Slow query           | Check query plan with EXPLAIN ANALYZE   |
| Too many connections | Check pool config, idle connections     |
| N+1 queries          | Check ORM query logs                    |
| Migration timeout    | Test data volume, use CONCURRENTLY      |
| Deadlock             | Log and retry, review transaction order |
| Growing table size   | Check for bloat, missing cleanup jobs   |
