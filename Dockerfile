FROM python:3.10.14-slim

RUN apt-get update
RUN apt-get install -y make libpq-dev git

RUN python3 -m pip install pipx
RUN python3 -m pipx ensurepath
RUN apt install -y python3-venv
RUN pipx install poetry==1.8.3
ENV PATH="${PATH}:/root/.local/bin"

RUN mkdir -p /app
WORKDIR /app

COPY pyproject.toml poetry.lock /app/

RUN poetry config virtualenvs.create false

COPY . /app
RUN make install
