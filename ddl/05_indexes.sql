CREATE INDEX idx_payments_paid_on ON course_core.payments USING btree (paid_on);
CREATE INDEX idx_claims_approved_partial ON course_core.claims (approved_on) WHERE approved_amount IS NOT NULL;
CREATE INDEX idx_documents_note_gin ON course_core.documents USING gin (to_tsvector('russian',note));
ANALYZE course_core.payments;
ANALYZE course_core.claims;
ANALYZE course_core.documents;
