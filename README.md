# ShortLink

ShortLink is a simple URL shortening service implemented in Ruby on Rails. It allows you to encode long URLs into short, human-friendly URLs and decode them back to their original form.

## Features

- **Encode long URLs** to short URLs
- **Decode short URLs** back to the original URLs
- **Persistent storage** via SQLite3
- **Deterministic encoding** using Base62 with offset (same URL always produces the same short code)
- **API-only application** returning JSON responses
- **Idempotent encoding** - encoding the same URL multiple times returns the same short URL

## Live Deployment

The project is deployed and available at: **https://shortlink-floral-meadow-3342.fly.dev**

You can test the API endpoints directly using the deployment URL.

## Installation

### Prerequisites

- Ruby 3.1 or higher (Rails 8.1.1 requirement)
- Bundler gem
- SQLite3

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd shortlink
```

2. Install dependencies:
```bash
bundle install
```

3. Set up the database:
```bash
rails db:create
rails db:migrate
```

4. Start the Rails server:
```bash
rails server
```

The API will be available at `http://localhost:3000`

## API Documentation

### Encode URL

Encodes a long URL into a short URL.

**Endpoint:** `POST /encode`

**Request Body:**
```json
{
  "url": "https://codesubmit.io/library/react"
}
```

**Success Response (200 OK):**
```json
{
  "short_url": "https://shortlink-floral-meadow-3342.fly.dev/aB3cD"
}
```

*Note: The actual short URL will use the deployment domain when using the live API, or localhost when running locally.*

**Error Responses:**

- **400 Bad Request** - Missing URL parameter:
```json
{
  "error": "url is required"
}
```

- **422 Unprocessable Entity** - Validation error:
```json
{
  "error": "Validation error message"
}
```

**Example:**
```bash
# Using the live deployment
curl -X POST https://shortlink-floral-meadow-3342.fly.dev/encode \
  -H "Content-Type: application/json" \
  -d '{"url": "https://codesubmit.io/library/react"}'

# Or using localhost for local development
curl -X POST http://localhost:3000/encode \
  -H "Content-Type: application/json" \
  -d '{"url": "https://codesubmit.io/library/react"}'
```

### Decode URL

Decodes a short URL back to the original URL.

**Endpoint:** `POST /decode`

**Request Body:**
```json
{
  "short_url": "https://shortlink-floral-meadow-3342.fly.dev/aB3cD"
}
```

**Success Response (200 OK):**
```json
{
  "original_url": "https://codesubmit.io/library/react"
}
```

**Error Responses:**

- **400 Bad Request** - Missing short_url parameter:
```json
{
  "error": "short_url is required"
}
```

- **404 Not Found** - Short URL not found:
```json
{
  "error": "short_url not found"
}
```

- **500 Internal Server Error** - Decoding error:
```json
{
  "error": "Error message"
}
```

**Example:**
```bash
# Using the live deployment
curl -X POST https://shortlink-floral-meadow-3342.fly.dev/decode \
  -H "Content-Type: application/json" \
  -d '{"short_url": "https://shortlink-floral-meadow-3342.fly.dev/aB3cD"}'

# Or using localhost for local development
curl -X POST http://localhost:3000/decode \
  -H "Content-Type: application/json" \
  -d '{"short_url": "http://localhost:3000/aB3cD"}'
```

## How It Works

### Base62 Encoding

The service uses Base62 encoding (0-9, a-z, A-Z) to convert database IDs into short codes. The encoding includes a 100,000 offset to ensure all codes have a minimum length and appear non-trivial.

**Encoding Process:**
1. When a URL is encoded, it's stored in the database and receives an auto-incrementing ID
2. The ID is added to the offset (100,000)
3. The number is converted to Base62 representation
4. The short code is stored and returned as part of the short URL

**Decoding Process:**
1. The short code is extracted from the short URL
2. The Base62 code is converted back to a number
3. The offset is subtracted to get the original ID
4. The database record is retrieved using the ID

### Database Schema

The `short_urls` table contains:
- `id` - Primary key (auto-incrementing integer)
- `original_url` - The original long URL (text, required)
- `short_code` - The Base62 encoded short code (string, required, unique)
- `created_at` - Timestamp
- `updated_at` - Timestamp

### Idempotency

Encoding the same URL multiple times will always return the same short URL. The service uses `find_or_initialize_by` to check if a URL already exists before creating a new record.

## Flow Diagrams

### Encode Flow

```
┌────────┐
│ Client │
└───┬────┘
    │ POST /encode
    │ {url: "https://example.com"}
    ▼
┌─────────────┐
│ Controller  │
└───┬─────────┘
    │ Validate URL parameter
    │
    ├─ URL is blank? ──┐
    │                   │
    │ No                │ Yes
    │                   │
    ▼                   ▼
┌─────────────┐    ┌─────────────┐
│   Model     │    │   Return    │
│ find_or_    │    │ 400 Error   │
│ initialize_ │    └─────────────┘
│    by()     │
└───┬─────────┘
    │ Query Database
    │
    ├─ URL exists? ────┐
    │                   │
    │ Yes               │ No
    │                   │
    ▼                   ▼
┌─────────────┐    ┌─────────────┐
│ Return      │    │ INSERT new  │
│ existing    │    │ record      │
│ short_url   │    └───┬─────────┘
└─────────────┘        │ Get ID
                       │
                       ▼
                ┌─────────────┐
                │   Base62    │
                │   encode    │
                │ (ID + 100k) │
                └───┬─────────┘
                    │
                    ▼
            ┌─────────────┐
            │ UPDATE      │
            │ short_code  │
            └───┬─────────┘
                │
                ▼
        ┌─────────────┐
        │ Return      │
        │ short_url   │
        └─────────────┘
```

### Decode Flow

```
┌────────┐
│ Client │
└───┬────┘
    │ POST /decode
    │ {short_url: "http://domain/aB3cD"}
    ▼
┌─────────────┐
│ Controller  │
└───┬─────────┘
    │ Validate short_url parameter
    │
    ├─ short_url is blank? ──┐
    │                         │
    │ No                      │ Yes
    │                         │
    ▼                         ▼
┌─────────────┐        ┌─────────────┐
│ extract_code│        │   Return    │
│ (short_url) │        │ 400 Error   │
└───┬─────────┘        └─────────────┘
    │
    ▼
┌─────────────┐
│   Base62    │
│   decode    │
│ (code)      │
└───┬─────────┘
    │ Convert Base62 → number
    │ Subtract offset (100,000)
    │ Return ID
    ▼
┌─────────────┐
│   Model     │
│  find_by    │
│    (id)     │
└───┬─────────┘
    │ SELECT from Database
    │
    ├─ Record found? ────┐
    │                     │
    │ Yes                  │ No
    │                      │
    ▼                      ▼
┌─────────────┐    ┌─────────────┐
│ Return      │    │   Return    │
│ original_url│    │ 404 Error   │
└─────────────┘    └─────────────┘
```

### System Architecture Flow

```
                    ┌──────────────┐
                    │ Client       │
                    │ Request      │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │   Endpoint?   │
                    └───┬───────┬───┘
                        │       │
            POST /encode │       │ POST /decode
                        │       │
        ┌───────────────┘       └───────────────┐
        │                                        │
        ▼                                        ▼
┌───────────────┐                      ┌───────────────┐
│  Encode Flow  │                      │  Decode Flow  │
└───────┬───────┘                      └───────┬───────┘
        │                                        │
        ▼                                        ▼
┌───────────────┐                      ┌───────────────┐
│ Validate URL  │                      │ Validate      │
└───────┬───────┘                      │ short_url     │
        │                               └───────┬───────┘
        ├─ Invalid? ──┐                         │
        │             │                         ├─ Invalid? ──┐
        │ No          │ Yes                     │             │
        │             │                         │ No          │ Yes
        ▼             ▼                         ▼             ▼
┌───────────────┐ ┌──────────┐    ┌───────────────┐ ┌──────────┐
│ Check if URL  │ │ Return   │    │ Extract       │ │ Return  │
│ exists in DB  │ │ 400      │    │ short_code    │ │ 400     │
└───────┬───────┘ └──────────┘    └───────┬───────┘ └──────────┘
        │                                  │
        ├─ Exists? ──┐                     │
        │            │                     │     │
        │ Yes        │ No                   │     │
        │            │                     │     │
        ▼            ▼                     ▼     ▼
┌───────────────┐ ┌───────────────┐ ┌───────────────┐ ┌──────────┐
│ Return        │ │ Save to DB    │ │ Base62        │ │ Return  │
│ existing      │ │ Get ID        │ │ Decode to ID  │ │ 404     │
│ short_url     │ └───────┬───────┘ └───────┬───────┘ └──────────┘
└───────────────┘         │                  │
                          ▼                  │
                  ┌───────────────┐          │
                  │ Base62 Encode │          │
                  │ (ID + 100k)   │          │
                  └───────┬───────┘          │
                          │                  │
                          ▼                  │
                  ┌───────────────┐          │
                  │ Update        │          │
                  │ short_code    │          │
                  └───────┬───────┘          │
                          │                  │
                          ▼                  │
                  ┌───────────────┐          │
                  │ Return        │          │
                  │ short_url     │          │
                  └───────────────┘          │
                                             │
                                             ▼
                                    ┌───────────────┐
                                    │ Lookup in DB  │
                                    └───────┬───────┘
                                            │
                                            ├─ Found? ──┐
                                            │           │
                                            │ Yes       │ No
                                            │           │
                                            ▼           ▼
                                    ┌───────────────┐ ┌──────────┐
                                    │ Return        │ │ Return  │
                                    │ original_url  │ │ 404     │
                                    └───────────────┘ └──────────┘
```

## Testing

The project uses RSpec for testing. Run the test suite with:

```bash
bundle exec rspec
```

### Test Coverage

The test suite includes **42 test examples** covering:

- **Encode endpoint:**
  - Successfully encodes URLs
  - Returns the same short URL for duplicate URLs (idempotency)
  - Handles missing URL parameter (400 error)
  - Handles empty string and whitespace-only URLs
  - Handles different URL formats (http/https, query params, fragments)
  - Produces different short URLs for different original URLs
  - Validates short URL format includes base URL

- **Decode endpoint:**
  - Successfully decodes short URLs
  - Handles missing short_url parameter (400 error)
  - Handles empty string and whitespace-only short_urls
  - Returns 404 for unknown short URLs
  - Handles short URLs with different base URLs
  - Handles trailing slashes in short URLs
  - Returns 500 error for invalid base62 characters
  - Handles malformed short URLs gracefully

- **Base62 service:**
  - Encodes and decodes numbers correctly
  - Produces non-trivial codes using offset
  - Is deterministic
  - Applies offset correctly
  - Handles offset boundary cases
  - Handles large numbers
  - Handles zero and edge cases
  - Round-trip testing for various numbers

- **Model validations:**
  - Original URL presence validation
  - Short code presence and uniqueness validation
  - Database constraint enforcement

- **Integration tests:**
  - Full encode/decode flow with multiple URLs
  - Idempotency across multiple requests
  - Base62 offset verification
  - Rapid sequential operations

## Project Structure

```
shortlink/
├── app/
│   ├── controllers/
│   │   └── short_urls_controller.rb    # Handles encode/decode requests
│   ├── models/
│   │   └── short_url.rb                # ShortUrl model with validations
│   └── services/
│       └── base62.rb                   # Base62 encoding/decoding logic
├── config/
│   └── routes.rb                       # API routes
├── db/
│   └── schema.rb                       # Database schema
├── spec/
│   ├── models/
│   │   └── short_url_spec.rb           # Model validation tests
│   ├── requests/
│   │   ├── encode_spec.rb              # Encode endpoint tests
│   │   ├── decode_spec.rb              # Decode endpoint tests
│   │   └── integration_spec.rb         # Integration tests
│   └── services/
│       └── base62_spec.rb              # Base62 service tests
└── README.md
```

## Technology Stack

- **Ruby on Rails 8.1.1** - Web framework
- **SQLite3** - Database
- **RSpec** - Testing framework
- **Puma** - Web server

## Security Considerations

This section documents potential attack vectors and security considerations for the ShortLink service.

### Identified Attack Vectors

#### 1. **Server-Side Request Forgery (SSRF)**
**Risk:** Attackers could submit URLs pointing to internal services (e.g., `http://localhost:8080/admin`, `http://127.0.0.1/internal-api`), potentially exposing internal infrastructure.

**Mitigation:**
- Implement URL validation to block private IP ranges (127.0.0.1, 10.x.x.x, 192.168.x.x, etc.)
- Whitelist allowed URL schemes (only `http://` and `https://`)
- Use a URL validation library to check for malicious patterns
- Consider implementing URL sanitization before storage

#### 2. **Malicious URL Redirection**
**Risk:** Shortened URLs could redirect users to phishing sites, malware, or other malicious content.

**Mitigation:**
- Implement URL reputation checking (integrate with services like Google Safe Browsing API)
- Add content warnings for suspicious URLs
- Maintain a blacklist of known malicious domains
- Log all redirects for security monitoring

#### 3. **Denial of Service (DoS) / Rate Limiting**
**Risk:** Attackers could flood the service with encode/decode requests, exhausting server resources.

**Mitigation:**
- Implement rate limiting per IP address (e.g., using `rack-attack` gem)
- Add request throttling to prevent abuse
- Implement CAPTCHA for suspicious activity patterns
- Monitor and alert on unusual traffic patterns

#### 4. **Database Exhaustion**
**Risk:** Attackers could submit a large number of unique URLs, filling up the database.

**Mitigation:**
- Implement rate limiting (as above)
- Add database size monitoring and alerts
- Consider implementing URL length limits
- Implement cleanup policies for old/unused short URLs

#### 5. **Short Code Enumeration / Brute Force**
**Risk:** Attackers could attempt to guess or enumerate short codes to discover encoded URLs.

**Mitigation:**
- The Base62 offset (100,000) provides some protection by making codes non-sequential
- Consider implementing access logging and monitoring for suspicious decode patterns
- For sensitive URLs, consider adding optional authentication or expiration
- Monitor for unusual decode request patterns

#### 6. **Input Validation**
**Risk:** Malformed or extremely long URLs could cause issues.

**Mitigation:**
- Validate URL format using Rails validators or URI parsing
- Implement maximum URL length limits (e.g., 2048 characters)
- Sanitize and normalize URLs before storage
- Rails' ActiveRecord provides SQL injection protection, but ensure all user inputs are properly validated

#### 7. **Information Disclosure**
**Risk:** Error messages might leak sensitive information about the system.

**Mitigation:**
- Generic error messages are already implemented (e.g., "short_url not found" instead of detailed stack traces)
- Ensure production error handling doesn't expose internal details
- Use Rails' environment-based error handling

### Current Security Posture

The current implementation includes:
- ✅ Basic input validation (presence checks)
- ✅ Generic error messages
- ✅ SQL injection protection (via ActiveRecord)
- ✅ Unique constraint on short codes

**Recommended Enhancements:**
- ⚠️ Add URL format validation
- ⚠️ Implement rate limiting
- ⚠️ Add SSRF protection
- ⚠️ Implement URL reputation checking for production use

## Scalability Considerations

This section documents scalability challenges and potential solutions for scaling the ShortLink service.

### Current Implementation Limitations

#### 1. **Database Scalability**

**SQLite Limitations:**
- SQLite is not designed for high-concurrency write operations
- Single-file database can become a bottleneck
- Limited to single-server deployments
- No built-in replication support

**Solution:**
- Migrate to PostgreSQL or MySQL for production
- Implement database connection pooling
- Use read replicas for decode operations (reads are more frequent than writes)
- Consider database sharding by short code prefix or hash

#### 2. **Collision Handling**

**Current Approach:**
The current implementation uses auto-incrementing database IDs with Base62 encoding. This approach has the following characteristics:

**Advantages:**
- No collisions possible with auto-incrementing IDs (database guarantees uniqueness)
- Deterministic encoding (same URL always produces same short code via `find_or_initialize_by`)
- Simple and reliable for single-database scenarios

**Potential Issues at Scale:**
- **Database ID Exhaustion:** With a 100,000 offset, the first short code starts at ID 1 (encoded as offset + 1). Integer overflow becomes a concern at very large scales (2^63 for 64-bit integers).
- **Multi-Database Scenarios:** If using database sharding or multiple databases, auto-incrementing IDs could collide across shards.

**Scalability Solutions:**

1. **For Single Database:**
   - Current approach works well up to billions of URLs
   - Monitor ID growth and plan for migration before approaching limits
   - Consider using BigInt (64-bit) for ID columns

2. **For Distributed Systems (Multiple Databases/Shards):**
   - **Option A: Shard by Short Code Prefix**
     - Partition databases by the first character(s) of the short code
     - Use consistent hashing to route requests
     - Each shard maintains its own ID sequence
   
   - **Option B: UUID + Base62 Encoding**
     - Generate UUIDs instead of auto-incrementing IDs
     - Encode UUID to Base62 (longer codes, but globally unique)
     - Trade-off: Longer short codes (22 characters vs current ~6-7)
   
   - **Option C: Distributed ID Generation**
     - Use services like Twitter Snowflake or database sequences with shard IDs
     - Combine shard ID + sequence number for globally unique IDs
     - Encode the combined ID to Base62

3. **Collision Detection (Defensive):**
   - Even with auto-incrementing IDs, add collision detection as a safety measure
   - If a short code already exists (shouldn't happen), retry with next ID
   - Log collisions for monitoring

#### 3. **Performance Optimization**

**Caching Strategy:**
- Implement Redis caching for frequently accessed short URLs
- Cache decode operations (short_code → original_url) with TTL
- Use cache warming for popular URLs
- Consider CDN caching for decode endpoints

**Database Indexing:**
- Current implementation has unique index on `short_code` ✅
- Consider adding index on `original_url` if lookup by original URL becomes common
- Monitor query performance and add indexes as needed

**Load Balancing:**
- Use multiple application servers behind a load balancer
- Ensure stateless application design (current implementation is stateless ✅)
- Use sticky sessions only if necessary (not required for current API)

#### 4. **Concurrent Request Handling**

**Current State:**
- Rails with Puma handles concurrent requests well
- SQLite may become a bottleneck under high write concurrency

**Solutions:**
- Migrate to PostgreSQL/MySQL for better concurrency
- Implement database connection pooling
- Use background jobs for non-critical operations
- Consider async processing for analytics/logging

#### 5. **Storage Growth**

**Challenges:**
- Database size grows linearly with number of URLs
- Old/unused short URLs accumulate over time

**Solutions:**
- Implement URL expiration policies (optional TTL on short URLs)
- Archive old URLs to cold storage
- Implement cleanup jobs for expired URLs
- Monitor database size and plan capacity

### Scaling Roadmap

**Phase 1 (Current - Small Scale):**
- ✅ SQLite with auto-incrementing IDs
- ✅ Single server deployment
- ✅ Basic validation and error handling

**Phase 2 (Medium Scale - Thousands of URLs/sec):**
- Migrate to PostgreSQL
- Add Redis caching layer
- Implement rate limiting
- Add monitoring and logging

**Phase 3 (Large Scale - Millions of URLs/sec):**
- Database sharding by short code prefix
- Read replicas for decode operations
- CDN integration for popular URLs
- Distributed ID generation if needed
- Horizontal scaling of application servers

**Phase 4 (Very Large Scale):**
- Multi-region deployment
- Global load balancing
- Advanced caching strategies
- Analytics and usage tracking
- URL expiration and cleanup automation

### Notes

The current implementation is designed for the challenge requirements and is **not built for production-scale deployment**. For production use, the recommendations above should be implemented based on actual traffic patterns and requirements.

## License
MIT License
