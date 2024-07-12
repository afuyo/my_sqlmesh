FROM python:3.10.14-slim

RUN apt-get update
RUN apt-get install -y make libpq-dev git

RUN pip install psycopg2-binary
RUN pip install sqlmesh==0.110.1
RUN pip install sqlmesh[trino]
RUN pip install pyyaml==6.0.1
RUN pip install pre-commit==3.7.1

RUN mkdir -p /app
COPY . /app
