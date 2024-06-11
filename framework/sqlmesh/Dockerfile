FROM python:3.10.14-slim

RUN apt-get update
RUN apt-get install -y make libpq-dev git

RUN pip install psycopg2-binary
RUN pip install sqlmesh==0.95.3
RUN pip install sqlmesh[trino]
