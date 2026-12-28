FROM python:3.12-alpine3.25

RUN apk upgrade --no-cache \
    && addgroup -S app \
    && adduser -S -G app app

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY --chown=app:app app ./app

ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
USER app
RUN python -c "from app.main import app; r=app.test_client().get('/health'); assert r.status_code == 200 and r.json['status'] == 'ok'"
RUN gunicorn --check-config app.main:app

EXPOSE 8080
CMD ["gunicorn", "-b", "0.0.0.0:8080", "app.main:app"]
