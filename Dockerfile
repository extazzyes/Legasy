FROM python:3.10-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV DOCKER=true
ENV GIT_PYTHON_REFRESH=quiet
ENV PIP_NO_CACHE_DIR=1

RUN apt update && \
    apt install -y --no-install-recommends \
    curl libcairo2 git ffmpeg \
    libavcodec-dev libavutil-dev libavformat-dev libswscale-dev libavdevice-dev \
    gcc python3-dev

RUN curl -sL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs

RUN rm -rf /var/lib/apt/lists /var/cache/apt/archives /tmp/*

COPY . /legacy
WORKDIR /legacy

RUN pip install --no-warn-script-location --no-cache-dir -r requirements.txt

EXPOSE 8080
RUN mkdir /data

CMD ["sh", "-c", "rm -rf /data/config*.json legacy/__pycache__ legacy/modules/__pycache__ && python3 -c \"import os, json; json.dump({'api_id': int(os.environ.get('API_ID', 0)), 'api_hash': os.environ.get('API_HASH', ''), 'string_session': os.environ.get('STRING_SESSION', ''), 'legacy.modules.loader': {'MODULES_REPO': 'https://mods.hikariatama.ru/'}}, open('/data/config.json', 'w'))\" && python3 -m legacy --no-web"]
