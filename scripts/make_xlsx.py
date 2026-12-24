#!/usr/bin/env python3
"""Сырые данные одним файлом Excel: сводный лист по системам, результаты и все таблицы базы."""
import collections, csv, pathlib
from openpyxl import Workbook
from openpyxl.styles import Alignment, Font, PatternFill

ROOT = pathlib.Path(__file__).resolve().parent.parent
T = {p.stem: list(csv.DictReader(p.open(encoding='utf-8'))) for p in sorted((ROOT / 'data').glob('*.csv'))}
name = lambda table, key, field='name': {r[key]: r[field] for r in T[table]}
people = {r['researcher_id']: f"{r['first_name']} {r['last_name']}" for r in T['researchers']}

def joined(link, key, names):
    out = collections.defaultdict(list)
    for r in T[link]:
        out[r['system_id']].append(names[r[key]])
    return {k: ', '.join(v) for k, v in out.items()}

org, lic = name('organizations', 'organization_id'), name('licenses', 'license_id')
sysname = name('systems', 'system_id')
cols = [('Задачи', joined('system_tasks', 'task_id', name('tasks', 'task_id'))),
        ('Языки', joined('system_languages', 'language_id', name('languages', 'language_id'))),
        ('Словарь', joined('system_vocabulary_types', 'vocabulary_type_id', name('vocabulary_types', 'vocabulary_type_id'))),
        ('Дикторозависимость', joined('system_speaker_dependency', 'dependency_id', name('speaker_dependency_types', 'dependency_id'))),
        ('Тип речи', joined('system_speech_types', 'speech_type_id', name('speech_types', 'speech_type_id'))),
        ('Признаки', joined('system_feature_extraction', 'method_id', name('feature_extraction_methods', 'method_id'))),
        ('Классические алгоритмы', joined('system_classical_algorithms', 'algorithm_id', name('classical_algorithms', 'algorithm_id'))),
        ('Современные алгоритмы', joined('system_modern_algorithms', 'algorithm_id', name('modern_algorithms', 'algorithm_id'))),
        ('Исследователи', joined('system_researchers', 'researcher_id', people))]
overview = [['Система', 'Разработчик', 'Год', 'Описание', 'Лицензия', *[c for c, _ in cols], 'Источник']]
for r in sorted(T['systems'], key=lambda r: (int(r['first_release_year']), r['name'])):
    overview.append([r['name'], org[r['organization_id']], r['first_release_year'], r['description'], lic[r['license_id']],
                     *[m.get(r['system_id'], '') for _, m in cols], r['source_url']])
bench, metric = name('benchmarks', 'benchmark_id'), name('metrics', 'metric_id')
results = [['Система', 'Вариант модели', 'Бенчмарк', 'Метрика', 'Значение', 'Условия', 'Дата отчёта', 'Источник']]
for r in T['benchmark_results']:
    results.append([sysname[r['system_id']], r['model_variant'], bench[r['benchmark_id']], metric[r['metric_id']],
                    r['value'], r['conditions'], r['test_date'], r['report_url']])

wb = Workbook()
wb.remove(wb.active)

def number(v):
    try: return int(v)
    except ValueError: pass
    try: return float(v)
    except ValueError: return v

def sheet(title, rows):
    ws = wb.create_sheet(title[:31])
    for row in rows:
        ws.append([number(v) for v in row])
    for c in ws[1]:
        c.font, c.fill = Font(bold=True, color='FFFFFF'), PatternFill('solid', fgColor='1F4E79')
    for col in ws.columns:
        ws.column_dimensions[col[0].column_letter].width = min(max(len(str(c.value or '')) for c in col) + 2, 45)
        for c in col:
            c.alignment = Alignment(wrap_text=True, vertical='top')
    ws.freeze_panes = 'B2'
    ws.auto_filter.ref = ws.dimensions

sheet('Системы (сводно)', overview)
sheet('Результаты (сводно)', results)
for t, rows in T.items():
    sheet(t, [list(rows[0])] + [list(r.values()) for r in rows])
out = ROOT / 'data' / 'speech_ontology_raw_data.xlsx'
wb.save(out)
print(out.name, len(wb.sheetnames), 'sheets')
