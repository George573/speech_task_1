--
-- PostgreSQL database dump
--

\restrict 4agHSMZwub7ODa4jzUT7ZRIbvJjHDleZ0gVVv7Hau4eAn1cdMP7EAnRnkc30Zj0

-- Dumped from database version 17.11 (Debian 17.11-1.pgdg12+2)
-- Dumped by pg_dump version 17.11 (Debian 17.11-1.pgdg12+2)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: algorithm_structural_units; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.algorithm_structural_units (
    algorithm_id integer NOT NULL,
    unit_id integer NOT NULL
);


--
-- Name: benchmark_results; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.benchmark_results (
    result_id integer NOT NULL,
    system_id integer NOT NULL,
    benchmark_id integer NOT NULL,
    metric_id integer NOT NULL,
    value numeric(8,3) NOT NULL,
    test_date date,
    report_url text NOT NULL,
    model_variant character varying(100) NOT NULL,
    conditions character varying(200) NOT NULL,
    CONSTRAINT benchmark_results_value_check CHECK ((value >= (0)::numeric))
);


--
-- Name: benchmark_results_result_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.benchmark_results_result_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: benchmark_results_result_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.benchmark_results_result_id_seq OWNED BY public.benchmark_results.result_id;


--
-- Name: benchmarks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.benchmarks (
    benchmark_id integer NOT NULL,
    name character varying(150) NOT NULL,
    task_id integer NOT NULL,
    language_id integer NOT NULL,
    dataset_id integer,
    audio_hours numeric(10,1),
    year smallint,
    url text,
    description text NOT NULL,
    CONSTRAINT benchmarks_audio_hours_check CHECK ((audio_hours > (0)::numeric))
);


--
-- Name: benchmarks_benchmark_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.benchmarks_benchmark_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: benchmarks_benchmark_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.benchmarks_benchmark_id_seq OWNED BY public.benchmarks.benchmark_id;


--
-- Name: classical_algorithms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.classical_algorithms (
    algorithm_id integer NOT NULL,
    name character varying(100) NOT NULL,
    problem_solved text NOT NULL,
    era_from smallint NOT NULL,
    era_to smallint,
    advantages text NOT NULL,
    disadvantages text NOT NULL,
    CONSTRAINT classical_algorithms_check CHECK ((era_to >= era_from))
);


--
-- Name: classical_algorithms_algorithm_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.classical_algorithms_algorithm_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: classical_algorithms_algorithm_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.classical_algorithms_algorithm_id_seq OWNED BY public.classical_algorithms.algorithm_id;


--
-- Name: datasets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.datasets (
    dataset_id integer NOT NULL,
    name character varying(150) NOT NULL,
    description text NOT NULL,
    purpose character varying(20) NOT NULL,
    total_duration_hours numeric(10,1),
    sample_rate_hz integer,
    language_id integer NOT NULL,
    license_id integer NOT NULL,
    download_url text,
    paper_url text,
    CONSTRAINT datasets_purpose_check CHECK (((purpose)::text = ANY ((ARRAY['Training'::character varying, 'Evaluation'::character varying, 'Benchmark'::character varying])::text[]))),
    CONSTRAINT datasets_sample_rate_hz_check CHECK ((sample_rate_hz > 0)),
    CONSTRAINT datasets_total_duration_hours_check CHECK ((total_duration_hours > (0)::numeric))
);


--
-- Name: datasets_dataset_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.datasets_dataset_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: datasets_dataset_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.datasets_dataset_id_seq OWNED BY public.datasets.dataset_id;


--
-- Name: event_researchers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.event_researchers (
    event_id integer NOT NULL,
    researcher_id integer NOT NULL
);


--
-- Name: feature_extraction_methods; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.feature_extraction_methods (
    method_id integer NOT NULL,
    name character varying(100) NOT NULL,
    principle text NOT NULL,
    advantages text NOT NULL,
    disadvantages text NOT NULL,
    complexity character varying(100) NOT NULL
);


--
-- Name: feature_extraction_methods_method_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.feature_extraction_methods_method_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: feature_extraction_methods_method_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.feature_extraction_methods_method_id_seq OWNED BY public.feature_extraction_methods.method_id;


--
-- Name: historical_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.historical_events (
    event_id integer NOT NULL,
    name character varying(200) NOT NULL,
    event_date date NOT NULL,
    date_precision character varying(5) NOT NULL,
    description text NOT NULL,
    source_url text NOT NULL,
    CONSTRAINT historical_events_date_precision_check CHECK (((date_precision)::text = ANY ((ARRAY['year'::character varying, 'month'::character varying, 'day'::character varying])::text[])))
);


--
-- Name: historical_events_event_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.historical_events_event_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: historical_events_event_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.historical_events_event_id_seq OWNED BY public.historical_events.event_id;


--
-- Name: languages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.languages (
    language_id integer NOT NULL,
    code character varying(10) NOT NULL,
    name character varying(50) NOT NULL
);


--
-- Name: languages_language_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.languages_language_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: languages_language_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.languages_language_id_seq OWNED BY public.languages.language_id;


--
-- Name: licenses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.licenses (
    license_id integer NOT NULL,
    name character varying(100) NOT NULL,
    is_open_source boolean NOT NULL
);


--
-- Name: licenses_license_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.licenses_license_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: licenses_license_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.licenses_license_id_seq OWNED BY public.licenses.license_id;


--
-- Name: metrics; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.metrics (
    metric_id integer NOT NULL,
    name character varying(20) NOT NULL,
    description text NOT NULL,
    lower_is_better boolean NOT NULL,
    unit character varying(20) NOT NULL
);


--
-- Name: metrics_metric_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.metrics_metric_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: metrics_metric_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.metrics_metric_id_seq OWNED BY public.metrics.metric_id;


--
-- Name: modern_algorithm_structural_units; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.modern_algorithm_structural_units (
    algorithm_id integer NOT NULL,
    unit_id integer NOT NULL
);


--
-- Name: modern_algorithms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.modern_algorithms (
    algorithm_id integer NOT NULL,
    name character varying(100) NOT NULL,
    architecture text NOT NULL,
    is_end_to_end boolean NOT NULL,
    implementation_level smallint NOT NULL,
    data_requirements text NOT NULL,
    paper_url text,
    CONSTRAINT modern_algorithms_implementation_level_check CHECK (((implementation_level >= 1) AND (implementation_level <= 5)))
);


--
-- Name: modern_algorithms_algorithm_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.modern_algorithms_algorithm_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: modern_algorithms_algorithm_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.modern_algorithms_algorithm_id_seq OWNED BY public.modern_algorithms.algorithm_id;


--
-- Name: organizations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.organizations (
    organization_id integer NOT NULL,
    name character varying(150) NOT NULL,
    country character varying(100)
);


--
-- Name: organizations_organization_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.organizations_organization_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: organizations_organization_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.organizations_organization_id_seq OWNED BY public.organizations.organization_id;


--
-- Name: researchers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.researchers (
    researcher_id integer NOT NULL,
    first_name character varying(100) NOT NULL,
    last_name character varying(100) NOT NULL,
    country character varying(100),
    birth_date date,
    death_date date,
    biography text NOT NULL,
    CONSTRAINT researchers_check CHECK ((death_date > birth_date))
);


--
-- Name: researchers_researcher_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.researchers_researcher_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: researchers_researcher_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.researchers_researcher_id_seq OWNED BY public.researchers.researcher_id;


--
-- Name: speaker_dependency_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.speaker_dependency_types (
    dependency_id integer NOT NULL,
    name character varying(30) NOT NULL,
    description text NOT NULL,
    requires_training boolean NOT NULL,
    CONSTRAINT speaker_dependency_types_name_check CHECK (((name)::text = ANY ((ARRAY['зависимая'::character varying, 'независимая'::character varying, 'адаптивная'::character varying])::text[])))
);


--
-- Name: speaker_dependency_types_dependency_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.speaker_dependency_types_dependency_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: speaker_dependency_types_dependency_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.speaker_dependency_types_dependency_id_seq OWNED BY public.speaker_dependency_types.dependency_id;


--
-- Name: speech_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.speech_types (
    speech_type_id integer NOT NULL,
    name character varying(30) NOT NULL,
    description text NOT NULL,
    key_problems text NOT NULL,
    CONSTRAINT speech_types_name_check CHECK (((name)::text = ANY ((ARRAY['дискретная'::character varying, 'непрерывная'::character varying, 'спонтанная'::character varying])::text[])))
);


--
-- Name: speech_types_speech_type_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.speech_types_speech_type_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: speech_types_speech_type_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.speech_types_speech_type_id_seq OWNED BY public.speech_types.speech_type_id;


--
-- Name: structural_units; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.structural_units (
    unit_id integer NOT NULL,
    name character varying(50) NOT NULL,
    context_dependent boolean NOT NULL,
    description text NOT NULL
);


--
-- Name: structural_units_unit_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.structural_units_unit_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: structural_units_unit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.structural_units_unit_id_seq OWNED BY public.structural_units.unit_id;


--
-- Name: system_classical_algorithms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_classical_algorithms (
    system_id integer NOT NULL,
    algorithm_id integer NOT NULL
);


--
-- Name: system_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_events (
    system_id integer NOT NULL,
    event_id integer NOT NULL
);


--
-- Name: system_feature_extraction; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_feature_extraction (
    system_id integer NOT NULL,
    method_id integer NOT NULL,
    is_primary boolean DEFAULT true NOT NULL
);


--
-- Name: system_languages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_languages (
    system_id integer NOT NULL,
    language_id integer NOT NULL
);


--
-- Name: system_modern_algorithms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_modern_algorithms (
    system_id integer NOT NULL,
    algorithm_id integer NOT NULL
);


--
-- Name: system_researchers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_researchers (
    system_id integer NOT NULL,
    researcher_id integer NOT NULL,
    role character varying(100) NOT NULL
);


--
-- Name: system_speaker_dependency; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_speaker_dependency (
    system_id integer NOT NULL,
    dependency_id integer NOT NULL
);


--
-- Name: system_speech_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_speech_types (
    system_id integer NOT NULL,
    speech_type_id integer NOT NULL
);


--
-- Name: system_tasks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_tasks (
    system_id integer NOT NULL,
    task_id integer NOT NULL,
    is_primary boolean DEFAULT false NOT NULL
);


--
-- Name: system_training_datasets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_training_datasets (
    system_id integer NOT NULL,
    dataset_id integer NOT NULL
);


--
-- Name: system_vocabulary_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_vocabulary_types (
    system_id integer NOT NULL,
    vocabulary_type_id integer NOT NULL
);


--
-- Name: systems; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.systems (
    system_id integer NOT NULL,
    name character varying(150) NOT NULL,
    organization_id integer NOT NULL,
    first_release_year smallint NOT NULL,
    description text NOT NULL,
    source_url text NOT NULL,
    license_id integer NOT NULL,
    vocabulary_openness character varying(20),
    typical_accuracy text,
    paper_url text,
    github_url text,
    huggingface_url text,
    parameters_count bigint,
    hf_downloads bigint,
    CONSTRAINT systems_first_release_year_check CHECK (((first_release_year >= 1900) AND (first_release_year <= 2100))),
    CONSTRAINT systems_hf_downloads_check CHECK ((hf_downloads >= 0)),
    CONSTRAINT systems_parameters_count_check CHECK ((parameters_count > 0)),
    CONSTRAINT systems_vocabulary_openness_check CHECK (((vocabulary_openness)::text = ANY ((ARRAY['открытый'::character varying, 'закрытый'::character varying])::text[])))
);


--
-- Name: systems_system_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.systems_system_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: systems_system_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.systems_system_id_seq OWNED BY public.systems.system_id;


--
-- Name: tasks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tasks (
    task_id integer NOT NULL,
    name character varying(100) NOT NULL,
    direction character varying(10) NOT NULL,
    description text NOT NULL,
    CONSTRAINT tasks_direction_check CHECK (((direction)::text = ANY ((ARRAY['ASR'::character varying, 'TTS'::character varying, 'Audio'::character varying])::text[])))
);


--
-- Name: tasks_task_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tasks_task_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tasks_task_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tasks_task_id_seq OWNED BY public.tasks.task_id;


--
-- Name: vocabulary_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vocabulary_types (
    vocabulary_type_id integer NOT NULL,
    name character varying(50) NOT NULL,
    min_words integer,
    max_words integer,
    CONSTRAINT vocabulary_types_check CHECK (((max_words IS NULL) OR (min_words <= max_words)))
);


--
-- Name: vocabulary_types_vocabulary_type_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.vocabulary_types_vocabulary_type_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: vocabulary_types_vocabulary_type_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.vocabulary_types_vocabulary_type_id_seq OWNED BY public.vocabulary_types.vocabulary_type_id;


--
-- Name: benchmark_results result_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmark_results ALTER COLUMN result_id SET DEFAULT nextval('public.benchmark_results_result_id_seq'::regclass);


--
-- Name: benchmarks benchmark_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmarks ALTER COLUMN benchmark_id SET DEFAULT nextval('public.benchmarks_benchmark_id_seq'::regclass);


--
-- Name: classical_algorithms algorithm_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.classical_algorithms ALTER COLUMN algorithm_id SET DEFAULT nextval('public.classical_algorithms_algorithm_id_seq'::regclass);


--
-- Name: datasets dataset_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.datasets ALTER COLUMN dataset_id SET DEFAULT nextval('public.datasets_dataset_id_seq'::regclass);


--
-- Name: feature_extraction_methods method_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feature_extraction_methods ALTER COLUMN method_id SET DEFAULT nextval('public.feature_extraction_methods_method_id_seq'::regclass);


--
-- Name: historical_events event_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historical_events ALTER COLUMN event_id SET DEFAULT nextval('public.historical_events_event_id_seq'::regclass);


--
-- Name: languages language_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.languages ALTER COLUMN language_id SET DEFAULT nextval('public.languages_language_id_seq'::regclass);


--
-- Name: licenses license_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.licenses ALTER COLUMN license_id SET DEFAULT nextval('public.licenses_license_id_seq'::regclass);


--
-- Name: metrics metric_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.metrics ALTER COLUMN metric_id SET DEFAULT nextval('public.metrics_metric_id_seq'::regclass);


--
-- Name: modern_algorithms algorithm_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.modern_algorithms ALTER COLUMN algorithm_id SET DEFAULT nextval('public.modern_algorithms_algorithm_id_seq'::regclass);


--
-- Name: organizations organization_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.organizations ALTER COLUMN organization_id SET DEFAULT nextval('public.organizations_organization_id_seq'::regclass);


--
-- Name: researchers researcher_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.researchers ALTER COLUMN researcher_id SET DEFAULT nextval('public.researchers_researcher_id_seq'::regclass);


--
-- Name: speaker_dependency_types dependency_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.speaker_dependency_types ALTER COLUMN dependency_id SET DEFAULT nextval('public.speaker_dependency_types_dependency_id_seq'::regclass);


--
-- Name: speech_types speech_type_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.speech_types ALTER COLUMN speech_type_id SET DEFAULT nextval('public.speech_types_speech_type_id_seq'::regclass);


--
-- Name: structural_units unit_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.structural_units ALTER COLUMN unit_id SET DEFAULT nextval('public.structural_units_unit_id_seq'::regclass);


--
-- Name: systems system_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.systems ALTER COLUMN system_id SET DEFAULT nextval('public.systems_system_id_seq'::regclass);


--
-- Name: tasks task_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks ALTER COLUMN task_id SET DEFAULT nextval('public.tasks_task_id_seq'::regclass);


--
-- Name: vocabulary_types vocabulary_type_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vocabulary_types ALTER COLUMN vocabulary_type_id SET DEFAULT nextval('public.vocabulary_types_vocabulary_type_id_seq'::regclass);


--
-- Data for Name: algorithm_structural_units; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.algorithm_structural_units (algorithm_id, unit_id) FROM stdin;
1	4
2	1
2	2
2	4
3	2
3	6
4	2
4	6
5	4
6	1
6	2
6	4
7	1
7	4
8	1
9	3
\.


--
-- Data for Name: benchmark_results; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.benchmark_results (result_id, system_id, benchmark_id, metric_id, value, test_date, report_url, model_variant, conditions) FROM stdin;
1	9	1	1	3.800	\N	https://github.com/kaldi-asr/kaldi/blob/master/egs/librispeech/s5/local/chain/tuning/run_tdnn_1d.sh	tdnn_1d_sp	большая 4-граммная LM (fglarge)
2	12	1	1	7.060	2020-12-01	https://github.com/mozilla/DeepSpeech/releases/tag/v0.9.3	0.9.3 en-US	с внешним scorer
3	17	1	1	1.800	2020-06-01	https://arxiv.org/abs/2006.11477	Large LV-60k	с внешней LM
4	18	1	1	1.900	2020-05-01	https://arxiv.org/abs/2005.08100	Conformer-L	с внешней LM
5	18	1	1	2.100	2020-05-01	https://arxiv.org/abs/2005.08100	Conformer-L	без внешней LM
6	15	1	1	1.800	2022-01-01	https://github.com/espnet/espnet/blob/master/egs2/librispeech/asr1/README.md	Conformer + WavLM	с Transformer LM
7	15	1	2	0.600	2022-01-01	https://github.com/espnet/espnet/blob/master/egs2/librispeech/asr1/README.md	Conformer + WavLM	с Transformer LM
8	21	1	1	2.500	2022-12-01	https://arxiv.org/abs/2212.04356	large-v2	beam search и temperature fallback
9	21	1	1	2.700	2022-12-01	https://arxiv.org/abs/2212.04356	large-v2	greedy decoding
10	22	1	1	1.690	\N	https://huggingface.co/nvidia/parakeet-tdt-0.6b-v2	0.6B v2	greedy, без внешней LM
11	16	1	1	5.690	\N	https://alphacephei.com/vosk/models	vosk-model-en-us-0.22	по таблице разработчика
12	16	3	1	4.400	\N	https://alphacephei.com/vosk/models	vosk-model-ru-0.42	по таблице разработчика
13	10	2	1	16.000	2014-12-01	https://arxiv.org/abs/1412.5567	ансамбль, SWB + Fisher	с N-граммной LM
14	11	5	3	4.210	2016-09-01	https://arxiv.org/abs/1609.03499	WaveNet (L+F)	условие по лингвистическим признакам и F0
15	14	5	3	4.530	2017-12-01	https://arxiv.org/abs/1712.05884	Tacotron 2 + WaveNet	естественная речь: 4.58
16	19	4	3	3.830	2020-06-01	https://arxiv.org/abs/2006.04558	Mel + Parallel WaveGAN	естественная речь: 4.30
17	20	4	3	4.430	2021-06-01	https://arxiv.org/abs/2106.06103	VITS	естественная речь: 4.46
18	17	6	4	4.750	2021-05-01	https://arxiv.org/abs/2105.01051	Large LV-60k	распознавание фонем, замороженный энкодер
19	17	6	6	87.110	2021-05-01	https://arxiv.org/abs/2105.01051	Large LV-60k	извлечение слотов, замороженный энкодер
20	17	7	5	5.650	2021-05-01	https://arxiv.org/abs/2105.01051	Large LV-60k	верификация диктора, замороженный энкодер
\.


--
-- Data for Name: benchmarks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.benchmarks (benchmark_id, name, task_id, language_id, dataset_id, audio_hours, year, url, description) FROM stdin;
1	LibriSpeech test-clean	2	1	1	5.4	2015	https://www.openslr.org/12	Чистая читаемая речь
2	Switchboard Hub5'00 (full)	2	1	5	\N	2000	https://catalog.ldc.upenn.edu/LDC2002S09	Телефонные разговоры, самый трудный из английских наборов здесь
3	Golos Crowd test	2	2	9	\N	2021	https://github.com/sberdevices/golos	Русские краудсорсинговые записи
4	LJ Speech (MOS)	7	1	3	\N	2017	https://keithito.com/LJ-Speech-Dataset/	Субъективная оценка; протоколы разных статей различаются
5	Google NA English (MOS)	7	1	12	\N	2016	\N	Закрытый внутренний тест Google
6	SUPERB	2	1	\N	\N	2021	https://superbbenchmark.github.io/	Набор задач для самообучаемых представлений
7	VoxCeleb	8	1	\N	\N	2017	https://www.robots.ox.ac.uk/~vgg/data/voxceleb/	Речь знаменитостей из видео; проверка личности по голосу
\.


--
-- Data for Name: classical_algorithms; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.classical_algorithms (algorithm_id, name, problem_solved, era_from, era_to, advantages, disadvantages) FROM stdin;
1	Динамическое программирование (DTW)	Нелинейное выравнивание двух реализаций слова по времени	1968	\N	Прост, не требует большого обучения	Плохо масштабируется на большой словарь и много дикторов
2	HMM	Моделирование последовательности скрытых состояний речи	1975	\N	Строгая вероятностная модель переменной длительности	Допущения о марковости и независимости наблюдений
3	GMM	Вероятность акустического вектора в состоянии HMM	1980	2012	Эффективное обучение алгоритмом EM	Уступает нейросетям на коррелированных признаках
4	Алгоритм Витерби	Поиск наиболее вероятной последовательности состояний	1967	\N	Точный поиск за полиномиальное время	Нужны отсечения при большом графе
5	N-граммы	Языковая модель: вероятность слова по предыдущим	1975	\N	Быстрые и простые	Короткий контекст, разреженность
6	WFST	Объединение акустики, лексикона и языковой модели в один граф	2000	\N	Единый оптимизированный граф декодирования	Большой расход памяти на построение
7	Лучевой поиск	Обход графа слов и произношений с отсечением слабых гипотез	1976	\N	Резко сокращает перебор	Может отбросить верную гипотезу
8	Формантный синтез	Порождение речи по правилам из формант и шума	1939	\N	Компактен, управляем	Роботизированное звучание
9	Конкатенативный синтез	Склейка записанных фрагментов речи	1990	\N	Естественно на похожих на запись фразах	Большая база, заметные стыки
\.


--
-- Data for Name: datasets; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.datasets (dataset_id, name, description, purpose, total_duration_hours, sample_rate_hz, language_id, license_id, download_url, paper_url) FROM stdin;
1	LibriSpeech	Читаемая речь из аудиокниг LibriVox	Training	1000.0	16000	1	10	https://www.openslr.org/12	\N
2	Libri-Light	Крупный неразмеченный корпус аудиокниг	Training	60000.0	16000	1	15	https://github.com/facebookresearch/libri-light	https://arxiv.org/abs/1912.07875
3	LJ Speech	13 100 фраз одной дикторки для синтеза речи	Training	24.0	22050	1	12	https://keithito.com/LJ-Speech-Dataset/	\N
4	Switchboard-1	Телефонные разговоры	Training	260.0	8000	1	4	https://catalog.ldc.upenn.edu/LDC97S62	\N
5	2000 HUB5 English	Оценочный набор телефонных разговоров Hub5'00	Evaluation	\N	8000	1	4	https://catalog.ldc.upenn.edu/LDC2002S09	\N
6	Fisher	Телефонные разговоры, около 2000 часов в двух частях (LDC2004S13 и LDC2005S13)	Training	2000.0	8000	1	4	https://catalog.ldc.upenn.edu/LDC2004S13	\N
7	Granary (английская часть)	Сводный корпус NVIDIA: размеченная и псевдоразмеченная речь	Training	120000.0	16000	1	13	https://huggingface.co/datasets/nvidia/Granary	https://arxiv.org/abs/2505.13404
8	TIMIT	Фонетически размеченный корпус	Benchmark	5.4	16000	1	4	https://catalog.ldc.upenn.edu/LDC93S1	\N
9	Golos	Русскоязычный корпус команд и запросов (Сбер)	Training	1240.0	16000	2	14	https://www.openslr.org/114/	https://arxiv.org/abs/2106.10161
10	VCTK	Многодикторный английский корпус	Training	44.0	48000	1	10	https://datashare.ed.ac.uk/handle/10283/3443	\N
11	Common Voice	Краудсорсинговый корпус Mozilla	Training	\N	48000	4	11	https://commonvoice.mozilla.org	https://arxiv.org/abs/1912.06670
12	Google North American English TTS	Внутренний корпус одной дикторки (24.6 ч)	Training	24.6	\N	1	1	\N	\N
13	WebSpeech (Whisper)	Внутренний корпус OpenAI из веб-аудио	Training	680000.0	16000	4	1	\N	https://arxiv.org/abs/2212.04356
\.


--
-- Data for Name: event_researchers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.event_researchers (event_id, researcher_id) FROM stdin;
1	1
2	2
3	3
4	5
10	7
7	4
8	6
9	10
5	8
11	13
12	14
14	19
15	20
16	24
18	29
19	33
\.


--
-- Data for Name: feature_extraction_methods; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.feature_extraction_methods (method_id, name, principle, advantages, disadvantages, complexity) FROM stdin;
1	FFT	Быстрое преобразование Фурье кадра сигнала	Быстро, точное частотное представление	Предполагает стационарность внутри кадра	O(N log N) на кадр
2	Спектрограмма	Последовательность спектров коротких оконных кадров	Сохраняет частотно-временную картину	Компромисс разрешения по времени и частоте; высокая размерность	O(T·N log N)
3	Лог-мел фильтробанк	Энергии спектра в мел-полосах с логарифмированием	Учитывает особенности слуха; стандарт для нейросетей	Признаки коррелированы, фаза теряется	O(N log N + N·M) на кадр
4	MFCC	Мел-фильтробанк, логарифм и дискретное косинусное преобразование	Компактны и слабо коррелированы, удобны для GMM	Чувствительны к шуму, теряют часть информации	O(N log N + M·K) на кадр
5	LPC	Линейное предсказание: огибающая спектра как all-pole фильтр	Компактная модель речевого тракта	Плохо описывает носовые и шумные звуки	O(N·p + p²) на кадр
6	Анализ формант	Отслеживание резонансных частот аналоговыми фильтрами	Физически интерпретируем	Ненадёжен для согласных и разных дикторов	O(N) на кадр
7	Полосовые фильтры	Сравнение энергии сигнала в нескольких частотных полосах	Реализуется простой аналоговой схемой	Очень грубое описание спектра	O(N) на полосу
8	Wavelet	Разложение по масштабируемым локализованным функциям	Разное разрешение на разных частотах; хорош для взрывных звуков	Выбор базиса; мало распространён в ASR	O(N) для дискретного преобразования
9	Сырой сигнал	Свёрточные слои выучивают признаки прямо из отсчётов	Нет ручного конструирования признаков	Требует много данных и вычислений	Зависит от размера сети
\.


--
-- Data for Name: historical_events; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.historical_events (event_id, name, event_date, date_precision, description, source_url) FROM stdin;
1	Демонстрация Voder на Всемирной выставке	1939-01-01	year	Первый публичный показ электронного синтеза речи	https://en.wikipedia.org/wiki/Voder
2	Создание распознавателя цифр Audrey	1952-01-01	year	Первая известная система распознавания произнесённых цифр	https://en.wikipedia.org/wiki/Speech_recognition#History
3	Показ IBM Shoebox на выставке в Сиэтле	1962-01-01	year	Публичная демонстрация машины, понимающей 16 слов	https://en.wikipedia.org/wiki/IBM_Shoebox
4	Динамическое программирование для распознавания слов	1968-01-01	year	Работа Т. К. Винцюка о выравнивании речи по времени	https://doi.org/10.1007/BF01074755
5	Старт программы DARPA Speech Understanding Research	1971-01-01	year	Пятилетняя программа распознавания слитной речи, итогом стала в том числе Harpy	https://en.wikipedia.org/wiki/Speech_recognition#History
6	Первая конференция ICASSP	1976-01-01	year	Главная конференция IEEE по обработке сигналов и речи	https://en.wikipedia.org/wiki/International_Conference_on_Acoustics,_Speech,_and_Signal_Processing
7	Распознаватель цифр NEC	1963-01-01	year	Аппаратный распознаватель цифр К. Нагаты и коллег	https://web.ece.ucsb.edu/Faculty/Rabiner/ece259/Reprints/354_LALI-ASRHistory-final-10-8.pdf
8	Распознавание на основе линейного предсказания	1975-02-01	month	Статья Ф. Итакуры о мере близости для LPC	https://doi.org/10.1109/TASSP.1975.1162641
9	Статистический подход к распознаванию речи в IBM	1976-04-01	month	Статья Ф. Елинека в Proceedings of the IEEE	https://doi.org/10.1109/PROC.1976.10159
10	Алгоритм DTW Сакоэ — Тибы	1978-02-01	month	Оптимизация динамического программирования для распознавания слов	https://doi.org/10.1109/TASSP.1978.1163055
11	Мел-кепстральные коэффициенты (Davis, Mermelstein)	1980-01-01	year	Сравнение признаков, закрепившее MFCC как стандарт	https://en.wikipedia.org/wiki/Mel-frequency_cepstrum
12	Туториал Рабинера по HMM	1989-02-01	month	Обзор в Proceedings of the IEEE, сделавший HMM общедоступным инструментом	https://ieeexplore.ieee.org/document/18626
13	Выход Dragon NaturallySpeaking	1997-01-01	year	Слитная диктовка на обычном ПК	https://en.wikipedia.org/wiki/Dragon_NaturallySpeaking
14	Публикация CTC	2006-01-01	year	Обучение нейросетей без пофреймовой разметки (ICML 2006)	https://www.cs.toronto.edu/~graves/icml_2006.pdf
15	Переход на DNN-HMM	2012-11-01	month	Совместная статья четырёх лабораторий о DNN в акустическом моделировании	https://www.cs.toronto.edu/~hinton/absps/DNN-2012-proof.pdf
16	Публикация WaveNet	2016-09-01	month	Нейросетевая генерация сигнала резко повысила естественность синтеза	https://arxiv.org/abs/1609.03499
17	Публикация Transformer	2017-06-01	month	Статья «Attention Is All You Need»	https://arxiv.org/abs/1706.03762
18	Публикация wav2vec 2.0	2020-06-01	month	Самообучение резко снизило потребность в разметке	https://arxiv.org/abs/2006.11477
19	Выпуск Whisper	2022-09-01	month	Открытая многоязычная модель большого масштаба	https://github.com/openai/whisper
\.


--
-- Data for Name: languages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.languages (language_id, code, name) FROM stdin;
1	en	Английский
2	ru	Русский
3	zh	Китайский
4	multi	Многоязычный
\.


--
-- Data for Name: licenses; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.licenses (license_id, name, is_open_source) FROM stdin;
1	Proprietary	f
2	Research prototype	f
3	Code not released	f
4	LDC License	f
5	Apache-2.0	t
6	MIT	t
7	MPL-2.0	t
8	BSD-style	t
9	MIT-style (Festival)	t
10	CC-BY-4.0	t
11	CC0-1.0	t
12	Public Domain	t
13	Mixed (multiple sources)	f
14	Custom (Golos)	f
15	Custom (Libri-Light)	f
\.


--
-- Data for Name: metrics; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.metrics (metric_id, name, description, lower_is_better, unit) FROM stdin;
1	WER	Доля ошибок по словам: замены, вставки и удаления к числу слов эталона	t	%
2	CER	Доля ошибок по символам	t	%
3	MOS	Средняя субъективная оценка качества речи по шкале 1–5	f	балл
4	PER	Доля ошибок по фонемам	t	%
5	EER	Равная вероятность ложного допуска и отказа	t	%
6	F1	Гармоническое среднее точности и полноты	f	%
7	RTF	Время обработки к длительности звука	t	отн.
\.


--
-- Data for Name: modern_algorithm_structural_units; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.modern_algorithm_structural_units (algorithm_id, unit_id) FROM stdin;
1	6
3	5
3	1
3	7
4	5
4	7
5	5
5	7
9	8
\.


--
-- Data for Name: modern_algorithms; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.modern_algorithms (algorithm_id, name, architecture, is_end_to_end, implementation_level, data_requirements, paper_url) FROM stdin;
1	DNN-HMM (TDNN)	Нейросеть оценивает состояния HMM	f	4	Сотни часов с выравниванием	https://www.cs.toronto.edu/~hinton/absps/DNN-2012-proof.pdf
2	RNN	Рекуррентные сети (BiRNN, LSTM)	f	2	Сотни и тысячи часов	https://arxiv.org/abs/1303.5778
3	CTC	Функция потерь для выравнивания без разметки границ	t	2	Пары «аудио — текст», от сотен часов	https://www.cs.toronto.edu/~graves/icml_2006.pdf
4	RNN-T	Transducer: энкодер, предсказатель и объединяющая сеть	t	4	Тысячи часов, подходит для потоковой работы	https://arxiv.org/abs/1211.3711
5	Attention Encoder-Decoder	Декодер с вниманием к выходам энкодера	t	3	Тысячи часов размеченных пар	https://arxiv.org/abs/1508.01211
6	Transformer	Многоголовое самовнимание без рекуррентности	t	3	Большие корпуса	https://arxiv.org/abs/1706.03762
7	Conformer	Самовнимание и depthwise-свёртка в макарон-блоке	t	4	Большие корпуса, аугментация SpecAugment	https://arxiv.org/abs/2005.08100
8	Self-supervised pretraining	Предобучение на неразмеченном звуке	t	5	Десятки тысяч часов без разметки и мало разметки	https://arxiv.org/abs/2006.11477
9	Причинные расширенные свёртки	Авторегрессионная свёрточная сеть (WaveNet)	f	4	Десятки часов записи диктора	https://arxiv.org/abs/1609.03499
10	VAE + Flow + GAN	Вариационный вывод, нормализующие потоки, состязательное обучение	t	5	Десятки часов пар «текст — аудио»	https://arxiv.org/abs/2106.06103
\.


--
-- Data for Name: organizations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.organizations (organization_id, name, country) FROM stdin;
1	Bell Labs	США
2	IBM	США
3	Carnegie Mellon University	США
4	Dragon Systems	США
5	Digital Equipment Corporation	США
6	University of Edinburgh	Великобритания
7	Kaldi Project (Povey et al.)	\N
8	Baidu Research	США
9	Mozilla	США
10	Google	США
11	Google DeepMind	Великобритания
12	Meta AI	США
13	OpenAI	США
14	ESPnet Project	\N
15	NVIDIA	США
16	Alpha Cephei	\N
17	Яндекс	Россия
18	Microsoft Research Asia и Zhejiang University	Китай
19	Kakao Enterprise и KAIST	Южная Корея
\.


--
-- Data for Name: researchers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.researchers (researcher_id, first_name, last_name, country, birth_date, death_date, biography) FROM stdin;
1	Homer	Dudley	США	1896-11-14	\N	Инженер Bell Labs, создатель вокодера и Voder
2	K. H.	Davis	США	\N	\N	Bell Labs, один из авторов распознавателя цифр Audrey
3	William C.	Dersch	США	\N	\N	Инженер IBM, разработчик Shoebox
4	Kuniichi	Nagata	Япония	\N	\N	NEC, работы по аппаратному распознаванию цифр
5	Тарас	Винцюк	СССР / Украина	1939-03-10	2012-05-29	Киевская школа: динамическое программирование для распознавания слов
6	Fumitada	Itakura	Япония	1940-08-06	\N	Один из создателей линейного предсказания речи
7	Hiroaki	Sakoe	Япония	\N	\N	NEC, алгоритм DTW с ограничениями Сакоэ — Тиба
8	Raj	Reddy	Индия / США	1937-06-13	\N	Пионер распознавания слитной речи, лауреат премии Тьюринга
9	Bruce	Lowerre	США	\N	\N	Автор системы Harpy
10	Frederick	Jelinek	Чехия / США	1932-11-18	2010-09-14	Руководил статистическим подходом к ASR в IBM
11	James K.	Baker	США	\N	\N	Применил HMM в ASR, сооснователь Dragon Systems
12	Janet M.	Baker	США	\N	\N	Сооснователь Dragon Systems
13	Paul	Mermelstein	\N	\N	\N	Соавтор работы о мел-кепстральных признаках
14	Lawrence	Rabiner	США	1943-09-28	\N	Автор классического обзора HMM для распознавания речи
15	Dennis H.	Klatt	США	1938-03-31	1988-12-30	Формантный синтез, основа DECtalk
16	Kai-Fu	Lee	Тайвань / США	1961-12-03	\N	Создал систему Sphinx в CMU
17	Alan W.	Black	\N	\N	\N	Один из авторов Festival
18	Paul	Taylor	\N	\N	\N	Один из авторов Festival
19	Alex	Graves	\N	\N	\N	Автор CTC и RNN-T
20	Geoffrey	Hinton	Великобритания / Канада	1947-12-06	\N	Глубокое обучение; DNN для акустического моделирования
21	Daniel	Povey	Великобритания	\N	\N	Основной автор Kaldi
22	Awni	Hannun	\N	\N	\N	Первый автор Deep Speech
23	Andrew	Ng	США	1976-04-18	\N	Соавтор Deep Speech
24	Aäron	van den Oord	\N	\N	\N	Первый автор WaveNet
25	Yuxuan	Wang	\N	\N	\N	Автор Tacotron
26	Jonathan	Shen	\N	\N	\N	Первый автор Tacotron 2
27	Shinji	Watanabe	\N	\N	\N	Руководитель ESPnet
28	Николай	Шмырёв	Россия	\N	\N	Основной разработчик Vosk
29	Alexei	Baevski	\N	\N	\N	Первый автор wav2vec 2.0
30	Anmol	Gulati	\N	\N	\N	Первый автор Conformer
31	Yi	Ren	\N	\N	\N	Первый автор FastSpeech 2
32	Jaehyeon	Kim	\N	\N	\N	Первый автор VITS
33	Alec	Radford	\N	\N	\N	Первый автор статьи о Whisper
\.


--
-- Data for Name: speaker_dependency_types; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.speaker_dependency_types (dependency_id, name, description, requires_training) FROM stdin;
1	зависимая	Настроена на голос конкретного диктора	t
2	независимая	Работает с любым диктором без настройки	f
3	адаптивная	Работает сразу и улучшается на образцах голоса диктора	t
\.


--
-- Data for Name: speech_types; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.speech_types (speech_type_id, name, description, key_problems) FROM stdin;
1	дискретная	Слова произносятся раздельно, с паузами	Определение границ слова; неестественный темп для пользователя
2	непрерывная	Слитное произнесение фраз	Неизвестные границы слов, коартикуляция
3	спонтанная	Неподготовленная разговорная речь	Оговорки, повторы, паузы-заполнители, перебивания, шум
\.


--
-- Data for Name: structural_units; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.structural_units (unit_id, name, context_dependent, description) FROM stdin;
1	фонема	f	Минимальная смыслоразличительная единица звука
2	трифон	t	Фонема с учётом левого и правого соседей
3	дифон	t	Участок от середины одной фонемы до середины следующей
4	слово	f	Целое слово как единица распознавания
5	графема	f	Буква или знак письменности
6	сенон	t	Связанное состояние контекстно-зависимой HMM
7	подслово (BPE)	f	Часто встречающийся фрагмент слова из обученного словаря
8	отсчёт сигнала	f	Отдельное значение звуковой волны
\.


--
-- Data for Name: system_classical_algorithms; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.system_classical_algorithms (system_id, algorithm_id) FROM stdin;
1	8
4	7
5	8
6	2
6	4
6	5
7	9
8	2
8	3
8	5
9	2
9	3
9	6
9	5
9	4
10	5
12	5
16	2
16	6
16	5
16	4
17	5
\.


--
-- Data for Name: system_events; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.system_events (system_id, event_id) FROM stdin;
1	1
2	2
3	3
4	5
8	13
9	15
10	14
12	14
11	16
14	16
18	17
19	17
21	17
17	18
21	19
\.


--
-- Data for Name: system_feature_extraction; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.system_feature_extraction (system_id, method_id, is_primary) FROM stdin;
2	6	t
3	7	t
4	5	t
6	5	t
6	4	f
7	5	t
8	4	t
9	4	t
9	3	f
10	2	t
10	1	f
11	9	t
12	4	t
14	3	t
15	3	t
15	9	f
16	4	t
17	9	t
18	3	t
19	3	t
20	2	t
21	3	t
22	3	t
\.


--
-- Data for Name: system_languages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.system_languages (system_id, language_id) FROM stdin;
1	1
2	1
3	1
4	1
5	1
6	1
7	1
8	1
9	4
10	1
11	1
11	3
12	1
12	3
13	2
14	1
15	4
16	4
16	2
16	1
17	1
18	1
19	1
20	1
21	4
21	1
21	2
22	1
\.


--
-- Data for Name: system_modern_algorithms; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.system_modern_algorithms (system_id, algorithm_id) FROM stdin;
9	1
10	2
10	3
11	9
12	2
12	3
14	2
14	5
14	9
15	6
15	7
15	3
15	5
15	4
16	1
17	8
17	6
17	3
18	7
18	6
18	4
19	6
20	10
20	6
21	6
21	5
22	7
22	4
\.


--
-- Data for Name: system_researchers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.system_researchers (system_id, researcher_id, role) FROM stdin;
1	1	создатель
2	2	разработчик
3	3	разработчик
4	9	ключевой разработчик
4	8	научный руководитель
6	16	создатель
6	8	научный руководитель
5	15	автор алгоритмов синтеза
7	17	ключевой разработчик
7	18	ключевой разработчик
9	21	создатель
10	22	первый автор
10	23	руководитель
11	24	первый автор
14	26	первый автор
14	25	соавтор
15	27	руководитель проекта
16	28	ключевой разработчик
17	29	первый автор
18	30	первый автор
19	31	первый автор
20	32	первый автор
21	33	первый автор
8	11	сооснователь компании-разработчика
8	12	сооснователь компании-разработчика
\.


--
-- Data for Name: system_speaker_dependency; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.system_speaker_dependency (system_id, dependency_id) FROM stdin;
2	1
4	3
6	2
8	3
9	2
9	3
10	2
12	2
13	2
15	2
16	2
16	3
17	2
18	2
21	2
22	2
\.


--
-- Data for Name: system_speech_types; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.system_speech_types (system_id, speech_type_id) FROM stdin;
2	1
3	1
4	2
6	2
8	2
9	2
9	3
10	2
10	3
12	2
13	2
13	3
15	2
15	3
16	2
16	3
17	2
18	2
21	2
21	3
22	2
22	3
\.


--
-- Data for Name: system_tasks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.system_tasks (system_id, task_id, is_primary) FROM stdin;
1	6	t
2	1	t
3	1	t
4	2	t
5	7	t
6	2	t
7	7	t
8	3	t
9	2	t
9	1	f
10	2	t
11	9	t
11	7	f
12	2	t
13	4	t
13	7	f
13	2	f
14	7	t
15	2	t
15	7	f
16	2	t
16	1	f
17	2	t
18	2	t
19	7	t
20	7	t
21	2	t
21	5	f
22	2	t
\.


--
-- Data for Name: system_training_datasets; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.system_training_datasets (system_id, dataset_id) FROM stdin;
9	1
10	4
12	1
12	11
17	1
17	2
18	1
15	1
21	13
22	1
19	3
20	3
20	10
11	12
14	12
22	7
10	6
12	6
12	4
\.


--
-- Data for Name: system_vocabulary_types; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.system_vocabulary_types (system_id, vocabulary_type_id) FROM stdin;
1	5
2	1
3	1
4	3
5	5
6	2
6	3
7	5
8	3
8	4
9	3
9	4
10	4
11	5
12	4
13	4
14	5
15	4
16	3
16	4
17	4
18	4
19	5
20	5
21	4
22	4
\.


--
-- Data for Name: systems; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.systems (system_id, name, organization_id, first_release_year, description, source_url, license_id, vocabulary_openness, typical_accuracy, paper_url, github_url, huggingface_url, parameters_count, hf_downloads) FROM stdin;
1	Voder	1	1939	Первый электронный синтезатор речи; звуками управлял оператор с клавиатуры и педалей	https://en.wikipedia.org/wiki/Voder	2	открытый	\N	\N	\N	\N	\N	\N
2	Audrey	1	1952	Аналоговый распознаватель цифр от 0 до 9, настраиваемый на конкретного диктора	https://web.ece.ucsb.edu/Faculty/Rabiner/ece259/Reprints/354_LALI-ASRHistory-final-10-8.pdf	2	закрытый	высокая на цифрах своего диктора	\N	\N	\N	\N	\N
3	IBM Shoebox	2	1961	Распознавал 16 слов: цифры и арифметические команды	https://en.wikipedia.org/wiki/IBM_Shoebox	2	закрытый	\N	\N	\N	\N	\N	\N
4	Harpy	3	1976	Система программы DARPA SUR: слитная речь, словарь 1011 слов, поиск по графу	https://en.wikipedia.org/wiki/Speech_recognition#History	2	закрытый	\N	\N	\N	\N	\N	\N
5	DECtalk	5	1984	Коммерческий формантный синтезатор на основе работ Д. Клатта	https://en.wikipedia.org/wiki/DECtalk	1	открытый	разборчивая, но роботизированная речь	\N	\N	\N	\N	\N
6	CMU Sphinx	3	1988	Дикторонезависимое распознавание слитной речи на HMM	https://en.wikipedia.org/wiki/CMU_Sphinx	8	открытый	\N	\N	https://github.com/cmusphinx	\N	\N	\N
7	Festival	6	1996	Открытый фреймворк синтеза речи, конкатенативный подход	https://en.wikipedia.org/wiki/Festival_Speech_Synthesis_System	9	открытый	\N	\N	https://github.com/festvox/festival	\N	\N	\N
8	Dragon NaturallySpeaking	4	1997	Первый массовый продукт слитной диктовки для ПК	https://en.wikipedia.org/wiki/Dragon_NaturallySpeaking	1	открытый	растёт после адаптации к диктору	\N	\N	\N	\N	\N
9	Kaldi	7	2011	Инструментарий ASR: GMM-HMM и DNN-HMM, декодирование на WFST	https://kaldi-asr.org/doc/about.html	5	открытый	WER около 4 % на чистой читаемой речи	\N	https://github.com/kaldi-asr/kaldi	\N	\N	\N
10	Deep Speech (Baidu)	8	2014	End-to-end ASR: рекуррентная сеть с CTC поверх спектрограмм	https://arxiv.org/abs/1412.5567	3	открытый	WER 16 % на телефонных разговорах	https://arxiv.org/abs/1412.5567	\N	\N	\N	\N
11	WaveNet	11	2016	Авторегрессионная генерация сигнала отсчёт за отсчётом	https://deepmind.google/discover/blog/wavenet-a-generative-model-for-raw-audio/	3	открытый	MOS выше 4	https://arxiv.org/abs/1609.03499	\N	\N	\N	\N
12	DeepSpeech (Mozilla)	9	2017	Открытая реализация идей Deep Speech на TensorFlow; развитие прекращено	https://github.com/mozilla/DeepSpeech	7	открытый	WER около 7 % на чистой речи	https://arxiv.org/abs/1412.5567	https://github.com/mozilla/DeepSpeech	\N	\N	\N
13	Алиса	17	2017	Голосовой ассистент с собственными распознаванием и синтезом речи	https://ru.wikipedia.org/wiki/Алиса_(голосовой_помощник)	1	открытый	\N	\N	\N	\N	\N	\N
14	Tacotron 2	10	2017	Seq2seq с вниманием: текст в мел-спектрограмму, затем вокодер WaveNet	https://arxiv.org/abs/1712.05884	3	открытый	MOS около 4.5	https://arxiv.org/abs/1712.05884	\N	\N	\N	\N
15	ESPnet	14	2018	Открытый end-to-end инструментарий ASR и TTS	https://arxiv.org/abs/1804.00015	5	открытый	WER около 2 % на чистой читаемой речи	https://arxiv.org/abs/1804.00015	https://github.com/espnet/espnet	\N	\N	\N
16	Vosk	16	2019	Офлайн-распознавание на базе Kaldi, в том числе для русского языка	https://alphacephei.com/vosk/models	5	открытый	WER от 4 до 36 % в зависимости от условий (русская модель)	\N	https://github.com/alphacep/vosk-api	\N	\N	\N
17	wav2vec 2.0	12	2020	Самообучение на неразмеченном звуке с последующим дообучением на CTC	https://arxiv.org/abs/2006.11477	5	открытый	WER около 2 % на чистой читаемой речи	https://arxiv.org/abs/2006.11477	https://github.com/facebookresearch/fairseq	https://huggingface.co/facebook/wav2vec2-large-960h-lv60-self	317380000	244504
18	Conformer	10	2020	Энкодер, объединяющий свёртки и самовнимание	https://arxiv.org/abs/2005.08100	3	открытый	WER около 2 % на чистой читаемой речи	https://arxiv.org/abs/2005.08100	\N	\N	\N	\N
19	FastSpeech 2	18	2020	Неавторегрессионный параллельный синтез мел-спектрограмм	https://arxiv.org/abs/2006.04558	3	открытый	MOS около 3.8 на LJ Speech	https://arxiv.org/abs/2006.04558	\N	\N	\N	\N
20	VITS	19	2021	Сквозной синтез из текста в волновую форму: VAE, потоки и GAN	https://arxiv.org/abs/2106.06103	6	открытый	MOS около 4.4 на LJ Speech	https://arxiv.org/abs/2106.06103	https://github.com/jaywalnut310/vits	https://huggingface.co/kakao-enterprise/vits-ljs	36311472	677
21	Whisper	13	2022	Многоязычный Transformer, обученный на 680 тыс. часов слабо размеченного звука	https://github.com/openai/whisper	6	открытый	WER 2.5 % на LibriSpeech test-clean (large-v2)	https://arxiv.org/abs/2212.04356	https://github.com/openai/whisper	https://huggingface.co/openai/whisper-large-v2	1543304960	78480
22	Parakeet TDT 0.6B v2	15	2025	Быстрая англоязычная модель FastConformer с декодером TDT	https://huggingface.co/nvidia/parakeet-tdt-0.6b-v2	10	открытый	WER около 1.7 % на LibriSpeech test-clean	\N	https://github.com/NVIDIA/NeMo	https://huggingface.co/nvidia/parakeet-tdt-0.6b-v2	600000000	119861
\.


--
-- Data for Name: tasks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tasks (task_id, name, direction, description) FROM stdin;
1	Распознавание цифр и команд	ASR	Изолированные слова из малого набора
2	Транскрибация слитной речи	ASR	Преобразование произвольной речи в текст
3	Диктовка	ASR	Ввод текста голосом на персональном компьютере
4	Голосовой ассистент	ASR	Диалоговое управление сервисами голосом
5	Перевод речи	ASR	Перевод речи на другой язык в текстовом виде
6	Синтез речи с ручным управлением	TTS	Звуками управляет оператор, текста на входе нет
7	Синтез речи по тексту	TTS	Преобразование текста в звучащую речь
8	Верификация диктора	Audio	Проверка личности по голосу
9	Генерация волновой формы	TTS	Вокодер: восстановление сигнала по признакам
\.


--
-- Data for Name: vocabulary_types; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.vocabulary_types (vocabulary_type_id, name, min_words, max_words) FROM stdin;
1	малый	1	99
2	средний	100	999
3	большой	1000	99999
4	сверхбольшой	100000	\N
5	неограниченный	\N	\N
\.


--
-- Name: benchmark_results_result_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.benchmark_results_result_id_seq', 20, true);


--
-- Name: benchmarks_benchmark_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.benchmarks_benchmark_id_seq', 7, true);


--
-- Name: classical_algorithms_algorithm_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.classical_algorithms_algorithm_id_seq', 9, true);


--
-- Name: datasets_dataset_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.datasets_dataset_id_seq', 13, true);


--
-- Name: feature_extraction_methods_method_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.feature_extraction_methods_method_id_seq', 9, true);


--
-- Name: historical_events_event_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.historical_events_event_id_seq', 19, true);


--
-- Name: languages_language_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.languages_language_id_seq', 4, true);


--
-- Name: licenses_license_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.licenses_license_id_seq', 15, true);


--
-- Name: metrics_metric_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.metrics_metric_id_seq', 7, true);


--
-- Name: modern_algorithms_algorithm_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.modern_algorithms_algorithm_id_seq', 10, true);


--
-- Name: organizations_organization_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.organizations_organization_id_seq', 19, true);


--
-- Name: researchers_researcher_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.researchers_researcher_id_seq', 33, true);


--
-- Name: speaker_dependency_types_dependency_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.speaker_dependency_types_dependency_id_seq', 3, true);


--
-- Name: speech_types_speech_type_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.speech_types_speech_type_id_seq', 3, true);


--
-- Name: structural_units_unit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.structural_units_unit_id_seq', 8, true);


--
-- Name: systems_system_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.systems_system_id_seq', 22, true);


--
-- Name: tasks_task_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tasks_task_id_seq', 9, true);


--
-- Name: vocabulary_types_vocabulary_type_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.vocabulary_types_vocabulary_type_id_seq', 5, true);


--
-- Name: algorithm_structural_units algorithm_structural_units_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.algorithm_structural_units
    ADD CONSTRAINT algorithm_structural_units_pkey PRIMARY KEY (algorithm_id, unit_id);


--
-- Name: benchmark_results benchmark_results_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmark_results
    ADD CONSTRAINT benchmark_results_pkey PRIMARY KEY (result_id);


--
-- Name: benchmark_results benchmark_results_system_id_benchmark_id_metric_id_model_va_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmark_results
    ADD CONSTRAINT benchmark_results_system_id_benchmark_id_metric_id_model_va_key UNIQUE (system_id, benchmark_id, metric_id, model_variant, conditions);


--
-- Name: benchmarks benchmarks_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmarks
    ADD CONSTRAINT benchmarks_name_key UNIQUE (name);


--
-- Name: benchmarks benchmarks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmarks
    ADD CONSTRAINT benchmarks_pkey PRIMARY KEY (benchmark_id);


--
-- Name: classical_algorithms classical_algorithms_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.classical_algorithms
    ADD CONSTRAINT classical_algorithms_name_key UNIQUE (name);


--
-- Name: classical_algorithms classical_algorithms_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.classical_algorithms
    ADD CONSTRAINT classical_algorithms_pkey PRIMARY KEY (algorithm_id);


--
-- Name: datasets datasets_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.datasets
    ADD CONSTRAINT datasets_name_key UNIQUE (name);


--
-- Name: datasets datasets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.datasets
    ADD CONSTRAINT datasets_pkey PRIMARY KEY (dataset_id);


--
-- Name: event_researchers event_researchers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_researchers
    ADD CONSTRAINT event_researchers_pkey PRIMARY KEY (event_id, researcher_id);


--
-- Name: feature_extraction_methods feature_extraction_methods_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feature_extraction_methods
    ADD CONSTRAINT feature_extraction_methods_name_key UNIQUE (name);


--
-- Name: feature_extraction_methods feature_extraction_methods_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feature_extraction_methods
    ADD CONSTRAINT feature_extraction_methods_pkey PRIMARY KEY (method_id);


--
-- Name: historical_events historical_events_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historical_events
    ADD CONSTRAINT historical_events_name_key UNIQUE (name);


--
-- Name: historical_events historical_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historical_events
    ADD CONSTRAINT historical_events_pkey PRIMARY KEY (event_id);


--
-- Name: languages languages_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.languages
    ADD CONSTRAINT languages_code_key UNIQUE (code);


--
-- Name: languages languages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.languages
    ADD CONSTRAINT languages_pkey PRIMARY KEY (language_id);


--
-- Name: licenses licenses_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.licenses
    ADD CONSTRAINT licenses_name_key UNIQUE (name);


--
-- Name: licenses licenses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.licenses
    ADD CONSTRAINT licenses_pkey PRIMARY KEY (license_id);


--
-- Name: metrics metrics_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.metrics
    ADD CONSTRAINT metrics_name_key UNIQUE (name);


--
-- Name: metrics metrics_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.metrics
    ADD CONSTRAINT metrics_pkey PRIMARY KEY (metric_id);


--
-- Name: modern_algorithm_structural_units modern_algorithm_structural_units_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.modern_algorithm_structural_units
    ADD CONSTRAINT modern_algorithm_structural_units_pkey PRIMARY KEY (algorithm_id, unit_id);


--
-- Name: modern_algorithms modern_algorithms_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.modern_algorithms
    ADD CONSTRAINT modern_algorithms_name_key UNIQUE (name);


--
-- Name: modern_algorithms modern_algorithms_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.modern_algorithms
    ADD CONSTRAINT modern_algorithms_pkey PRIMARY KEY (algorithm_id);


--
-- Name: organizations organizations_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.organizations
    ADD CONSTRAINT organizations_name_key UNIQUE (name);


--
-- Name: organizations organizations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.organizations
    ADD CONSTRAINT organizations_pkey PRIMARY KEY (organization_id);


--
-- Name: researchers researchers_first_name_last_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.researchers
    ADD CONSTRAINT researchers_first_name_last_name_key UNIQUE (first_name, last_name);


--
-- Name: researchers researchers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.researchers
    ADD CONSTRAINT researchers_pkey PRIMARY KEY (researcher_id);


--
-- Name: speaker_dependency_types speaker_dependency_types_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.speaker_dependency_types
    ADD CONSTRAINT speaker_dependency_types_name_key UNIQUE (name);


--
-- Name: speaker_dependency_types speaker_dependency_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.speaker_dependency_types
    ADD CONSTRAINT speaker_dependency_types_pkey PRIMARY KEY (dependency_id);


--
-- Name: speech_types speech_types_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.speech_types
    ADD CONSTRAINT speech_types_name_key UNIQUE (name);


--
-- Name: speech_types speech_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.speech_types
    ADD CONSTRAINT speech_types_pkey PRIMARY KEY (speech_type_id);


--
-- Name: structural_units structural_units_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.structural_units
    ADD CONSTRAINT structural_units_name_key UNIQUE (name);


--
-- Name: structural_units structural_units_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.structural_units
    ADD CONSTRAINT structural_units_pkey PRIMARY KEY (unit_id);


--
-- Name: system_classical_algorithms system_classical_algorithms_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_classical_algorithms
    ADD CONSTRAINT system_classical_algorithms_pkey PRIMARY KEY (system_id, algorithm_id);


--
-- Name: system_events system_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_events
    ADD CONSTRAINT system_events_pkey PRIMARY KEY (system_id, event_id);


--
-- Name: system_feature_extraction system_feature_extraction_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_feature_extraction
    ADD CONSTRAINT system_feature_extraction_pkey PRIMARY KEY (system_id, method_id);


--
-- Name: system_languages system_languages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_languages
    ADD CONSTRAINT system_languages_pkey PRIMARY KEY (system_id, language_id);


--
-- Name: system_modern_algorithms system_modern_algorithms_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_modern_algorithms
    ADD CONSTRAINT system_modern_algorithms_pkey PRIMARY KEY (system_id, algorithm_id);


--
-- Name: system_researchers system_researchers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_researchers
    ADD CONSTRAINT system_researchers_pkey PRIMARY KEY (system_id, researcher_id);


--
-- Name: system_speaker_dependency system_speaker_dependency_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_speaker_dependency
    ADD CONSTRAINT system_speaker_dependency_pkey PRIMARY KEY (system_id, dependency_id);


--
-- Name: system_speech_types system_speech_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_speech_types
    ADD CONSTRAINT system_speech_types_pkey PRIMARY KEY (system_id, speech_type_id);


--
-- Name: system_tasks system_tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_tasks
    ADD CONSTRAINT system_tasks_pkey PRIMARY KEY (system_id, task_id);


--
-- Name: system_training_datasets system_training_datasets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_training_datasets
    ADD CONSTRAINT system_training_datasets_pkey PRIMARY KEY (system_id, dataset_id);


--
-- Name: system_vocabulary_types system_vocabulary_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_vocabulary_types
    ADD CONSTRAINT system_vocabulary_types_pkey PRIMARY KEY (system_id, vocabulary_type_id);


--
-- Name: systems systems_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.systems
    ADD CONSTRAINT systems_name_key UNIQUE (name);


--
-- Name: systems systems_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.systems
    ADD CONSTRAINT systems_pkey PRIMARY KEY (system_id);


--
-- Name: tasks tasks_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT tasks_name_key UNIQUE (name);


--
-- Name: tasks tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT tasks_pkey PRIMARY KEY (task_id);


--
-- Name: vocabulary_types vocabulary_types_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vocabulary_types
    ADD CONSTRAINT vocabulary_types_name_key UNIQUE (name);


--
-- Name: vocabulary_types vocabulary_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vocabulary_types
    ADD CONSTRAINT vocabulary_types_pkey PRIMARY KEY (vocabulary_type_id);


--
-- Name: benchmark_results_benchmark_id_metric_id_value_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX benchmark_results_benchmark_id_metric_id_value_idx ON public.benchmark_results USING btree (benchmark_id, metric_id, value);


--
-- Name: system_feature_extraction_system_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX system_feature_extraction_system_id_idx ON public.system_feature_extraction USING btree (system_id) WHERE is_primary;


--
-- Name: system_tasks_system_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX system_tasks_system_id_idx ON public.system_tasks USING btree (system_id) WHERE is_primary;


--
-- Name: systems_first_release_year_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX systems_first_release_year_idx ON public.systems USING btree (first_release_year);


--
-- Name: algorithm_structural_units algorithm_structural_units_algorithm_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.algorithm_structural_units
    ADD CONSTRAINT algorithm_structural_units_algorithm_id_fkey FOREIGN KEY (algorithm_id) REFERENCES public.classical_algorithms(algorithm_id) ON DELETE CASCADE;


--
-- Name: algorithm_structural_units algorithm_structural_units_unit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.algorithm_structural_units
    ADD CONSTRAINT algorithm_structural_units_unit_id_fkey FOREIGN KEY (unit_id) REFERENCES public.structural_units(unit_id);


--
-- Name: benchmark_results benchmark_results_benchmark_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmark_results
    ADD CONSTRAINT benchmark_results_benchmark_id_fkey FOREIGN KEY (benchmark_id) REFERENCES public.benchmarks(benchmark_id);


--
-- Name: benchmark_results benchmark_results_metric_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmark_results
    ADD CONSTRAINT benchmark_results_metric_id_fkey FOREIGN KEY (metric_id) REFERENCES public.metrics(metric_id);


--
-- Name: benchmark_results benchmark_results_system_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmark_results
    ADD CONSTRAINT benchmark_results_system_id_fkey FOREIGN KEY (system_id) REFERENCES public.systems(system_id) ON DELETE CASCADE;


--
-- Name: benchmarks benchmarks_dataset_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmarks
    ADD CONSTRAINT benchmarks_dataset_id_fkey FOREIGN KEY (dataset_id) REFERENCES public.datasets(dataset_id);


--
-- Name: benchmarks benchmarks_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmarks
    ADD CONSTRAINT benchmarks_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(language_id);


--
-- Name: benchmarks benchmarks_task_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.benchmarks
    ADD CONSTRAINT benchmarks_task_id_fkey FOREIGN KEY (task_id) REFERENCES public.tasks(task_id);


--
-- Name: datasets datasets_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.datasets
    ADD CONSTRAINT datasets_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(language_id);


--
-- Name: datasets datasets_license_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.datasets
    ADD CONSTRAINT datasets_license_id_fkey FOREIGN KEY (license_id) REFERENCES public.licenses(license_id);


--
-- Name: event_researchers event_researchers_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_researchers
    ADD CONSTRAINT event_researchers_event_id_fkey FOREIGN KEY (event_id) REFERENCES public.historical_events(event_id) ON DELETE CASCADE;


--
-- Name: event_researchers event_researchers_researcher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_researchers
    ADD CONSTRAINT event_researchers_researcher_id_fkey FOREIGN KEY (researcher_id) REFERENCES public.researchers(researcher_id);


--
-- Name: modern_algorithm_structural_units modern_algorithm_structural_units_algorithm_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.modern_algorithm_structural_units
    ADD CONSTRAINT modern_algorithm_structural_units_algorithm_id_fkey FOREIGN KEY (algorithm_id) REFERENCES public.modern_algorithms(algorithm_id) ON DELETE CASCADE;


--
-- Name: modern_algorithm_structural_units modern_algorithm_structural_units_unit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.modern_algorithm_structural_units
    ADD CONSTRAINT modern_algorithm_structural_units_unit_id_fkey FOREIGN KEY (unit_id) REFERENCES public.structural_units(unit_id);


--
-- Name: system_classical_algorithms system_classical_algorithms_algorithm_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_classical_algorithms
    ADD CONSTRAINT system_classical_algorithms_algorithm_id_fkey FOREIGN KEY (algorithm_id) REFERENCES public.classical_algorithms(algorithm_id);


--
-- Name: system_classical_algorithms system_classical_algorithms_system_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_classical_algorithms
    ADD CONSTRAINT system_classical_algorithms_system_id_fkey FOREIGN KEY (system_id) REFERENCES public.systems(system_id) ON DELETE CASCADE;


--
-- Name: system_events system_events_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_events
    ADD CONSTRAINT system_events_event_id_fkey FOREIGN KEY (event_id) REFERENCES public.historical_events(event_id) ON DELETE CASCADE;


--
-- Name: system_events system_events_system_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_events
    ADD CONSTRAINT system_events_system_id_fkey FOREIGN KEY (system_id) REFERENCES public.systems(system_id) ON DELETE CASCADE;


--
-- Name: system_feature_extraction system_feature_extraction_method_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_feature_extraction
    ADD CONSTRAINT system_feature_extraction_method_id_fkey FOREIGN KEY (method_id) REFERENCES public.feature_extraction_methods(method_id);


--
-- Name: system_feature_extraction system_feature_extraction_system_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_feature_extraction
    ADD CONSTRAINT system_feature_extraction_system_id_fkey FOREIGN KEY (system_id) REFERENCES public.systems(system_id) ON DELETE CASCADE;


--
-- Name: system_languages system_languages_language_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_languages
    ADD CONSTRAINT system_languages_language_id_fkey FOREIGN KEY (language_id) REFERENCES public.languages(language_id);


--
-- Name: system_languages system_languages_system_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_languages
    ADD CONSTRAINT system_languages_system_id_fkey FOREIGN KEY (system_id) REFERENCES public.systems(system_id) ON DELETE CASCADE;


--
-- Name: system_modern_algorithms system_modern_algorithms_algorithm_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_modern_algorithms
    ADD CONSTRAINT system_modern_algorithms_algorithm_id_fkey FOREIGN KEY (algorithm_id) REFERENCES public.modern_algorithms(algorithm_id);


--
-- Name: system_modern_algorithms system_modern_algorithms_system_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_modern_algorithms
    ADD CONSTRAINT system_modern_algorithms_system_id_fkey FOREIGN KEY (system_id) REFERENCES public.systems(system_id) ON DELETE CASCADE;


--
-- Name: system_researchers system_researchers_researcher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_researchers
    ADD CONSTRAINT system_researchers_researcher_id_fkey FOREIGN KEY (researcher_id) REFERENCES public.researchers(researcher_id);


--
-- Name: system_researchers system_researchers_system_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_researchers
    ADD CONSTRAINT system_researchers_system_id_fkey FOREIGN KEY (system_id) REFERENCES public.systems(system_id) ON DELETE CASCADE;


--
-- Name: system_speaker_dependency system_speaker_dependency_dependency_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_speaker_dependency
    ADD CONSTRAINT system_speaker_dependency_dependency_id_fkey FOREIGN KEY (dependency_id) REFERENCES public.speaker_dependency_types(dependency_id);


--
-- Name: system_speaker_dependency system_speaker_dependency_system_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_speaker_dependency
    ADD CONSTRAINT system_speaker_dependency_system_id_fkey FOREIGN KEY (system_id) REFERENCES public.systems(system_id) ON DELETE CASCADE;


--
-- Name: system_speech_types system_speech_types_speech_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_speech_types
    ADD CONSTRAINT system_speech_types_speech_type_id_fkey FOREIGN KEY (speech_type_id) REFERENCES public.speech_types(speech_type_id);


--
-- Name: system_speech_types system_speech_types_system_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_speech_types
    ADD CONSTRAINT system_speech_types_system_id_fkey FOREIGN KEY (system_id) REFERENCES public.systems(system_id) ON DELETE CASCADE;


--
-- Name: system_tasks system_tasks_system_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_tasks
    ADD CONSTRAINT system_tasks_system_id_fkey FOREIGN KEY (system_id) REFERENCES public.systems(system_id) ON DELETE CASCADE;


--
-- Name: system_tasks system_tasks_task_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_tasks
    ADD CONSTRAINT system_tasks_task_id_fkey FOREIGN KEY (task_id) REFERENCES public.tasks(task_id);


--
-- Name: system_training_datasets system_training_datasets_dataset_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_training_datasets
    ADD CONSTRAINT system_training_datasets_dataset_id_fkey FOREIGN KEY (dataset_id) REFERENCES public.datasets(dataset_id);


--
-- Name: system_training_datasets system_training_datasets_system_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_training_datasets
    ADD CONSTRAINT system_training_datasets_system_id_fkey FOREIGN KEY (system_id) REFERENCES public.systems(system_id) ON DELETE CASCADE;


--
-- Name: system_vocabulary_types system_vocabulary_types_system_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_vocabulary_types
    ADD CONSTRAINT system_vocabulary_types_system_id_fkey FOREIGN KEY (system_id) REFERENCES public.systems(system_id) ON DELETE CASCADE;


--
-- Name: system_vocabulary_types system_vocabulary_types_vocabulary_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_vocabulary_types
    ADD CONSTRAINT system_vocabulary_types_vocabulary_type_id_fkey FOREIGN KEY (vocabulary_type_id) REFERENCES public.vocabulary_types(vocabulary_type_id);


--
-- Name: systems systems_license_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.systems
    ADD CONSTRAINT systems_license_id_fkey FOREIGN KEY (license_id) REFERENCES public.licenses(license_id);


--
-- Name: systems systems_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.systems
    ADD CONSTRAINT systems_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(organization_id);


--
-- PostgreSQL database dump complete
--

\unrestrict 4agHSMZwub7ODa4jzUT7ZRIbvJjHDleZ0gVVv7Hau4eAn1cdMP7EAnRnkc30Zj0

