# UniDocVerse app image for a private-cloud server: the published Lite image (models, OCR, Python
# packages) with this checkout's code on top. Postgres, Ollama and HTTPS run in their own containers.
#
#   docker buildx build --platform linux/amd64 -f private-cloud/Dockerfile -t bommavj/unidocverse:<version>-cloud .
FROM node:20.19.5-slim AS dashboard
WORKDIR /app
COPY unidocverse-dashboard/package*.json ./
RUN npm ci --loglevel=error
COPY unidocverse-dashboard/ .
RUN npm run build -- --configuration=production --no-progress

FROM bommavj/unidocverse:v0.1.12-lite@sha256:9cde5d21e16cdb9020bd3530dbaa4b53bb319d136aa40080c4d5be20aa8497ca AS base

FROM base AS compiled
RUN rm -rf /build && mkdir /build
COPY unidocverse-service/app/ /build/app/
RUN cd /build && python -m compileall -q -b app && find app -name "*.py" -delete

# OCR, page-layout and question-routing models: the app has no internet access on a customer server
FROM base AS models
ENV HOME=/opt/models HF_HOME=/opt/models/huggingface
RUN mkdir -p $HOME
COPY private-cloud/bake-models.py /tmp/
RUN python /tmp/bake-models.py
RUN --network=none HF_HUB_OFFLINE=1 python /tmp/bake-models.py

FROM base
RUN rm -rf /app/app /app/migrations /app/unidocverse-dashboard /app/storage \
    && chmod -R a+rX /usr/local/flyway-* /app \
    && useradd --uid 10001 --no-create-home --home-dir /data udv \
    && mkdir -p /data/storage /data/logs && ln -s /data/storage /app/storage && ln -s /data/logs /app/logs && chown -R udv:udv /data
COPY --from=models /opt/models/ /opt/models/
COPY --from=models /app/models/easyocr/ /app/models/easyocr/
COPY --from=compiled /build/app/ /app/app/
COPY unidocverse-service/migrations/ /app/migrations/
COPY --from=dashboard /app/dist/unidocverse-dashboard/browser/ /app/dashboard/
COPY --chmod=755 private-cloud/app-entrypoint.sh /entrypoint.sh
# Everything the app writes (uploads, settings, keys) lives under HOME, so one volume holds it all
ENV HOME=/data UPLOAD_DIR=/data/storage/uploads PROCESSED_DIR=/data/storage/processed \
    FRONTEND_DIR=/tmp/dashboard HF_HOME=/opt/models/huggingface HF_HUB_OFFLINE=1 TRANSFORMERS_OFFLINE=1
USER udv
ENTRYPOINT ["/entrypoint.sh"]
