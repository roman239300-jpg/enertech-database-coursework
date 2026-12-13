-- Вопрос 1: Сколько согласовано, получено и осталось получить по каждому объекту?
WITH balances AS (
 SELECT project_id, project_name, approved_amount, paid_amount, outstanding
 FROM course_mart.v_claim_summary WHERE approved_amount IS NOT NULL
)
SELECT project_id, project_name, SUM(approved_amount) AS approved,
 SUM(paid_amount) AS received, SUM(outstanding) AS outstanding
FROM balances GROUP BY project_id, project_name ORDER BY outstanding DESC, project_id;

-- Вопрос 2: По каким заявкам не хватает документов?
SELECT claim_id, project_name, doc_count, 4-doc_count AS missing_count
FROM course_mart.v_claim_summary WHERE doc_count < 4 ORDER BY missing_count DESC, claim_id;

-- Вопрос 3: Какие собственники имеют наибольший остаток к получению?
WITH totals AS (
 SELECT contractor_id, MAX(contractor_name) AS contractor_name, SUM(outstanding) AS outstanding
 FROM course_mart.v_claim_summary WHERE approved_amount IS NOT NULL GROUP BY contractor_id
), ranked AS (
 SELECT contractor_id, contractor_name, outstanding, DENSE_RANK() OVER (ORDER BY outstanding DESC) AS place
 FROM totals
)
SELECT contractor_id, contractor_name, outstanding, place FROM ranked
WHERE place <= 5 ORDER BY place, contractor_id;

-- Вопрос 4: Как менялись количество заявок и оцененный ущерб по месяцам?
SELECT to_char(incident_on,'YYYY-MM') AS month, COUNT(*) AS claims_count,
 SUM(assessed_amount) AS damage
FROM course_mart.v_claim_summary GROUP BY to_char(incident_on,'YYYY-MM') ORDER BY month;

-- Вопрос 5: Какие заявки превышают средний размер ущерба для своего типа техники?
SELECT a.claim_id, a.type_name, a.assessed_amount
FROM course_mart.v_claim_summary a
WHERE a.assessed_amount > (
 SELECT AVG(b.assessed_amount) FROM course_mart.v_claim_summary b WHERE b.type_id=a.type_id
) ORDER BY a.assessed_amount DESC, a.claim_id;
