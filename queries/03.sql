-- Какие собственники имеют наибольший остаток к получению?
WITH totals AS (
 SELECT contractor_id, MAX(contractor_name) AS contractor_name, SUM(outstanding) AS outstanding
 FROM course_core.v_claim_summary WHERE approved_amount IS NOT NULL GROUP BY contractor_id
), ranked AS (
 SELECT contractor_id, contractor_name, outstanding, DENSE_RANK() OVER (ORDER BY outstanding DESC) AS place
 FROM totals
)
SELECT contractor_id, contractor_name, outstanding, place FROM ranked
WHERE place <= 5 ORDER BY place, contractor_id;
