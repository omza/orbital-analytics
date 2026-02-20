FROM python:3.11-slim

RUN apt-get update && apt-get install -y \
    build-essential \
    libpq-dev \
    curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/dagster

ENV PYTHONPATH=/opt/dagster

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY dagster_project/ ./dagster_project/

CMD ["dagster", "dev", "-h", "0.0.0.0", "-p", "3001", "-w", "dagster_project/workspace.yaml"]