CREATE SCHEMA course_mart;
CREATE TABLE course_mart.dim_project (
 project_key integer PRIMARY KEY, project_id integer NOT NULL UNIQUE, project_name varchar(120) NOT NULL);
CREATE TABLE course_mart.dim_type (
 type_key integer PRIMARY KEY, type_id integer NOT NULL UNIQUE, type_name varchar(80) NOT NULL);
CREATE TABLE course_mart.dim_contractor (
 contractor_key integer PRIMARY KEY, contractor_id integer NOT NULL, contractor_name varchar(120) NOT NULL,
 valid_from date NOT NULL, valid_to date, CHECK (valid_to IS NULL OR valid_to > valid_from),
 UNIQUE (contractor_id,valid_from));
CREATE UNIQUE INDEX one_current_contractor ON course_mart.dim_contractor (contractor_id) WHERE valid_to IS NULL;
CREATE TABLE course_mart.fact_claim (
 claim_id integer PRIMARY KEY, project_key integer NOT NULL REFERENCES course_mart.dim_project(project_key),
 type_key integer NOT NULL REFERENCES course_mart.dim_type(type_key),
 contractor_key integer NOT NULL REFERENCES course_mart.dim_contractor(contractor_key),
 incident_on date NOT NULL, snapshot_on date NOT NULL,
 assessed_amount numeric(14,2) NOT NULL CHECK (assessed_amount > 0),
 approved_amount numeric(14,2), paid_amount numeric(14,2) NOT NULL CHECK (paid_amount >= 0),
 doc_count integer NOT NULL CHECK (doc_count BETWEEN 0 AND 4),
 CHECK (paid_amount <= COALESCE(approved_amount,0)),
 CHECK (snapshot_on >= incident_on));
INSERT INTO course_mart.dim_project SELECT project_id+1000, project_id, name FROM course_core.projects;
INSERT INTO course_mart.dim_type SELECT type_id+2000, type_id, name FROM course_core.equipment_types;
-- SCD-2: исходное состояние на 01.01.2024.
INSERT INTO course_mart.dim_contractor
 SELECT contractor_id*10+1, contractor_id,
 CASE WHEN contractor_id=1 THEN 'СтройРесурс' ELSE name END,
 DATE '2024-01-01',NULL FROM course_core.contractors;
-- Учебное изменение названия на 01.01.2025: закрываем старую версию.
UPDATE course_mart.dim_contractor SET valid_to=DATE '2025-01-01'
 WHERE contractor_id=1 AND valid_to IS NULL;
-- Открываем новую версию с новым ключом, сохраняя прежнюю строку.
INSERT INTO course_mart.dim_contractor
 SELECT 12,contractor_id,name,DATE '2025-01-01',NULL
 FROM course_core.contractors WHERE contractor_id=1;
INSERT INTO course_mart.fact_claim
SELECT s.claim_id,p.project_key,t.type_key,c.contractor_key,s.incident_on,DATE '2026-12-03',
 s.assessed_amount,s.approved_amount,s.paid_amount,s.doc_count
FROM course_core.v_claim_summary s
JOIN course_mart.dim_project p ON p.project_id=s.project_id
JOIN course_mart.dim_type t ON t.type_id=s.type_id
JOIN course_mart.dim_contractor c ON c.contractor_id=s.contractor_id
 AND s.incident_on>=c.valid_from AND (c.valid_to IS NULL OR s.incident_on<c.valid_to);
CREATE VIEW course_mart.v_claim_summary AS
SELECT f.claim_id,p.project_id,p.project_name,t.type_id,t.type_name,c.contractor_id,cur.contractor_name, c.contractor_name AS contractor_name_at_incident,
 f.incident_on,f.snapshot_on,f.assessed_amount,f.approved_amount,f.paid_amount,
 f.approved_amount-f.paid_amount AS outstanding,f.doc_count
FROM course_mart.fact_claim f JOIN course_mart.dim_project p ON p.project_key=f.project_key
JOIN course_mart.dim_type t ON t.type_key=f.type_key JOIN course_mart.dim_contractor c ON c.contractor_key=f.contractor_key
JOIN course_mart.dim_contractor cur ON cur.contractor_id=c.contractor_id AND cur.valid_to IS NULL;
-- Пересчет витрины после изменения исходных данных: выполнить заново после удаления только course_mart.
