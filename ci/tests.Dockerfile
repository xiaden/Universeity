# Test runner for the Mana Compose check (.forge/testing/pre.yaml): the full
# suite with the PostgreSQL-marked tests, as .github/workflows/validation.yml's
# test-postgres job runs it. Not a published image.
FROM python:3.13-bookworm@sha256:13fd93ea124518ab0c504b2eabd13e11d22706a958c82c0091b0399f22c2f82f
ARG APT_PROXY
ARG PYPI_INDEX_URL
ARG PYPI_TRUSTED_HOST
# ffmpeg for the real media branches; the PostgreSQL 17 client tools (pg_dump,
# psql) must match the postgres:17 service for the backup/restore tests.
RUN printf 'Acquire::http::Proxy "%s";\nAcquire::https::Proxy "%s";\n' "$APT_PROXY" "$APT_PROXY" > /etc/apt/apt.conf.d/99mana-proxy \
    && apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl ffmpeg \
    && install -d /usr/share/postgresql-common/pgdg \
    && curl -fsSLo /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc https://www.postgresql.org/media/keys/ACCC4CF8.asc \
    && echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt bookworm-pgdg main" > /etc/apt/sources.list.d/pgdg.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends postgresql-client-17 \
    && rm -rf /var/lib/apt/lists/* /etc/apt/apt.conf.d/99mana-proxy
WORKDIR /app
COPY . /app
RUN python -m pip install --no-cache-dir --index-url "$PYPI_INDEX_URL" --trusted-host "$PYPI_TRUSTED_HOST" -e ".[dev]"
ENV UMD_TEST_POSTGRES=true \
    UMD_PG_HOST=127.0.0.1 \
    UMD_PG_PORT=5432 \
    UMD_PG_BIN=/usr/lib/postgresql/17/bin \
    PYTHONDONTWRITEBYTECODE=1
