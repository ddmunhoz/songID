FROM python:3.12.7-slim-bookworm as builder

RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .

RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

RUN SITE_PACKAGES=$(python3 -c 'import site; print(site.getsitepackages()[0])') && \
    sed -i '/@deprecated("Use recognize method instead of recognize_song")/d' "$SITE_PACKAGES/shazamio/api.py"

FROM python:3.12.7-slim-bookworm
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH"

RUN groupadd -r appgroup && useradd -l -r -g appgroup appuser
RUN mkdir -p /app/logs && chown -R appuser:appgroup /app
WORKDIR /app

COPY --from=builder /opt/venv /opt/venv
COPY --chown=appuser:appgroup . .

USER appuser
CMD ["python3", "songId.py"]

#debug
#ENTRYPOINT ["/bin/sh", "-c", "while true; do sleep 100000000; done"]
