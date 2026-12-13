-- Какие заявки превышают средний размер ущерба для своего типа техники?
SELECT a.claim_id, a.type_name, a.assessed_amount
FROM course_core.v_claim_summary a
WHERE a.assessed_amount > (
 SELECT AVG(b.assessed_amount) FROM course_core.v_claim_summary b WHERE b.type_id=a.type_id
) ORDER BY a.assessed_amount DESC, a.claim_id;
