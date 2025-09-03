FROM python:3.11-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    netcat-traditional \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PORT=8000

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000

CMD bash -lc '\
  echo "Waiting for Redis at ${CHANNEL_REDIS_HOST:-redis}:${CHANNEL_REDIS_PORT:-6379}..." && \
  for i in $(seq 1 40); do nc -z "${CHANNEL_REDIS_HOST:-redis}" "${CHANNEL_REDIS_PORT:-6379}" && break || sleep 0.5; done && \
  echo "makemigrations..." && python manage.py makemigrations --noinput || true && \
  echo "migrate..." && python manage.py migrate --noinput && \
  echo "collectstatic..." && python manage.py collectstatic --noinput || true && \
  echo "Starting Daphne..." && daphne -b 0.0.0.0 -p 8000 core.asgi:application \
'