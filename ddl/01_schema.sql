-- Выполнять только в отдельной учебной базе: схемы course_core и course_mart пересоздаются.
DROP SCHEMA IF EXISTS course_mart CASCADE;
DROP SCHEMA IF EXISTS course_core CASCADE;
CREATE SCHEMA course_core;
CREATE TABLE course_core.projects (
    project_id integer PRIMARY KEY,
    project_code varchar(20) NOT NULL UNIQUE,
    name varchar(120) NOT NULL
);
COMMENT ON TABLE course_core.projects IS 'Объект строительства';
COMMENT ON COLUMN course_core.projects.project_id IS 'Идентификатор объекта';
COMMENT ON COLUMN course_core.projects.project_code IS 'Код объекта';
COMMENT ON COLUMN course_core.projects.name IS 'Название объекта';

CREATE TABLE course_core.contractors (
    contractor_id integer PRIMARY KEY,
    contractor_code varchar(20) NOT NULL UNIQUE,
    name varchar(120) NOT NULL
);
COMMENT ON TABLE course_core.contractors IS 'Контрагент';
COMMENT ON COLUMN course_core.contractors.contractor_id IS 'Идентификатор контрагента';
COMMENT ON COLUMN course_core.contractors.contractor_code IS 'Стабильный код собственника';
COMMENT ON COLUMN course_core.contractors.name IS 'Текущее название';

CREATE TABLE course_core.equipment_types (
    type_id integer PRIMARY KEY,
    name varchar(80) NOT NULL UNIQUE
);
COMMENT ON TABLE course_core.equipment_types IS 'Тип техники';
COMMENT ON COLUMN course_core.equipment_types.type_id IS 'Идентификатор типа';
COMMENT ON COLUMN course_core.equipment_types.name IS 'Название типа';

CREATE TABLE course_core.equipment (
    equipment_id integer PRIMARY KEY,
    reg_no varchar(20) NOT NULL UNIQUE,
    contractor_id integer NOT NULL REFERENCES course_core.contractors(contractor_id),
    type_id integer NOT NULL REFERENCES course_core.equipment_types(type_id)
);
COMMENT ON TABLE course_core.equipment IS 'Единица техники';
COMMENT ON COLUMN course_core.equipment.equipment_id IS 'Идентификатор техники';
COMMENT ON COLUMN course_core.equipment.reg_no IS 'Условный регистрационный номер';
COMMENT ON COLUMN course_core.equipment.contractor_id IS 'Собственник техники';
COMMENT ON COLUMN course_core.equipment.type_id IS 'Тип техники';

CREATE TABLE course_core.incidents (
    incident_id integer PRIMARY KEY,
    project_id integer NOT NULL REFERENCES course_core.projects(project_id),
    incident_on date NOT NULL,
    description text NOT NULL
);
COMMENT ON TABLE course_core.incidents IS 'Инцидент';
COMMENT ON COLUMN course_core.incidents.incident_id IS 'Идентификатор инцидента';
COMMENT ON COLUMN course_core.incidents.project_id IS 'Объект строительства';
COMMENT ON COLUMN course_core.incidents.incident_on IS 'Дата повреждения';
COMMENT ON COLUMN course_core.incidents.description IS 'Краткое описание';

CREATE TABLE course_core.claims (
    claim_id integer PRIMARY KEY,
    incident_id integer NOT NULL REFERENCES course_core.incidents(incident_id),
    equipment_id integer NOT NULL REFERENCES course_core.equipment(equipment_id),
    assessed_amount numeric(14,2) NOT NULL CHECK (assessed_amount > 0),
    approved_amount numeric(14,2) CHECK (approved_amount > 0 AND approved_amount <= assessed_amount),
    approved_on date,
    UNIQUE (incident_id, equipment_id),
    CHECK ((approved_amount IS NULL) = (approved_on IS NULL))
);
COMMENT ON TABLE course_core.claims IS 'Заявка на возмещение';
COMMENT ON COLUMN course_core.claims.claim_id IS 'Идентификатор заявки';
COMMENT ON COLUMN course_core.claims.incident_id IS 'Инцидент';
COMMENT ON COLUMN course_core.claims.equipment_id IS 'Поврежденная техника';
COMMENT ON COLUMN course_core.claims.assessed_amount IS 'Оцененная стоимость ущерба, руб.';
COMMENT ON COLUMN course_core.claims.approved_amount IS 'Согласованная сумма; NULL — не согласована';
COMMENT ON COLUMN course_core.claims.approved_on IS 'Дата согласования; NULL — не согласована';

CREATE TABLE course_core.payments (
    payment_id integer PRIMARY KEY,
    claim_id integer NOT NULL REFERENCES course_core.claims(claim_id),
    paid_on date NOT NULL,
    amount numeric(14,2) NOT NULL CHECK (amount > 0),
    reference varchar(30) NOT NULL UNIQUE
);
COMMENT ON TABLE course_core.payments IS 'Поступление денег';
COMMENT ON COLUMN course_core.payments.payment_id IS 'Идентификатор поступления';
COMMENT ON COLUMN course_core.payments.claim_id IS 'Заявка';
COMMENT ON COLUMN course_core.payments.paid_on IS 'Дата поступления от заказчика';
COMMENT ON COLUMN course_core.payments.amount IS 'Сумма поступления, руб.';
COMMENT ON COLUMN course_core.payments.reference IS 'Уникальный номер платежной записи';

CREATE TABLE course_core.documents (
    document_id integer PRIMARY KEY,
    claim_id integer NOT NULL REFERENCES course_core.claims(claim_id),
    doc_type varchar(20) NOT NULL CHECK (doc_type IN ('application','shift_report','assessment','invoice')),
    received_on date NOT NULL,
    note text NOT NULL,
    UNIQUE (claim_id, doc_type)
);
COMMENT ON TABLE course_core.documents IS 'Документ заявки';
COMMENT ON COLUMN course_core.documents.document_id IS 'Идентификатор документа';
COMMENT ON COLUMN course_core.documents.claim_id IS 'Заявка';
COMMENT ON COLUMN course_core.documents.doc_type IS 'Вид обязательного документа';
COMMENT ON COLUMN course_core.documents.received_on IS 'Дата получения документа';
COMMENT ON COLUMN course_core.documents.note IS 'Примечание для поиска';

