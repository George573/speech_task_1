-- Атрибутированная онтология систем распознавания и синтеза речи (PostgreSQL 15+)

-- ===== Справочники =====
CREATE TABLE organizations (
    organization_id SERIAL PRIMARY KEY,
    name            VARCHAR(150) NOT NULL UNIQUE,
    country         VARCHAR(100)
);

CREATE TABLE licenses (
    license_id     SERIAL PRIMARY KEY,
    name           VARCHAR(100) NOT NULL UNIQUE,
    is_open_source BOOLEAN NOT NULL
);

CREATE TABLE languages (
    language_id SERIAL PRIMARY KEY,
    code        VARCHAR(10) NOT NULL UNIQUE,
    name        VARCHAR(50) NOT NULL
);

-- ===== Модуль 1. Системы, назначение, словарь, история =====
CREATE TABLE systems (
    system_id           SERIAL PRIMARY KEY,
    name                VARCHAR(150) NOT NULL UNIQUE,
    organization_id     INTEGER NOT NULL REFERENCES organizations,
    first_release_year  SMALLINT NOT NULL CHECK (first_release_year BETWEEN 1900 AND 2100),
    description         TEXT NOT NULL,
    source_url          TEXT NOT NULL,
    license_id          INTEGER NOT NULL REFERENCES licenses,
    vocabulary_openness VARCHAR(20) CHECK (vocabulary_openness IN ('открытый', 'закрытый')),
    typical_accuracy    TEXT,            -- словесная оценка; точные числа в benchmark_results
    paper_url           TEXT,
    github_url          TEXT,
    huggingface_url     TEXT,
    parameters_count    BIGINT CHECK (parameters_count > 0),
    hf_downloads        BIGINT CHECK (hf_downloads >= 0)  -- за последние 30 дней на дату сбора
);

CREATE TABLE system_languages (
    system_id   INTEGER NOT NULL REFERENCES systems ON DELETE CASCADE,
    language_id INTEGER NOT NULL REFERENCES languages,
    PRIMARY KEY (system_id, language_id)
);

CREATE TABLE tasks (
    task_id     SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    direction   VARCHAR(10) NOT NULL CHECK (direction IN ('ASR', 'TTS', 'Audio')),
    description TEXT NOT NULL
);

CREATE TABLE system_tasks (
    system_id  INTEGER NOT NULL REFERENCES systems ON DELETE CASCADE,
    task_id    INTEGER NOT NULL REFERENCES tasks,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (system_id, task_id)
);

CREATE TABLE vocabulary_types (
    vocabulary_type_id SERIAL PRIMARY KEY,
    name               VARCHAR(50) NOT NULL UNIQUE,
    min_words          INTEGER,
    max_words          INTEGER,
    CHECK (max_words IS NULL OR min_words <= max_words)
);

CREATE TABLE system_vocabulary_types (
    system_id          INTEGER NOT NULL REFERENCES systems ON DELETE CASCADE,
    vocabulary_type_id INTEGER NOT NULL REFERENCES vocabulary_types,
    PRIMARY KEY (system_id, vocabulary_type_id)
);

CREATE TABLE researchers (
    researcher_id SERIAL PRIMARY KEY,
    first_name    VARCHAR(100) NOT NULL,
    last_name     VARCHAR(100) NOT NULL,
    country       VARCHAR(100),
    birth_date    DATE,
    death_date    DATE CHECK (death_date > birth_date),
    biography     TEXT NOT NULL,
    UNIQUE (first_name, last_name)
);

CREATE TABLE historical_events (
    event_id       SERIAL PRIMARY KEY,
    name           VARCHAR(200) NOT NULL UNIQUE,
    event_date     DATE NOT NULL,
    date_precision VARCHAR(5) NOT NULL CHECK (date_precision IN ('year', 'month', 'day')),
    description    TEXT NOT NULL,
    source_url     TEXT NOT NULL
);

CREATE TABLE system_researchers (
    system_id     INTEGER NOT NULL REFERENCES systems ON DELETE CASCADE,
    researcher_id INTEGER NOT NULL REFERENCES researchers,
    role          VARCHAR(100) NOT NULL,
    PRIMARY KEY (system_id, researcher_id)
);

CREATE TABLE event_researchers (
    event_id      INTEGER NOT NULL REFERENCES historical_events ON DELETE CASCADE,
    researcher_id INTEGER NOT NULL REFERENCES researchers,
    PRIMARY KEY (event_id, researcher_id)
);

CREATE TABLE system_events (
    system_id INTEGER NOT NULL REFERENCES systems ON DELETE CASCADE,
    event_id  INTEGER NOT NULL REFERENCES historical_events ON DELETE CASCADE,
    PRIMARY KEY (system_id, event_id)
);

-- ===== Модуль 2. Дикторозависимость и тип речи =====
CREATE TABLE speaker_dependency_types (
    dependency_id     SERIAL PRIMARY KEY,
    name              VARCHAR(30) NOT NULL UNIQUE CHECK (name IN ('зависимая', 'независимая', 'адаптивная')),
    description       TEXT NOT NULL,
    requires_training BOOLEAN NOT NULL
);

CREATE TABLE system_speaker_dependency (
    system_id     INTEGER NOT NULL REFERENCES systems ON DELETE CASCADE,
    dependency_id INTEGER NOT NULL REFERENCES speaker_dependency_types,
    PRIMARY KEY (system_id, dependency_id)
);

CREATE TABLE speech_types (
    speech_type_id SERIAL PRIMARY KEY,
    name           VARCHAR(30) NOT NULL UNIQUE CHECK (name IN ('дискретная', 'непрерывная', 'спонтанная')),
    description    TEXT NOT NULL,
    key_problems   TEXT NOT NULL
);

CREATE TABLE system_speech_types (
    system_id      INTEGER NOT NULL REFERENCES systems ON DELETE CASCADE,
    speech_type_id INTEGER NOT NULL REFERENCES speech_types,
    PRIMARY KEY (system_id, speech_type_id)
);

-- ===== Модуль 3. Признаки сигнала =====
CREATE TABLE feature_extraction_methods (
    method_id     SERIAL PRIMARY KEY,
    name          VARCHAR(100) NOT NULL UNIQUE,
    principle     TEXT NOT NULL,
    advantages    TEXT NOT NULL,
    disadvantages TEXT NOT NULL,
    complexity    VARCHAR(100) NOT NULL
);

CREATE TABLE system_feature_extraction (
    system_id  INTEGER NOT NULL REFERENCES systems ON DELETE CASCADE,
    method_id  INTEGER NOT NULL REFERENCES feature_extraction_methods,
    is_primary BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (system_id, method_id)
);

-- ===== Модуль 4. Классические алгоритмы и структурные единицы =====
CREATE TABLE classical_algorithms (
    algorithm_id   SERIAL PRIMARY KEY,
    name           VARCHAR(100) NOT NULL UNIQUE,
    problem_solved TEXT NOT NULL,
    era_from       SMALLINT NOT NULL,
    era_to         SMALLINT CHECK (era_to >= era_from),  -- NULL = применяется и сейчас
    advantages     TEXT NOT NULL,
    disadvantages  TEXT NOT NULL
);

CREATE TABLE structural_units (
    unit_id           SERIAL PRIMARY KEY,
    name              VARCHAR(50) NOT NULL UNIQUE,
    context_dependent BOOLEAN NOT NULL,
    description       TEXT NOT NULL
);

CREATE TABLE system_classical_algorithms (
    system_id    INTEGER NOT NULL REFERENCES systems ON DELETE CASCADE,
    algorithm_id INTEGER NOT NULL REFERENCES classical_algorithms,
    PRIMARY KEY (system_id, algorithm_id)
);

CREATE TABLE algorithm_structural_units (
    algorithm_id INTEGER NOT NULL REFERENCES classical_algorithms ON DELETE CASCADE,
    unit_id      INTEGER NOT NULL REFERENCES structural_units,
    PRIMARY KEY (algorithm_id, unit_id)
);

-- ===== Модуль 5. Современные алгоритмы, датасеты, бенчмарки =====
CREATE TABLE modern_algorithms (
    algorithm_id          SERIAL PRIMARY KEY,
    name                  VARCHAR(100) NOT NULL UNIQUE,
    architecture          TEXT NOT NULL,
    is_end_to_end         BOOLEAN NOT NULL,
    implementation_level  SMALLINT NOT NULL CHECK (implementation_level BETWEEN 1 AND 5),
    data_requirements     TEXT NOT NULL,
    paper_url             TEXT
);

CREATE TABLE system_modern_algorithms (
    system_id    INTEGER NOT NULL REFERENCES systems ON DELETE CASCADE,
    algorithm_id INTEGER NOT NULL REFERENCES modern_algorithms,
    PRIMARY KEY (system_id, algorithm_id)
);

CREATE TABLE modern_algorithm_structural_units (
    algorithm_id INTEGER NOT NULL REFERENCES modern_algorithms ON DELETE CASCADE,
    unit_id      INTEGER NOT NULL REFERENCES structural_units,
    PRIMARY KEY (algorithm_id, unit_id)
);

CREATE TABLE datasets (
    dataset_id           SERIAL PRIMARY KEY,
    name                 VARCHAR(150) NOT NULL UNIQUE,
    description          TEXT NOT NULL,
    purpose              VARCHAR(20) NOT NULL CHECK (purpose IN ('Training', 'Evaluation', 'Benchmark')),
    total_duration_hours NUMERIC(10,1) CHECK (total_duration_hours > 0),
    sample_rate_hz       INTEGER CHECK (sample_rate_hz > 0),
    language_id          INTEGER NOT NULL REFERENCES languages,
    license_id           INTEGER NOT NULL REFERENCES licenses,
    download_url         TEXT,
    paper_url            TEXT
);

CREATE TABLE system_training_datasets (
    system_id  INTEGER NOT NULL REFERENCES systems ON DELETE CASCADE,
    dataset_id INTEGER NOT NULL REFERENCES datasets,
    PRIMARY KEY (system_id, dataset_id)
);

CREATE TABLE benchmarks (
    benchmark_id SERIAL PRIMARY KEY,
    name         VARCHAR(150) NOT NULL UNIQUE,
    task_id      INTEGER NOT NULL REFERENCES tasks,
    language_id  INTEGER NOT NULL REFERENCES languages,
    dataset_id   INTEGER REFERENCES datasets,
    audio_hours  NUMERIC(10,1) CHECK (audio_hours > 0),
    year         SMALLINT,
    url          TEXT,
    description  TEXT NOT NULL
);

CREATE TABLE metrics (
    metric_id       SERIAL PRIMARY KEY,
    name            VARCHAR(20) NOT NULL UNIQUE,
    description     TEXT NOT NULL,
    lower_is_better BOOLEAN NOT NULL,
    unit            VARCHAR(20) NOT NULL
);

CREATE TABLE benchmark_results (
    result_id     SERIAL PRIMARY KEY,
    system_id     INTEGER NOT NULL REFERENCES systems ON DELETE CASCADE,
    benchmark_id  INTEGER NOT NULL REFERENCES benchmarks,
    metric_id     INTEGER NOT NULL REFERENCES metrics,
    value         NUMERIC(8,3) NOT NULL CHECK (value >= 0),
    test_date     DATE,            -- месяц публикации отчёта
    report_url    TEXT NOT NULL,
    model_variant VARCHAR(100) NOT NULL,
    conditions    VARCHAR(200) NOT NULL,
    UNIQUE (system_id, benchmark_id, metric_id, model_variant, conditions)
);

CREATE INDEX ON benchmark_results (benchmark_id, metric_id, value);
CREATE INDEX ON systems (first_release_year);
-- у системы не больше одной основной задачи и одного основного признака
CREATE UNIQUE INDEX ON system_tasks (system_id) WHERE is_primary;
CREATE UNIQUE INDEX ON system_feature_extraction (system_id) WHERE is_primary;
