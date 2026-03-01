---
name: redis-expert
description: Redis data structures, caching strategies, TTL management, eviction policies, persistence, and performance patterns. Use for Redis-specific optimizations, cache design, session storage, rate limiting, pub/sub, and real-time features.
---

# Redis Expert

Redis expertise covering data structures, caching patterns, TTL management, and performance optimization.

## Escalation Rules

Stop and recommend switching if the issue involves:

- PostgreSQL query optimization → `postgresql-expert`
- Application database design → `database-expert`
- Prisma ORM patterns → `prisma-expert`

## Data Structure Selection

**Choose the right structure:**

| Use Case      | Structure     | Why                                   |
| ------------- | ------------- | ------------------------------------- |
| Simple value  | String        | Simplest, atomic operations           |
| Object/entity | Hash          | Group related fields, partial updates |
| Unique items  | Set           | O(1) membership, set operations       |
| Sorted items  | Sorted Set    | Leaderboards, time-series, ranges     |
| Queue/stack   | List          | FIFO/LIFO operations                  |
| Cache         | String + TTL  | Automatic expiration                  |
| Session       | Hash + TTL    | Structured session data               |
| Rate limiting | String + INCR | Atomic counters                       |

## String Operations

```redis
# Basic operations
SET key value
GET key
SETEX key 3600 value  # Set with TTL
SETNX key value       # Set if not exists

# Counters
INCR counter
INCRBY counter 5
DECR counter

# Multiple operations (single round trip)
MSET key1 val1 key2 val2
MGET key1 key2
```

## Hash Operations

```redis
# Store object
HSET user:1000 name "Alice" email "alice@example.com" age 30
HGET user:1000 name
HGETALL user:1000
HMGET user:1000 name email

# Partial updates
HSET user:1000 age 31

# Atomic operations
HINCRBY user:1000 login_count 1

# Check field existence
HEXISTS user:1000 email

# Get all fields or values
HKEYS user:1000
HVALS user:1000
```

## Set Operations

```redis
# Add members
SADD tags:123 "redis" "database" "cache"

# Check membership (O(1))
SISMEMBER tags:123 "redis"

# Remove members
SREM tags:123 "cache"

# Set operations
SINTER set1 set2      # Intersection
SUNION set1 set2      # Union
SDIFF set1 set2       # Difference

# Random member (useful for sampling)
SRANDMEMBER tags:123
SPOP tags:123         # Remove and return random
```

## Sorted Set Operations

```redis
# Add members with scores
ZADD leaderboard 100 "alice" 250 "bob" 175 "charlie"

# Get by rank
ZRANGE leaderboard 0 9          # Top 10 (lowest to highest)
ZREVRANGE leaderboard 0 9       # Top 10 (highest to lowest)
ZREVRANGE leaderboard 0 9 WITHSCORES

# Get by score
ZRANGEBYSCORE leaderboard 100 200
ZCOUNT leaderboard 100 200      # Count in range

# Increment score
ZINCRBY leaderboard 10 "alice"

# Get rank
ZRANK leaderboard "alice"       # 0-indexed position
ZREVRANK leaderboard "alice"    # Reverse rank

# Remove by rank or score
ZREMRANGEBYRANK leaderboard 0 9
ZREMRANGEBYSCORE leaderboard 0 100
```

## List Operations

```redis
# Push (queue/stack)
LPUSH queue "task1"       # Push left
RPUSH queue "task2"       # Push right

# Pop
LPOP queue                # Pop left (FIFO with RPUSH)
RPOP queue                # Pop right (FIFO with LPUSH)

# Blocking pop (for worker queues)
BLPOP queue 5             # Wait up to 5 seconds

# Get range
LRANGE queue 0 -1         # Get all
LRANGE queue 0 9          # Get first 10

# Trim (limit list size)
LTRIM queue 0 999         # Keep only first 1000 items
```

## TTL Management

```redis
# Set TTL at creation
SETEX cache:key 3600 "value"
HSET session:123 user_id 456
EXPIRE session:123 1800

# Check TTL
TTL key                   # Seconds remaining (-1 = no expiry, -2 = doesn't exist)
PTTL key                  # Milliseconds remaining

# Remove TTL
PERSIST key

# Update TTL
EXPIRE key 7200

# Set expiry at specific time
EXPIREAT key 1735689600   # Unix timestamp
```

> **Critical rule:** Always set TTL on cache keys. Never store without expiry unless it's permanent data.

## Caching Patterns

### Cache-aside pattern

```python
def get_user(user_id):
    # Try cache first
    cached = redis.get(f"user:{user_id}")
    if cached:
        return json.loads(cached)

    # Cache miss - fetch from DB
    user = db.query("SELECT * FROM users WHERE id = ?", user_id)

    # Store in cache with TTL
    redis.setex(f"user:{user_id}", 3600, json.dumps(user))
    return user
```

### Cache invalidation

```python
def update_user(user_id, data):
    # Update database
    db.execute("UPDATE users SET ... WHERE id = ?", user_id, data)

    # Invalidate cache
    redis.delete(f"user:{user_id}")
```

### Cache warming

```python
def warm_cache():
    popular_users = db.query("SELECT * FROM users WHERE popular = true")
    pipe = redis.pipeline()
    for user in popular_users:
        pipe.setex(f"user:{user['id']}", 3600, json.dumps(user))
    pipe.execute()
```

## Session Storage

```python
# Store session
redis.hset(f"session:{session_id}", mapping={
    "user_id": 123,
    "username": "alice",
    "role": "admin"
})
redis.expire(f"session:{session_id}", 3600)

# Get session
session_data = redis.hgetall(f"session:{session_id}")

# Update session activity
redis.expire(f"session:{session_id}", 3600)  # Refresh TTL
```

## Rate Limiting

### Fixed window

```python
def is_rate_limited(user_id, limit=100, window=60):
    key = f"rate:{user_id}:{int(time.time() // window)}"
    current = redis.incr(key)
    if current == 1:
        redis.expire(key, window)
    return current > limit
```

### Sliding window (more accurate)

```python
def check_rate_limit(user_id, limit=100, window=60):
    key = f"rate:{user_id}"
    now = time.time()
    pipe = redis.pipeline()

    # Remove old entries
    pipe.zremrangebyscore(key, 0, now - window)

    # Count recent requests
    pipe.zcard(key)

    # Add current request
    pipe.zadd(key, {str(now): now})
    pipe.expire(key, window)

    results = pipe.execute()
    request_count = results[1]

    return request_count < limit
```

## Pub/Sub Patterns

```python
# Publisher
redis.publish("notifications", json.dumps({"type": "alert", "message": "..."}))

# Subscriber
pubsub = redis.pubsub()
pubsub.subscribe("notifications")

for message in pubsub.listen():
    if message['type'] == 'message':
        data = json.loads(message['data'])
        handle_notification(data)
```

## Pipelining and Batching

Use pipelines for multiple operations:

```python
# BAD: Multiple round trips
for i in range(1000):
    redis.set(f"key:{i}", f"value:{i}")

# GOOD: Single round trip
pipe = redis.pipeline()
for i in range(1000):
    pipe.set(f"key:{i}", f"value:{i}")
pipe.execute()
```

## Eviction Policies

Configure based on use case:

```conf
# In redis.conf or via CONFIG SET
maxmemory 2gb
maxmemory-policy allkeys-lru
```

Policy options:

- `noeviction` - Return errors when memory limit reached (default)
- `allkeys-lru` - Evict least recently used keys (good for cache)
- `allkeys-lfu` - Evict least frequently used keys
- `volatile-lru` - Evict LRU keys with TTL set (good for mixed workload)
- `volatile-ttl` - Evict keys with shortest TTL first
- `allkeys-random` - Random eviction

> **Recommendation:** Use `allkeys-lru` for pure cache, `volatile-lru` for mixed cache + persistent data.

## Persistence Options

### RDB (snapshots)

- Point-in-time snapshots
- Compact, fast restarts
- Potential data loss on crash

```conf
# redis.conf
save 900 1      # Save after 900s if 1+ keys changed
save 300 10     # Save after 300s if 10+ keys changed
save 60 10000   # Save after 60s if 10000+ keys changed
```

### AOF (append-only file)

- Log every write operation
- Better durability
- Larger files, slower restarts

```conf
appendonly yes
appendfsync everysec  # Good balance (default)
# appendfsync always  # Slow, maximum durability
# appendfsync no      # Fast, less durable
```

> **Recommendation:** Use AOF with `appendfsync everysec` for important data, RDB only for pure cache.

## Performance Tips

**Use pipelining:**

- Batch multiple commands
- Reduces network round trips
- 10-100x faster for bulk operations

**Avoid KEYS in production:**

```redis
# BAD: Blocks Redis while scanning all keys
KEYS user:*

# GOOD: Iterative, non-blocking
SCAN 0 MATCH user:* COUNT 100
```

**Monitor slow commands:**

```redis
SLOWLOG GET 10
CONFIG SET slowlog-log-slower-than 10000
CONFIG SET slowlog-log-slower-than 10000  # Log commands taking >10ms
```

**Use connection pooling:**

```python
# Use redis-py connection pool
pool = redis.ConnectionPool(host='localhost', port=6379, max_connections=10)
redis_client = redis.Redis(connection_pool=pool)
```

**Monitor performance:**

```redis
INFO stats
INFO memory
INFO commandstats

# Real-time monitoring
MONITOR  # Use sparingly - impacts performance
```

## Common Patterns

### Distributed Lock

```python
def acquire_lock(lock_name, timeout=10):
    lock_key = f"lock:{lock_name}"
    identifier = str(uuid.uuid4())

    # SET with NX (not exists) and EX (expiry)
    acquired = redis.set(lock_key, identifier, nx=True, ex=timeout)
    return identifier if acquired else None

def release_lock(lock_name, identifier):
    lock_key = f"lock:{lock_name}"

    # Only release if we own the lock
    lua_script = """
    if redis.call("get", KEYS[1]) == ARGV[1] then
        return redis.call("del", KEYS[1])
    else
        return 0
    end
    """
    redis.eval(lua_script, 1, lock_key, identifier)
```

### Leaderboard

```python
# Add score
redis.zadd("leaderboard", {user_id: score})

# Get top 10
top_10 = redis.zrevrange("leaderboard", 0, 9, withscores=True)

# Get user rank
rank = redis.zrevrank("leaderboard", user_id)

# Get user score
score = redis.zscore("leaderboard", user_id)
```

### Recent items list

```python
def add_recent_item(user_id, item_id, max_items=100):
    key = f"recent:{user_id}"
    pipe = redis.pipeline()
    pipe.lpush(key, item_id)
    pipe.ltrim(key, 0, max_items - 1)
    pipe.expire(key, 86400)  # 24 hours
    pipe.execute()
```

### Counting unique visitors

```python
# Use HyperLogLog for memory-efficient counting
redis.pfadd("visitors:2024-02-22", *user_ids)
count = redis.pfcount("visitors:2024-02-22")

# Merge multiple days
redis.pfmerge("visitors:week", "visitors:2024-02-22", "visitors:2024-02-23")
```

## Lua Scripts for Atomic Operations

**Why Lua:**

- Atomic execution
- Reduce round trips
- Complex logic server-side

### Example - Atomic rate limiter

```lua
local key = KEYS[1]
local limit = tonumber(ARGV[1])
local window = tonumber(ARGV[2])
local now = tonumber(ARGV[3])

redis.call('ZREMRANGEBYSCORE', key, 0, now - window)
local count = redis.call('ZCARD', key)

if count < limit then
    redis.call('ZADD', key, now, now)
    redis.call('EXPIRE', key, window)
    return 1
else
    return 0
end
```

```python
# Use the script
rate_limit_script = redis.register_script(lua_script)
allowed = rate_limit_script(keys=["rate:user:123"], args=[100, 60, time.time()])
```

## Code Review Checklist

### Data Structure Selection

- [ ] Correct data structure for use case (String/Hash/Set/Sorted Set/List)
- [ ] Hash used for objects (not multiple String keys)
- [ ] Sorted Set used for rankings/leaderboards
- [ ] Sets used for unique collections

### TTL Management

- [ ] TTL set on all cache keys
- [ ] TTL appropriate for data freshness requirements
- [ ] TTL refreshed on session access
- [ ] No infinite TTL on temporary data

### Performance

- [ ] Pipelining used for bulk operations
- [ ] `SCAN` used instead of `KEYS` in production
- [ ] Connection pooling configured
- [ ] No blocking operations in request path

### Caching

- [ ] Cache invalidation strategy defined
- [ ] Cache-aside pattern implemented correctly
- [ ] Cache key naming convention consistent
- [ ] Cache stampede prevention (locking/probabilistic early expiry)

### Eviction

- [ ] `maxmemory` configured appropriately
- [ ] Eviction policy matches use case (`allkeys-lru` for cache)
- [ ] Memory usage monitored
- [ ] Important keys have TTL set (for `volatile-*` policies)

### Persistence

- [ ] RDB or AOF enabled if data is important
- [ ] `appendfsync everysec` for balanced durability
- [ ] Backup strategy defined
- [ ] Disaster recovery tested

### Security

- [ ] `requirepass` set in production
- [ ] Redis not exposed to public internet
- [ ] TLS enabled for sensitive data
- [ ] ACLs configured (Redis 6+)

### Patterns

- [ ] Distributed locks use `SET NX EX` with unique identifier
- [ ] Lua scripts used for atomic multi-step operations
- [ ] Rate limiting implemented correctly
- [ ] Pub/Sub only for fire-and-forget messages (not reliable delivery)
