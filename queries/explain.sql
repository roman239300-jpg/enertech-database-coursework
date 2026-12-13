-- 1
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM course_core.payments WHERE paid_on = DATE '2025-03-15';
-- 2
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM course_core.claims WHERE approved_amount IS NOT NULL AND approved_on = DATE '2025-03-15';
-- 3
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM course_core.documents WHERE to_tsvector('russian',note) @@ plainto_tsquery('russian','повторная');
