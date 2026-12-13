\set ON_ERROR_STOP on
\encoding UTF8
\pset pager off
\ir ddl/01_schema.sql
\ir data/02_seed.sql
\ir ddl/03_view.sql
\ir validation/guard_core.sql
\ir ddl/04_function.sql
\o validation/function_tests.txt
\ir validation/function_assert.sql
\o
-- Обновляем статистику до создания дополнительных индексов.
ANALYZE course_core.payments;
ANALYZE course_core.claims;
ANALYZE course_core.documents;
\o validation/explain_before.txt
\ir queries/explain.sql
\o
\ir ddl/05_indexes.sql
\o validation/explain_after.txt
\ir queries/explain.sql
\o
\ir mart/06_star.sql
\ir validation/guard_mart.sql
\o validation/check_results.txt
\ir validation/checks.sql
\o
\o validation/business_results.txt
\ir queries/all.sql
\o
\o validation/mart_results.txt
\ir mart/07_queries.sql
\o
