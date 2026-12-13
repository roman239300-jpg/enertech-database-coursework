-- По каким заявкам не хватает документов?
SELECT claim_id, project_name, doc_count, 4-doc_count AS missing_count
FROM course_core.v_claim_summary WHERE doc_count < 4 ORDER BY missing_count DESC, claim_id;
