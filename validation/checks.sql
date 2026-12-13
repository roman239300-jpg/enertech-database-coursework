-- Все поля bad_* должны быть равны 0; количество заявок >=1000.
SELECT COUNT(*) AS claims_count FROM course_core.claims;
SELECT COUNT(*) AS bad_payment FROM course_core.v_claim_summary WHERE paid_amount>COALESCE(approved_amount,0);
SELECT COUNT(*) AS bad_approval_date FROM course_core.claims c JOIN course_core.incidents i ON i.incident_id=c.incident_id WHERE c.approved_on<i.incident_on;
SELECT COUNT(*) AS bad_payment_date FROM course_core.payments p JOIN course_core.claims c ON c.claim_id=p.claim_id WHERE c.approved_on IS NULL OR p.paid_on<c.approved_on;
SELECT COUNT(*) AS bad_document_date FROM course_core.documents d JOIN course_core.claims c ON c.claim_id=d.claim_id JOIN course_core.incidents i ON i.incident_id=c.incident_id WHERE d.received_on<i.incident_on;
SELECT COUNT(*) AS bad_scd_matches FROM (SELECT s.claim_id FROM course_core.v_claim_summary s LEFT JOIN course_mart.dim_contractor d ON d.contractor_id=s.contractor_id AND s.incident_on>=d.valid_from AND (d.valid_to IS NULL OR s.incident_on<d.valid_to) GROUP BY s.claim_id HAVING COUNT(d.contractor_key)<>1) x;
SELECT COUNT(*) AS bad_mart FROM course_core.v_claim_summary c LEFT JOIN course_mart.v_claim_summary m ON m.claim_id=c.claim_id WHERE m.claim_id IS NULL OR c.paid_amount<>m.paid_amount OR c.outstanding IS DISTINCT FROM m.outstanding OR c.doc_count<>m.doc_count OR c.assessed_amount<>m.assessed_amount OR c.contractor_id<>m.contractor_id OR c.type_id<>m.type_id OR c.project_id<>m.project_id OR c.incident_on<>m.incident_on OR c.approved_amount IS DISTINCT FROM m.approved_amount;
SELECT COUNT(*) AS mart_rows FROM course_mart.fact_claim;
SELECT contractor_key,contractor_id,contractor_name,valid_from,valid_to FROM course_mart.dim_contractor WHERE contractor_id=1 ORDER BY valid_from;
