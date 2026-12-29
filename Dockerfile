FROM python:3.11-slim

WORKDIR /app

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

# Install curl and unzip to retrieve the published model release
RUN apt-get update && apt-get install -y --no-install-recommends curl unzip \
    && rm -rf /var/lib/apt/lists/*

# Install application dependencies
COPY requirements-serve.txt .
RUN pip install --no-cache-dir -r requirements-serve.txt

# Install CPU-only PyTorch
RUN pip install --no-cache-dir torch \
    --index-url https://download.pytorch.org/whl/cpu

# Copy backend and model source code
COPY app/ ./app/
COPY src/ ./src/

# Download the trained model from the public GitHub release
RUN mkdir -p models && \
    curl -fL https://github.com/niharika45/ticketrouter/releases/download/model-v1.0.0/ticketrouter-model-v1.zip \
    -o /tmp/ticketrouter-model-v1.zip && \
    unzip -o /tmp/ticketrouter-model-v1.zip -d models && \
    rm /tmp/ticketrouter-model-v1.zip && \
    test -f models/config.json && \
    test -f models/model.pt && \
    test -f models/featurizer.json

# Render provides PORT at runtime
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
