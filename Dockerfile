FROM postgres:16-alpine


ENV POSTGRES_DB=balikche_db
ENV POSTGRES_USER=balikche
ENV POSTGRES_PASSWORD=balikche_pwd

COPY table_arch.sql /docker-entrypoint-initdb.d/01-schema-and-data.sql

EXPOSE 5432