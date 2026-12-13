"""Извлекает реальные измерения из логов psql. Не запускает SQL."""
from pathlib import Path
import re
root=Path(__file__).parent

def read(name):
    p=root/name
    if not p.exists(): raise SystemExit(f'Нет {p.name}: сначала выполните run.sql в PostgreSQL.')
    text=p.read_text(encoding='utf-8',errors='replace')
    result=[]
    for match in re.finditer(r'Execution Time:\s*([\d.]+)\s*ms',text):
        start=0 if not result else result[-1][2]
        block=text[start:match.start()]
        nodes=re.findall(r'((?:Bitmap Heap|Bitmap Index|Index Only|Index|Seq|Parallel Seq|Parallel Index) Scan)\b',block)
        result.append((', '.join(dict.fromkeys(nodes)) or 'см. лог',match.group(1),match.end()))
    return result
before,after=read('explain_before.txt'),read('explain_after.txt')
if len(before)!=3 or len(after)!=3: raise SystemExit('Ожидалось три плана в каждом файле. Проверьте логи и кодировку.')
print('| Запрос | План до | План после | Время до, мс | Время после, мс |')
print('|---|---|---|---:|---:|')
for title,b,a in zip(['Платёж','Согласование','Примечание'],before,after): print(f'| {title} | {b[0]} | {a[0]} | {b[1]} | {a[1]} |')
