-- db/schema.sql (PostgreSQL)
CREATE TABLE companies (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL
);

CREATE TABLE pay_stubs (
  id BIGSERIAL PRIMARY KEY,
  company_id BIGINT NOT NULL REFERENCES companies(id),
  employee_id BIGINT NOT NULL,
  employee_name TEXT NOT NULL,
  gross_cents INTEGER NOT NULL,
  ssn_last4 VARCHAR(4) NOT NULL,
  pay_date DATE NOT NULL
);
CREATE INDEX idx_pay_stubs_company_id ON pay_stubs(company_id);