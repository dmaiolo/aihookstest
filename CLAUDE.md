# Engineering & Security Guidelines (Ruby on Rails + Postgres)

## Stack
- Backend: Ruby on Rails API
- Database: PostgreSQL

## Mandatory Security Rules
1. **Multi-Tenant Isolation (NO IDORs):** Always scope ActiveRecord queries through `current_company` (e.g. `current_company.pay_stubs.find(params[:id])`). NEVER call `PayStub.find(...)` directly.
2. **Parameterized Queries Only:** Never concatenate or interpolate user input into SQL strings.
3. **Secrets Hygiene:** Never read or print `.env` files. Use `.env.example` for reference.