-- Сколько согласовано, получено и осталось получить по каждому объекту?
WITH balances AS (
 SELECT project_id, project_name, approved_amount, paid_amount, outstanding
 FROM course_core.v_claim_summary WHERE approved_amount IS NOT NULL
)
SELECT project_id, project_name, SUM(approved_amount) AS approved,
 SUM(paid_amount) AS received, SUM(outstanding) AS outstanding
FROM balances GROUP BY project_id, project_name ORDER BY outstanding DESC, project_id;
