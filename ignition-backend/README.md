# ignition-backend

Simple Node.js + Express starter backend for Ignition Coworking.

## Run

1. Copy `.env.example` to `.env`
2. Install dependencies with `npm install`
3. Start dev server with `npm run dev`

## Endpoints

- `GET /` - server info
- `GET /api/health` - health check

## MySQL support

- MySQL client is configured via `mysql2`.
- Connection pool setup is in `config/database.js`.
- Set DB credentials in `.env` (`DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`).
- Database design doc: `docs/database-structure.md`
