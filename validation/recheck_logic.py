import sqlite3,re,pathlib,csv
r=pathlib.Path(__file__).resolve().parents[1];db=sqlite3.connect(':memory:');db.execute('pragma foreign_keys=on');db.create_function('to_char',2,lambda d,f:d[:7]);
def adapt(s):
 s=re.sub(r'\b(course_core|course_mart)\.',lambda m:m[1]+'_',s);s=re.sub(r"\bDATE\s+'", "'",s);s=re.sub(r'^\s*(?:COMMENT ON|DROP SCHEMA|CREATE SCHEMA|ANALYZE)[^\n]*\n','\n',s,flags=re.M|re.I);return s
for f in ['ddl/01_schema.sql','data/02_seed.sql','ddl/03_view.sql','mart/06_star.sql']:
 db.executescript(adapt((r/f).read_text()))
for i in range(1,6):
 s=(r/f'queries/{i:02}.sql').read_text();a=db.execute(adapt(s)).fetchall();b=db.execute(adapt(s.replace('course_core.','course_mart.'))).fetchall();assert a==b
 print('Q',i,len(a),a[:1]);old=list(csv.reader((r/f'validation/Q{i:02}_logic.csv').open(),delimiter=';'))[1:];assert len(old)==len(a)
 for xrow,new in zip(old,a):
  assert all(str(y)==x or (isinstance(y,(int,float)) and float(x)==y) for x,y in zip(xrow,new)),(i,xrow,new)
print('NULL balance',db.execute('select count(*) from course_core_v_claim_summary where outstanding is null').fetchone());print('versions',db.execute('select contractor_key,count(*) from course_mart_fact_claim where contractor_key in (11,12) group by contractor_key').fetchall())
print('dates',db.execute("select max(incident_on),max(approved_on) from course_core_v_claim_summary").fetchall(),db.execute('select max(paid_on) from course_core_payments').fetchall(),db.execute('select max(received_on) from course_core_documents').fetchall())
for row in db.execute('select count(*),sum(assessed_amount),sum(approved_amount),sum(paid_amount),sum(outstanding) from course_core_v_claim_summary'): print(row)
print('integrity',db.execute('pragma foreign_key_check').fetchall())
for statement in adapt(re.sub(r'^--.*$', '', (r/'validation/checks.sql').read_text(),flags=re.M)).split(';'):
 if statement.strip(): print(db.execute(statement).fetchall())
