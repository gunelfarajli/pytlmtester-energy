FROM python:3.10-slim

RUN apt-get update && apt-get install -y \
    git \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY ./pytLMtester /app

RUN pip install --no-cache-dir -r pytlm/requirements.txt
RUN pip install --no-cache-dir pynguin==0.19.0
RUN pip install --no-cache-dir codecarbon ecologits
RUN pip install --no-cache-dir urllib3==1.26.15
RUN pip install --no-cache-dir regex astunparse python-gitlab
RUN pip install --no-cache-dir regex astunparse python-gitlab autopep8

RUN ln -s /app/pytlm /app/pynguin

RUN mkdir -p /emissions /modules /results

COPY run.sh /app/run.sh
RUN chmod +x /app/run.sh

CMD ["bash", "/app/run.sh"]
