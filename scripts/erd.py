#!/usr/bin/env python3
"""ER-диаграмма из фактической схемы (erd/columns.txt, erd/keys.txt). Нужен Graphviz."""
import collections, html, pathlib, subprocess

root = pathlib.Path(__file__).resolve().parent.parent / 'erd'
MODULES = {  # цвет заголовка: модуль задания
    '#1f4e79': 'organizations licenses languages systems system_languages tasks system_tasks vocabulary_types '
               'system_vocabulary_types researchers historical_events system_researchers event_researchers system_events',
    '#7b3f99': 'speaker_dependency_types system_speaker_dependency speech_types system_speech_types',
    '#2e7d32': 'feature_extraction_methods system_feature_extraction',
    '#a85400': 'classical_algorithms structural_units system_classical_algorithms algorithm_structural_units modern_algorithm_structural_units',
    '#b0243a': 'modern_algorithms system_modern_algorithms datasets system_training_datasets benchmarks metrics benchmark_results',
}
color = {t: c for c, ts in MODULES.items() for t in ts.split()}
keys, fks = collections.defaultdict(set), []
for line in (root / 'keys.txt').read_text().split():
    t, col, kind, ref = line.split('|')
    keys[t, col].add('PK' if kind == 'p' else 'FK')
    if kind == 'f':
        fks.append((t, col, ref))
tables = collections.defaultdict(list)
for line in (root / 'columns.txt').read_text().splitlines():
    t, col, typ = line.split('|')
    tables[t].append((col, typ.replace('character varying', 'varchar')))

# Раскладка: systems в центре, связки рядом, справочники по краям.
COLUMNS = ['event_researchers',
           'researchers historical_events tasks vocabulary_types speaker_dependency_types speech_types',
           'system_researchers system_events system_tasks system_vocabulary_types system_speaker_dependency system_speech_types',
           'organizations systems licenses system_languages languages',
           'system_feature_extraction system_classical_algorithms system_modern_algorithms system_training_datasets benchmark_results',
           'feature_extraction_methods classical_algorithms modern_algorithms datasets benchmarks metrics',
           'algorithm_structural_units structural_units modern_algorithm_structural_units']
HEIGHT, STEP, ROW = 1240, 300, 20
pos = {}
for i, names in enumerate(COLUMNS):
    names = names.split()
    heights = [ROW * (len(tables[t]) + 1) for t in names]
    gap = (HEIGHT - sum(heights)) / len(names)
    y = HEIGHT - gap / 2
    for t, h in zip(names, heights):
        pos[t] = (i * STEP, y - h / 2)
        y -= h + gap
assert set(pos) == set(tables), set(pos) ^ set(tables)

dot = ['digraph erd { splines=true; node [shape=plain fontname="DejaVu Sans" fontsize=10];',
       'edge [color="#666666" arrowhead=teetee arrowtail=crow dir=both];']
for t, cols in tables.items():
    rows = ''.join(
        f'<TR><TD ALIGN="LEFT" PORT="{c}">{html.escape(c)}</TD><TD ALIGN="LEFT">{typ}</TD>'
        f'<TD PORT="{c}_r">{",".join(sorted(keys[t, c], reverse=True))}</TD></TR>' for c, typ in cols)
    dot.append(f'{t} [label=<<TABLE BORDER="0" CELLBORDER="1" CELLSPACING="0"><TR><TD COLSPAN="3" BGCOLOR="{color[t]}">'
               f'<FONT COLOR="white"><B>{t}</B></FONT></TD></TR>{rows}</TABLE>> pos="{pos[t][0]},{pos[t][1]}"];')
OPTIONAL = {('benchmarks', 'dataset_id')}  # внешний ключ допускает NULL
for t, col, ref in fks:
    dx = pos[ref][0] - pos[t][0]
    a, b = ('_r:e', ':w') if dx > 0 else (':w', '_r:e') if dx < 0 else ('_r:e', '_r:e')
    pk = next(c for c, _ in tables[ref] if 'PK' in keys[ref, c])
    dot.append(f'{t}:{col}{a} -> {ref}:{pk}{b}' + (' [arrowhead=teeodot];' if (t, col) in OPTIONAL else ';'))
(root / 'erd.dot').write_text('\n'.join(dot) + '\n}\n')
for fmt, extra in (('pdf', []), ('png', ['-Gdpi=110']), ('svg', [])):
    subprocess.run(['neato', '-n', f'-T{fmt}', *extra, str(root / 'erd.dot'), '-o', str(root / f'erd.{fmt}')], check=True)
print(len(tables), 'tables,', len(fks), 'foreign keys')
