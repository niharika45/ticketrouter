FROM python:3.11-slim

WORKDIR /app

RUN apt-get update && apt-get install -y curl unzip && rm -rf /var/lib/apt/lists/*

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

COPY requirements-serve.txt .
RUN pip install --no-cache-dir -r requirements-serve.txt

RUN pip install --no-cache-dir \
    torch --index-url https://download.pytorch.org/whl/cpu

COPY app/ ./app/
COPY src/ ./src/

# Download the trained model from the published GitHub release
RUN mkdir -p models && \
    curl -fL \
    https://github.com/niharika45/ticketrouter/releases/download/model-v1.0.0/ticketrouter-model-v1.zip \
    -o /tmp/model.zip && \
    python -c "import zipfile; zipfile.ZipFile('/tmp/model.zip').extractall('models')" && \
    rm /tmp/model.zip

CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
