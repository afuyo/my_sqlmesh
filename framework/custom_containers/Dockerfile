FROM capcr.azurecr.io/bi-factory/subscriber-image:dev

ARG APP
ARG COMMIT

ENV COMMIT=$COMMIT
ENV APP=$APP

COPY $APP/queries /app/templates/queries 
