FROM capcr.azurecr.io/bi-factory/base:4
ENV SHELL /bin/bash

ARG APP

COPY root_file.py /app/root_file.py

# database connection query runner
COPY framework/project_wrapper/py_db_query.py /app/$APP/scripts/py_db_query.py

COPY $APP/ /app/$APP/

WORKDIR /app/$APP/
