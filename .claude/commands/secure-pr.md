Run a fast pre-PR security check on this repository:
1. Use the `security-reviewer` subagent to inspect `app/controllers/` and `db/schema.sql`.
2. Summarize any multi-tenant IDOR risks or SQL injection bugs.
3. Propose the exact Rails fix without modifying `.env`.