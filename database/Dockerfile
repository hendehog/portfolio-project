# syntax=docker/dockerfile:1
FROM postgres:16-alpine

COPY init.sql /docker-entrypoint-initdb.d/01-init.sql

USER root

RUN chown postgres:postgres /docker-entrypoint-initdb.d/01-init.sql \
    && chmod 0644 /docker-entrypoint-initdb.d/01-init.sql

USER postgres
