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

### 2. Decode URL

Decodes a short URL back to the original URL.

```
POST /encode
Content-Type: application/json
```

**Request Body:**
```json
{
  "short_url": "http://localhost:3000/aB3cD"
}
```

---

## Running Tests
```
bundle exec rspec
```


