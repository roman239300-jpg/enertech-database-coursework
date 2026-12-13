-- Как менялись количество заявок и оцененный ущерб по месяцам?
SELECT to_char(incident_on,'YYYY-MM') AS month, COUNT(*) AS claims_count,
 SUM(assessed_amount) AS damage
FROM course_core.v_claim_summary GROUP BY to_char(incident_on,'YYYY-MM') ORDER BY month;
