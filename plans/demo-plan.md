# Auth Service Migration Plan

> **Goal:** Migrate legacy auth to FastAPI with JWT tokens

---

## Architecture

```mermaid
graph TD
    A[Client] -->|HTTP| B[NGINX]
    B -->|/api/v2/*| C[FastAPI Gateway]
    C -->|JWT verify| D[Auth Service]
    C -->|Proxy| E[Legacy App]
    D -->|Read/Write| F[(PostgreSQL)]
    E -->|Read| F
```

## Sequence

```mermaid
sequenceDiagram
    participant C as Client
    participant G as API Gateway
    participant A as Auth Service
    participant L as Legacy App
    C->>G: POST /api/v2/login
    G->>A: Validate credentials
    A->>A: Generate JWT
    A-->>G: Token + refresh
    G-->>C: 200 + cookies
    C->>G: GET /api/v2/user
    G->>G: Verify JWT
    G->>L: Proxy request
    L-->>G: User data
    G-->>C: 200 + payload
```

## Tasks

| # | Task | File | Est |
|---|------|------|-----|
| 1 | Create `User` model | `models/user.py` | 10m |
| 2 | Add password hashing | `utils/crypto.py` | 15m |
| 3 | Build `/login` endpoint | `routes/auth.py` | 20m |
| 4 | Add JWT middleware | `middleware/auth.py` | 25m |
| 5 | Write tests | `tests/test_auth.py` | 30m |

## Rollout

1. Deploy Auth Service to staging
2. Run integration tests
3. Enable phased traffic shift (10% → 50% → 100%)
4. Monitor error rates for 24h
5. Decommission legacy auth endpoints

## Risks

- **Password hash migration** — legacy uses bcrypt, new uses Argon2. Need dual-verify during transition.
- **Session invalidation** — old sessions won't have JWTs. Force re-login or map sessions.
