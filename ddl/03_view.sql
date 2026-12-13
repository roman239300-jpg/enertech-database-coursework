CREATE VIEW course_core.v_claim_summary AS
WITH pay AS (SELECT claim_id, SUM(amount) AS paid_amount FROM course_core.payments GROUP BY claim_id),
 docs AS (SELECT claim_id, COUNT(*) AS doc_count FROM course_core.documents GROUP BY claim_id)
SELECT c.claim_id, c.incident_id, i.incident_on, p.project_id, p.name AS project_name,
 e.equipment_id, e.reg_no, ct.contractor_id, ct.name AS contractor_name,
 t.type_id, t.name AS type_name, c.assessed_amount, c.approved_amount, c.approved_on,
 COALESCE(pay.paid_amount,0) AS paid_amount,
 c.approved_amount-COALESCE(pay.paid_amount,0) AS outstanding,
 COALESCE(docs.doc_count,0) AS doc_count
FROM course_core.claims c JOIN course_core.incidents i ON i.incident_id=c.incident_id
JOIN course_core.projects p ON p.project_id=i.project_id
JOIN course_core.equipment e ON e.equipment_id=c.equipment_id
JOIN course_core.contractors ct ON ct.contractor_id=e.contractor_id
JOIN course_core.equipment_types t ON t.type_id=e.type_id
LEFT JOIN pay ON pay.claim_id=c.claim_id LEFT JOIN docs ON docs.claim_id=c.claim_id;
