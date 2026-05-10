# syntax=docker/dockerfile:1
# ── Builder: только requirements → кеш слоя пока зависимости не изменились ───
FROM python:3.12-alpine AS builder

WORKDIR /build

COPY requirements.txt .
RUN python -m venv /opt/venv \
    && /opt/venv/bin/pip install --no-cache-dir --upgrade pip \
    && /opt/venv/bin/pip install --no-cache-dir -r requirements.txt


# ── Runtime: Alpine без компиляторов, приложение под непривилегированным user ──
FROM python:3.12-alpine AS runtime

RUN addgroup -g 1001 -S app \
    && adduser -u 1001 -S app -G app -h /app -s /sbin/nologin

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH"

COPY --from=builder /opt/venv /opt/venv

COPY --chown=app:app ./ ./

USER app

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
