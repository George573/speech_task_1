# Онтология систем распознавания и синтеза речи

Задание №1 (вариант 2) по дисциплине «Технологии распознавания и синтеза речи».
База PostgreSQL-справочник: системы ASR/TTS с 1939 по 2025 год, исследователи и события,
признаки сигнала, классические и современные алгоритмы, датасеты и результаты на бенчмарках.

### 📊 [Сырые данные в Google Таблице](https://docs.google.com/spreadsheets/d/1ythsiHlilvwEIHTSWO_eJk0ZUj6vLLvdoCKOIWFsACE/edit)

**Команда:** Гарбалы Георгий Николаевич, Тюнин Никита Александрович.

## Что сдаётся

| Требование | Файл |
|---|---|
| SQL-дамп | [dump/speech_ontology.sql](dump/speech_ontology.sql) |
| ER-диаграмма | [erd/erd.pdf](erd/erd.pdf), [erd/erd.png](erd/erd.png) |
| Презентация, 7 слайдов | [presentation/presentation.pptx](presentation/presentation.pptx), [PDF](presentation/presentation.pdf) |
| Сложные запросы | [sql/03_queries.sql](sql/03_queries.sql), [результаты](docs/query_results.txt) |
| Сырые данные | [Google Таблица](https://docs.google.com/spreadsheets/d/1ythsiHlilvwEIHTSWO_eJk0ZUj6vLLvdoCKOIWFsACE/edit), [Excel](data/speech_ontology_raw_data.xlsx), [CSV](data/) |

![ER-диаграмма](erd/erd.png)

## Запуск

```bash
docker compose up -d
docker compose exec -T db psql -U postgres -d speech < sql/03_queries.sql
```

Из DBeaver или pgAdmin: `localhost:5433`, база `speech`, пользователь и пароль `postgres`.
Без Docker: создайте пустую базу и выполните `psql -d speech -f dump/speech_ontology.sql`.

## Структура

32 таблицы. В центре `systems`, вокруг пять модулей задания:

1. системы, назначение, словарь, исследователи и события;
2. дикторозависимость и тип речи;
3. методы извлечения признаков;
4. классические алгоритмы и структурные единицы;
5. современные алгоритмы, датасеты, бенчмарки, метрики и результаты.

Задание содержит две схемы (раздел 3 и «План выполнения»), здесь они объединены:
`Model` соответствует `systems`, а `Metric` разделена на `metrics` и `benchmark_results`.

## О данных

- У каждого результата в `benchmark_results` есть ссылка на отчёт, вариант модели и условия.
- WER разных систем получен с разными языковыми моделями и декодированием; MOS из разных статей
  напрямую не сравним.
- `first_release_year` — год релиза системы, а не замера.
- `NULL` означает, что значение не подтверждено источником. Для Алисы публичных метрик нет.
- У событий поле `date_precision` показывает точность даты: `year` значит, что известен только год.
- Papers With Code закрыт, поэтому метрики взяты из статей, репозиториев и карточек моделей.
- `hf_downloads` — загрузки на Hugging Face за 30 дней на 25.12.2026.

## Пересборка

```bash
./scripts/build.sh                          # база, запросы, CSV, дамп, проверка восстановления (Docker)
python3 scripts/erd.py                      # ER-диаграмма (Graphviz)
pip install -r scripts/requirements.txt
python3 scripts/make_xlsx.py                # Excel с сырыми данными
python3 scripts/make_presentation.py        # график и презентация
```
