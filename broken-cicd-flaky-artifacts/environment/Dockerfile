FROM python:3.12.8-slim-bookworm

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash=5.2.15-2+b7 \
    coreutils=9.1-1 \
    tar=1.34+dfsg-1.2+deb12u1 \
    gzip=1.12-1 \
    && rm -rf /var/lib/apt/lists/*

COPY . /app/

RUN chmod +x /app/build_artifact.sh /app/deploy.sh /app/run_pipeline.sh

CMD ["bash"]
