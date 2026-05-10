-- Выполняется при первом запуске пустого тома данных (docker-entrypoint-initdb.d).

CREATE TABLE IF NOT EXISTS app_meta (
    id          SERIAL PRIMARY KEY,
    note        TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO app_meta (note) VALUES ('initialized');
