FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000

CMD ["sh", "-c", "\
  for i in $(seq 1 30); do \
    if python manage.py migrate --noinput; then break; fi; \
    if [ \"$i\" -eq 30 ]; then echo 'Database migration failed'; exit 1; fi; \
    echo \"migrate failed, retry $i/30 in 5s...\"; sleep 5; \
  done; \
  exec gunicorn myproject.wsgi:application \
    --bind 0.0.0.0:8000 \
    --workers 3 \
    --threads 2 \
    --timeout 60 \
    --access-logfile - \
    --error-logfile - \
"]
