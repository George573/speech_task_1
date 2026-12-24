#!/usr/bin/env bash
# Сборка с нуля во временном контейнере: схема, данные, запросы, CSV, дамп и проверка восстановления.
set -euo pipefail
cd "$(dirname "$0")/.."
C="speech-build-$$"
docker run -d --name "$C" -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=speech postgres:17-bookworm >/dev/null
trap 'docker rm -f "$C" >/dev/null' EXIT
until docker exec "$C" pg_isready -h 127.0.0.1 -U postgres -d speech >/dev/null 2>&1; do sleep 1; done
q() { docker exec -i "$C" psql -U postgres -d "${DB:-speech}" -v ON_ERROR_STOP=1 -q "$@"; }
q < sql/01_schema.sql
q < sql/02_data.sql
q -P footer=off < sql/03_queries.sql > docs/query_results.txt

rm -f data/*.csv
for t in $(q -Atc "SELECT tablename FROM pg_tables WHERE schemaname='public' ORDER BY 1"); do
  q -c "COPY (SELECT * FROM $t ORDER BY 1,2) TO STDOUT CSV HEADER" > "data/$t.csv"
done
docker exec "$C" pg_dump -U postgres --no-owner --no-privileges speech > dump/speech_ontology.sql

q -c "CREATE DATABASE restore_check"
DB=restore_check q < dump/speech_ontology.sql >/dev/null
count="SELECT (SELECT count(*) FROM systems)||'/'||(SELECT count(*) FROM benchmark_results)"
a=$(q -Atc "$count"); b=$(DB=restore_check q -Atc "$count")
[ "$a" = "$b" ] || { echo "restore mismatch $a != $b"; exit 1; }

q -At -F'|' -c "SELECT table_name, column_name, data_type FROM information_schema.columns WHERE table_schema='public' ORDER BY table_name, ordinal_position" > erd/columns.txt
q -At -F'|' -c "SELECT c.conrelid::regclass, a.attname, c.contype, COALESCE(c.confrelid::regclass::text,'')
  FROM pg_constraint c JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=ANY(c.conkey)
  WHERE c.connamespace='public'::regnamespace AND c.contype IN ('p','f') ORDER BY 1,3,2" > erd/keys.txt
echo "OK: systems/results = $a, tables = $(ls data/*.csv | wc -l)"
