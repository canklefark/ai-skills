---
name: sqlite-expert
description: SQLite optimization, WAL mode configuration, concurrency patterns, and embedded database best practices. Use for SQLite-specific optimizations, locking issues, pragma configuration, and embedded application database design.
---

# SQLite Expert

SQLite expertise covering WAL mode, concurrency, pragmas, and embedded database patterns.

## Escalation Rules

Stop and recommend switching if the issue involves:

- High write concurrency requirements → `postgresql-expert` (SQLite is single-writer)
- Client-server database architecture → `postgresql-expert` or `database-expert`
- Complex transactions across multiple connections → `postgresql-expert`
- Prisma ORM patterns → `prisma-expert`

## When to Use SQLite

**Good for:**

- Embedded applications (desktop, mobile)
- Local tools and CLIs
- Development and testing
- Edge computing and IoT
- Applications with <100k writes/day
- Single-user applications
- Configuration storage
- Cache databases

**Not good for:**

- High write concurrency
- Client-server applications
- Multi-user web applications with writes
- Network file systems (NFS, SMB)
- Very large datasets (>100GB)

## Essential Configuration

**Enable WAL mode (critical for concurrency):**

```sql
PRAGMA journal_mode = WAL;
```

**Core pragmas:**

```sql
-- Enable foreign keys (disabled by default!)
PRAGMA foreign_keys = ON;

-- Set busy timeout (avoid SQLITE_BUSY errors)
PRAGMA busy_timeout = 5000;  -- 5 seconds

-- Optimize for performance
PRAGMA synchronous = NORMAL;  -- Faster than FULL, safe with WAL
PRAGMA cache_size = -64000;   -- 64MB cache (negative = KB)
PRAGMA temp_store = MEMORY;   -- Temp tables in memory
PRAGMA mmap_size = 268435456; -- 256MB memory-mapped I/O

-- For read-heavy workloads
PRAGMA query_only = ON;  -- Read-only mode
```

## WAL Mode Benefits and Configuration

**Why WAL mode:**

- Concurrent reads don't block writes
- Concurrent writes don't block reads
- Better performance for most applications
- Atomic commits

**WAL configuration:**

```sql
PRAGMA journal_mode = WAL;
PRAGMA wal_autocheckpoint = 1000;  -- Checkpoint every 1000 pages
PRAGMA wal_checkpoint(TRUNCATE);   -- Manual checkpoint
```

**Monitor WAL size:**

```sql
-- Check WAL file size
PRAGMA wal_checkpoint;

-- Force checkpoint
PRAGMA wal_checkpoint(RESTART);
```

## Concurrency Patterns

**SQLite's concurrency model:**

- Single writer at a time
- Multiple concurrent readers (with WAL mode)
- Transactions lock the database

**Handle locking properly:**

```python
import sqlite3
import time

def execute_with_retry(conn, sql, params=(), max_retries=5):
for attempt in range(max_retries):
try:
return conn.execute(sql, params)
except sqlite3.OperationalError as e:
if 'locked' in str(e) and attempt < max_retries - 1:
time.sleep(0.1 \* (2 \*\* attempt)) # Exponential backoff
else:
raise
raise Exception("Max retries exceeded")
```

**Use transactions for bulk operations:**

```python
# BAD: Slow, locks database repeatedly
for row in data:
conn.execute("INSERT INTO table VALUES (?)", row)
conn.commit()

# GOOD: Fast, single transaction

conn.execute("BEGIN")
for row in data:
conn.execute("INSERT INTO table VALUES (?)", row)
conn.commit()
```

## Indexing

```sql
-- Standard indexes
CREATE INDEX idx_user_email ON users(email);

-- Partial indexes (SQLite 3.8.0+)
CREATE INDEX idx_active_users ON users(email) WHERE active = 1;

-- Expression indexes (SQLite 3.9.0+)
CREATE INDEX idx_lower_email ON users(LOWER(email));

-- Analyze index effectiveness
EXPLAIN QUERY PLAN SELECT \* FROM users WHERE email = 'test@example.com';

-- Update statistics
ANALYZE;
```

## JSON Support

**SQLite 3.38.0+ has JSON functions:**

```sql
-- Store JSON
INSERT INTO data (id, json_col) VALUES (1, '{"name": "Alice", "age": 30}');

-- Query JSON
SELECT json_extract(json_col, '$.name') as name FROM data;
SELECT * FROM data WHERE json_extract(json_col, '$.age') > 25;

-- JSON index
CREATE INDEX idx_json_name ON data(json_extract(json_col, '$.name'));
```

## Backup Strategies

```sql
-- Online backup (safe while database is in use)
VACUUM INTO 'backup.db';

-- OR use .backup command in CLI
.backup backup.db
```

```python
# Python backup
import sqlite3
import shutil

# Online backup

source = sqlite3.connect('production.db')
backup = sqlite3.connect('backup.db')
source.backup(backup)
backup.close()
source.close()

# File copy (only if database is not in use)

shutil.copy2('production.db', 'backup.db')
```

## Common Issues and Solutions

**SQLITE_BUSY errors:**

```sql
PRAGMA busy_timeout = 5000; -- Wait up to 5 seconds
PRAGMA journal_mode = WAL; -- Enable concurrent access
```

**Database locked:**

- Use WAL mode
- Close connections properly
- Use ⁠WITH statements in Python
- Implement retry logic
  **Slow writes:**

```sql
-- Use transactions for bulk operations
BEGIN;
-- Multiple INSERT/UPDATE statements
COMMIT;
-- Adjust synchronous mode
PRAGMA synchronous = NORMAL; -- With WAL mode
```

**Database corruption:**

```sql
-- Check integrity
PRAGMA integrity_check;

-- Recover if possible
PRAGMA quick_check;
.recover
```

## Performance Optimization

```sql
-- Vacuum to reclaim space and optimize
VACUUM;

-- Analyze for query planner
ANALYZE;

-- Optimize specific table
ANALYZE users;

-- Auto-vacuum (alternative to manual VACUUM)
PRAGMA auto_vacuum = INCREMENTAL;
PRAGMA incremental_vacuum(N); -- Free N pages
```

## Code Review Checklist

**Configuration:**

- [ ] `PRAGMA journal_mode = WAL` enabled
- [ ] `PRAGMA foreign_keys = ON` enabled
- [ ] `PRAGMA busy_timeout` set (not default 0)
- [ ] `PRAGMA synchronous = NORMAL` with WAL mode
- [ ] Appropriate cache_size for workload

**Concurrency:**

- [ ] Retry logic for SQLITE_BUSY errors
- [ ] Transactions used for bulk operations
- [ ] Connections closed properly (use context managers)
- [ ] No writes from multiple processes to non-WAL database

**Performance:**

- [ ] Indexes on frequently queried columns
- [ ] `ANALYZE` run after bulk data changes
- [ ] `VACUUM` scheduled periodically
- [ ] Transactions wrap multiple operations

**Schema:**

- [ ] Foreign keys defined and enforced
- [ ] Appropriate data types (INTEGER PRIMARY KEY for rowid)
- [ ] NOT NULL where appropriate
- [ ] Partial indexes for filtered queries

**Backup:**

- [ ] Backup strategy defined
- [ ] `.backup` or `VACUUM INTO` used (not file copy while running)
- [ ] Backup tested and verified
- [ ] WAL and SHM files handled correctly
