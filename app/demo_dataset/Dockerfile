FROM postgres:18

ENV POSTGRES_DB=recipe_demo

COPY recipe_demo.sql /docker-entrypoint-initdb.d/01-init.sql