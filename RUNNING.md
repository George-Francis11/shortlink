# Running ShortLink Locally

This document describes how to run the ShortLink service locally.

---

## Requirements

- Ruby >= 3.3
- Bundler
- SQLite3

Ruby versions can be managed using `mise || asdf || any other method you prefer`.

---

## Setup

### 1. Install dependencies

```bash
bundle install
```

### 2. Setup database

```
bin/rails db:setup
```

### 3. Running the Server

```
bin/rails s
```

The API will be available at:
```
http://localhost:3000
```

---

## Available Endpoints

### 1. Encode

Encodes a long URL into a short URL.

```
POST /encode
Content-Type: application/json
```

**Request Body:**
```json
{
  "url": "https://codesubmit.io/library/react"
}
```

**Success Response (200 OK):**
```json
{
  "short_url": "http://localhost:3000/aB3cD"
}
```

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

### 2. Decode URL

Decodes a short URL back to the original URL.

```
POST /decode
Content-Type: application/json
```

**Request Body:**
```json
{
  "short_url": "http://localhost:3000/aB3cD"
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

---

## Running Tests

Run the test suite with:

```bash
bundle exec rspec
```

The test suite includes comprehensive coverage of:
- Encode endpoint (success cases, error handling, idempotency)
- Decode endpoint (success cases, error handling, edge cases)
- Base62 service (encoding/decoding, offset handling, edge cases)
- Model validations
- Integration tests

## Live Deployment

The service is also deployed and available at: **https://shortlink-floral-meadow-3342.fly.dev**

You can test the API using the deployment URL instead of localhost.


