FROM python:3.12-slim
RUN apt-get update && apt-get install -y --no-install-recommends pandoc libreoffice-writer poppler-utils && rm -rf /var/lib/apt/lists/*
WORKDIR /pkg
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
# Mount the downloaded dataset at /pkg/data/raw/WiFI_and_MQTT (see data/README_DATA.md)
CMD ["bash", "run_all.sh"]
