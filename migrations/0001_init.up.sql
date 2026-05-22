BEGIN;

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE tenants (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name        TEXT NOT NULL UNIQUE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE services (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id   UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    name        TEXT NOT NULL,
    config      JSONB NOT NULL,
    status      TEXT NOT NULL CHECK (status IN ('pending','active','failed','deprovisioned')),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (tenant_id, name)
);

CREATE INDEX services_status_idx ON services(status);
CREATE INDEX services_tenant_idx ON services(tenant_id);

CREATE TABLE provisioning_tasks (
    id            UUID PRIMARY KEY,
    service_id    UUID NOT NULL REFERENCES services(id) ON DELETE CASCADE,
    status        TEXT NOT NULL CHECK (status IN ('queued','processing','complete','failed')),
    attempts      INT NOT NULL DEFAULT 0,
    error         TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    completed_at  TIMESTAMPTZ
);

CREATE INDEX provisioning_tasks_service_idx ON provisioning_tasks(service_id);
CREATE INDEX provisioning_tasks_status_idx ON provisioning_tasks(status);

CREATE TABLE routes (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    service_id    UUID NOT NULL REFERENCES services(id) ON DELETE CASCADE,
    domain        TEXT NOT NULL,
    path_prefix   TEXT NOT NULL DEFAULT '/',
    methods       TEXT[] NOT NULL DEFAULT ARRAY['GET','POST','PUT','DELETE','PATCH'],
    backend_host  TEXT NOT NULL,
    backend_port  INT  NOT NULL CHECK (backend_port BETWEEN 1 AND 65535),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX routes_domain_idx ON routes(domain);
CREATE INDEX routes_service_idx ON routes(service_id);

CREATE TABLE certificates (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    service_id  UUID NOT NULL REFERENCES services(id) ON DELETE CASCADE,
    domain      TEXT NOT NULL,
    expires_at  TIMESTAMPTZ NOT NULL,
    auto_renew  BOOLEAN NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX certificates_domain_idx ON certificates(domain);
CREATE INDEX certificates_expires_idx ON certificates(expires_at);

CREATE TABLE audit_log (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    actor        TEXT NOT NULL,
    action       TEXT NOT NULL,
    resource_id  UUID,
    metadata     JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX audit_log_actor_idx ON audit_log(actor);
CREATE INDEX audit_log_created_idx ON audit_log(created_at DESC);

COMMIT;
