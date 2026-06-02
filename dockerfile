# Stage 1: Builder
FROM python:3.9-slim AS builder

WORKDIR /app

# Install dependencies into a separate location
COPY requirements.txt .

RUN pip install --no-cache-dir --prefix=/install  -r requirements.txt

# Stage 2: Runtime
FROM python:3.9-slim

WORKDIR /app

# Copy only installed packages from builder
COPY --from=builder /install /usr/local

# Copy application code
COPY . .

EXPOSE 8501

CMD ["streamlit", "run", "app.py", "--server.address=0.0.0.0"]