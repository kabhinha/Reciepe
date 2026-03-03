FROM python:3.12-alpine3.20

COPY ./requirements.txt /tmp/requirements.txt
COPY ./requirements.dev.txt /tmp/requirements.dev.txt
COPY ./scripts /scripts
COPY . /app

WORKDIR /app
EXPOSE 8000

ARG DEV=false

# 1) Base system deps
RUN apk add --no-cache \
    ca-certificates \
    zlib-dev \
    jpeg-dev \
    libjpeg-turbo \
    postgresql-client \
  && update-ca-certificates

# 2) Python venv + deps
RUN python -m venv /py && \
    /py/bin/pip install --upgrade pip setuptools wheel && \
    apk add --no-cache --virtual .tmp-build-deps \
        build-base postgresql-dev musl-dev linux-headers && \
    /py/bin/pip install -r /tmp/requirements.txt && \
    if [ "$DEV" = "true" ]; then \
        /py/bin/pip install -r /tmp/requirements.dev.txt ; \
    fi && \
    apk del .tmp-build-deps && \
    rm -rf /tmp

# 3) User creation (conditional HOME only in DEV)
RUN if [ "$DEV" = "true" ]; then \
        adduser -D -h /home/django-user django-user && \
        mkdir -p /home/django-user && \
        chown -R django-user:django-user /home/django-user ; \
    else \
        adduser -D -H django-user ; \
    fi && \
    chmod -R +x /scripts

# HOME only in DEV
ENV PATH="/scripts:/py/bin:$PATH"
USER django-user

CMD ["run.sh"]