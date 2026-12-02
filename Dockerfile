FROM python:3.10-slim
ENV DEBIAN_FRONTEND=noninteractive

ENV DOCKER=true \
    GIT_PYTHON_REFRESH=quiet \
    PIP_NO_CACHE_DIR=1

RUN apt update && \
    apt install -y --no-install-recommends \
        curl libcairo2 git ffmpeg \
        libavcodec-dev libavutil-dev libavformat-dev libswscale-dev libavdevice-dev \
        gcc python3-dev


RUN curl -sL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs

RUN rm -rf /var/lib/apt/lists /var/cache/apt/archives /tmp/*

COPY . /Legacy

WORKDIR /Legacy



RUN pip install --no-warn-script-location --no-cache-dir -r requirements.txt

EXPOSE 8080

RUN mkdir /data

CMD ["sh", "-c", "python3 -c \"import os, json; json.dump({'api_id': int(os.environ.get('API_ID', 0)), 'api_hash': os.environ.get('API_HASH', ''), 'string_session': os.environ.get('STRING_SESSION', '')}, open('config.json', 'w'))\" && python3 -c \"import pathlib; p=pathlib.Path('legacy/modules/loader.py'); p.write_text(p.read_text().replace('mods.xdesai.top', 'mods.hikariatama.ru'))\" && python3 -m legacy --no-web"]
