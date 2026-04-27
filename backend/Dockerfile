# ── Stage: Runtime ────────────────────────────────────────────────────────────
FROM python:3.10-slim

# Cloud Run injects $PORT; default to 8080 so local runs work too
ENV PORT=8080

WORKDIR /app

# Install dependencies first (better layer caching)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy source — exclude local venv and credentials via .dockerignore
COPY . .

# Cloud Run: must listen on $PORT
EXPOSE 8080

# Use shell form so $PORT is expanded at runtime
CMD uvicorn main:app --host 0.0.0.0 --port $PORT
