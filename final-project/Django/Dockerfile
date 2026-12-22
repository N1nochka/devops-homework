FROM python:3.12-slim
WORKDIR /app
COPY app/ .
RUN pip install --no-cache-dir django gunicorn 'psycopg[binary]'
EXPOSE 8000
CMD ["gunicorn", "myproject.wsgi:application", "--bind", "0.0.0.0:8000"]
