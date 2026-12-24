#!/usr/bin/env python3
"""График WER по годам и презентация (7 слайдов) из выгрузок data/*.csv."""
import csv, pathlib, re
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.util import Inches, Pt

ROOT = pathlib.Path(__file__).resolve().parent.parent
BLUE = RGBColor(0x1F, 0x4E, 0x79)
SHEET = (ROOT / 'docs' / 'google_sheet_url.txt').read_text().strip()
REPO = 'https://github.com/George573/speech_task_1'

def table(name):
    with open(ROOT / 'data' / f'{name}.csv', encoding='utf-8') as f:
        return list(csv.DictReader(f))

systems = {r['system_id']: r for r in table('systems')}
bench = {r['name']: r['benchmark_id'] for r in table('benchmarks')}
metric = {r['name']: r['metric_id'] for r in table('metrics')}

# ---------- график ----------
best = {}
for r in table('benchmark_results'):
    if r['benchmark_id'] == bench['LibriSpeech test-clean'] and r['metric_id'] == metric['WER']:
        s = r['system_id']
        best[s] = min(best.get(s, 100.0), float(r['value']))
points = sorted((int(systems[s]['first_release_year']), v, systems[s]['name']) for s, v in best.items())
fig, ax = plt.subplots(figsize=(10, 4.6), dpi=160)
ax.scatter([p[0] for p in points], [p[1] for p in points], s=60, color='#1f4e79', zorder=3)
offsets = {'ESPnet': (-30, -14), 'wav2vec 2.0': (7, -11), 'Conformer': (7, 3)}
for year, wer, name in points:
    ax.annotate(f'{name} — {wer:g} %', (year, wer), xytext=offsets.get(name, (7, 4)),
                textcoords='offset points', fontsize=8.5)
ax.set(xlabel='Год первого релиза системы', ylabel='WER, % (меньше — лучше)', ylim=(0, 8),
       title='LibriSpeech test-clean: лучший результат каждой системы')
ax.set_xlim(2010, 2030)
ax.set_xticks(range(2011, 2029, 2))
ax.grid(alpha=.25)
fig.tight_layout()
(ROOT / 'charts').mkdir(exist_ok=True)
fig.savefig(ROOT / 'charts' / 'wer_by_year.png')

# ---------- презентация ----------
prs = Presentation()
prs.slide_width, prs.slide_height = Inches(13.333), Inches(7.5)

def text(slide, left, top, width, height, lines, size=16, font=None, color=None, bold=False):
    tf = slide.shapes.add_textbox(Inches(left), Inches(top), Inches(width), Inches(height)).text_frame
    tf.word_wrap = True
    for i, line in enumerate(lines):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.text = line
        p.space_after = Pt(0 if font else 6)
        p.font.size, p.font.bold = Pt(size), bold
        if font: p.font.name = font
        if color: p.font.color.rgb = color

def slide(title):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    text(s, .5, .25, 12.3, .8, [title], size=28, color=BLUE, bold=True)
    return s

def grid(s, top, rows, widths, size=13, left=.5):
    t = s.shapes.add_table(len(rows), len(rows[0]), Inches(left), Inches(top), Inches(sum(widths)),
                           Inches(.3 * len(rows))).table
    for j, w in enumerate(widths):
        t.columns[j].width = Inches(w)
    for i, row in enumerate(rows):
        for j, value in enumerate(row):
            cell = t.cell(i, j)
            cell.text = str(value)
            cell.text_frame.paragraphs[0].font.size = Pt(size)

queries = [q.strip() for q in re.split(r'(?m)^(?=-- \d\. )', (ROOT / 'sql' / '03_queries.sql').read_text()) if q.strip()]
results = [b.rstrip() for b in (ROOT / 'docs' / 'query_results.txt').read_text().split('\n\n') if b.strip()]

s = slide('Атрибутированная онтология систем распознавания и синтеза речи')
text(s, .5, 2.2, 12, 4, ['Задание №1 (вариант 2)', 'Технологии распознавания и синтеза речи',
     '09.03.02 «Информационные системы и технологии», 4 курс', '', 'Команда:',
     'Гарбалы Георгий Николаевич', 'Тюнин Никита Александрович'], size=22)

s = slide('Процесс работы и распределение задач')
grid(s, 1.3, [['Участник', 'Модули задания', 'Общие результаты'],
     ['Гарбалы Г. Н.', '1: системы, назначение, словарь, история; 4: классические алгоритмы и единицы', 'ER-диаграмма, сборка и дамп'],
     ['Тюнин Н. А.', '2: диктор и тип речи; 3: признаки; 5: современные алгоритмы и бенчмарки', 'SQL-запросы, презентация']],
     [2.3, 6.8, 3.2], size=15)
text(s, .5, 3.3, 12.3, 3.5, [
     '1. Разбор задания: объединили схему из раздела 3 и из «Плана выполнения».',
     '2. Проектирование: 32 таблицы, все «многие-ко-многим» — через таблицы-связки.',
     '3. Наполнение: статьи arXiv, репозитории, карточки Hugging Face; метрики — со ссылкой на отчёт.',
     '4. Проверка: сборка с нуля в PostgreSQL 17, дамп и восстановление из него.',
     'Неизвестные значения оставлены пустыми (NULL).'], size=18)

s = slide('ER-диаграмма')
s.shapes.add_picture(str(ROOT / 'erd' / 'erd.png'), Inches(.5), Inches(1.1), height=Inches(6.1)) 
pic = s.shapes[-1]
if pic.width > Inches(12.3):
    pic.width, pic.height = Inches(12.3), int(pic.height * Inches(12.3) / pic.width)
pic.left = int((prs.slide_width - pic.width) / 2)

s = slide('Структура базы')
grid(s, 1.3, [['Модуль', 'Основные таблицы', 'Связи'],
     ['1. Системы и история', 'systems, researchers, historical_events, tasks, vocabulary_types', 'M:N система — задача, словарь, человек, событие'],
     ['2. Диктор и речь', 'speaker_dependency_types, speech_types', 'M:N с системами'],
     ['3. Признаки', 'feature_extraction_methods', 'M:N, флаг is_primary'],
     ['4. Классика', 'classical_algorithms, structural_units', 'M:N система — алгоритм — единица'],
     ['5. Современные и оценка', 'modern_algorithms, datasets, benchmarks, metrics, benchmark_results', 'результат = система + бенчмарк + метрика']],
     [2.6, 5.6, 4.1], size=15)
text(s, .5, 4.2, 12.3, 2.5, [f'{len(systems)} системы (1939–2025), {len(table("researchers"))} исследователя, '
     f'{len(table("historical_events"))} событий, {len(table("benchmark_results"))} результатов на бенчмарках.',
     'Цвета на ER-диаграмме соответствуют модулям.',
     'Полная диаграмма: erd/erd.pdf в репозитории.'], size=18)

s = slide('Запрос 1: Transformer и WER < 5 % на LibriSpeech')
text(s, .5, 1.15, 7.2, 5.8, queries[0].split('\n')[1:], size=13, font='Courier New')
text(s, .5, 5.0, 12.3, 2, results[0].split('\n'), size=13, font='Courier New')
text(s, 8.2, 1.3, 4.6, 3, ['Соединяет 7 таблиц и отвечает на пример из задания.',
     'Условие на архитектуру включает Conformer — вариант Transformer.'], size=16)

s = slide('Запрос 2: прогресс качества по годам (оконная функция)')
s.shapes.add_picture(str(ROOT / 'charts' / 'wer_by_year.png'), Inches(.5), Inches(1.1), width=Inches(9.2))
text(s, 9.9, 1.3, 3.1, 4, ['MIN(wer) OVER (ORDER BY year) даёт лучший WER среди систем, выпущенных не позже этого года.',
     'Год — это релиз системы; сам замер мог быть сделан позже.',
     'Условия измерения различаются (языковая модель, декодирование), сравнение приближённое.'], size=15)
text(s, .5, 5.6, 12, 1.8, queries[1].split('\n')[-2:], size=12, font='Courier New')

s = slide('Запросы 3–5 и выводы')
grid(s, 1.2, [['Запрос', 'Что показывает', 'Приёмы'],
     ['3. Люди и технологии', 'к каким системам, признакам и алгоритмам причастен исследователь', 'CTE, UNION, string_agg, 9 таблиц'],
     ['4. Смена парадигм', 'по эпохам: признаки, дикторонезависимость, открытый код', 'CASE, COUNT FILTER, LEFT JOIN'],
     ['5. Лидер каждого бенчмарка', 'лучший результат с учётом направления метрики (WER ↓, MOS ↑)', 'RANK и COUNT OVER']],
     [2.8, 6.3, 3.2], size=15)
text(s, .5, 3.0, 12.3, 4.2, [
     'Выводы:',
     '• признаки сместились от формант и LPC к MFCC, затем к лог-мел и сырому сигналу;',
     '• лучший WER на LibriSpeech в базе: с 3,80 % (Kaldi) до 1,69 % (Parakeet);',
     '• MOS из разных статей напрямую не сравним: тесты и слушатели разные.',
     '',
     'Сырые данные (CSV), SQL, дамп и тексты всех запросов:',
     REPO, 'Google Таблица: ' + SHEET], size=18)

prs.save(ROOT / 'presentation' / 'presentation.pptx')
print(len(prs.slides), 'slides')
