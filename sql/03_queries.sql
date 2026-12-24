-- 1. Системы на Transformer (или Conformer) с WER < 5 % на LibriSpeech test-clean
SELECT s.name AS system, o.name AS organization, s.first_release_year AS year,
       MIN(r.value) AS best_wer, string_agg(DISTINCT a.name, ', ') AS architecture
FROM systems s
JOIN organizations o USING (organization_id)
JOIN system_modern_algorithms sa USING (system_id)
JOIN modern_algorithms a USING (algorithm_id)
JOIN benchmark_results r USING (system_id)
JOIN benchmarks b USING (benchmark_id)
JOIN metrics m USING (metric_id)
WHERE a.name IN ('Transformer', 'Conformer') AND b.name = 'LibriSpeech test-clean' AND m.name = 'WER'
GROUP BY s.system_id, s.name, o.name, s.first_release_year
HAVING MIN(r.value) < 5
ORDER BY best_wer;

-- 2. LibriSpeech: лучший WER системы и лучший среди систем, выпущенных не позже неё.
--    year — год релиза системы, сам замер мог быть позже (например, Kaldi 2011 на корпусе 2015 года)
WITH best AS (
    SELECT s.system_id, s.name, s.first_release_year AS year, MIN(r.value) AS wer
    FROM systems s
    JOIN benchmark_results r USING (system_id)
    JOIN benchmarks b USING (benchmark_id)
    JOIN metrics m USING (metric_id)
    WHERE b.name = 'LibriSpeech test-clean' AND m.name = 'WER'
    GROUP BY s.system_id
)
SELECT year, name AS system, wer, MIN(wer) OVER (ORDER BY year) AS best_so_far
FROM best ORDER BY year, wer;

-- 3. Люди и технологии: кто к каким системам, признакам и алгоритмам причастен
WITH alg AS (
    SELECT system_id, a.name FROM system_classical_algorithms JOIN classical_algorithms a USING (algorithm_id)
    UNION
    SELECT system_id, a.name FROM system_modern_algorithms JOIN modern_algorithms a USING (algorithm_id)
)
SELECT concat_ws(' ', p.first_name, p.last_name) AS researcher,
       string_agg(DISTINCT s.name, ', ') AS systems,
       string_agg(DISTINCT f.name, ', ') AS features,
       string_agg(DISTINCT alg.name, ', ') AS algorithms
FROM researchers p
JOIN system_researchers sr USING (researcher_id)
JOIN systems s USING (system_id)
JOIN system_feature_extraction sf USING (system_id)
JOIN feature_extraction_methods f USING (method_id)
JOIN alg USING (system_id)
GROUP BY p.researcher_id
ORDER BY MIN(s.first_release_year), researcher;

-- 4. Смена парадигм: системы по эпохам, признакам и дикторозависимости
--    (без Voder, DECtalk и Алисы: признаки не применяются или не опубликованы)
SELECT CASE WHEN s.first_release_year < 1990 THEN '1. до 1990'
            WHEN s.first_release_year < 2012 THEN '2. 1990–2011 (статистическая)'
            ELSE '3. с 2012 (нейросетевая)' END AS era,
       f.name AS primary_feature,
       COUNT(DISTINCT s.system_id) AS systems,
       COUNT(DISTINCT s.system_id) FILTER (WHERE d.name = 'независимая') AS speaker_independent,
       COUNT(DISTINCT s.system_id) FILTER (WHERE l.is_open_source) AS open_source
FROM systems s
JOIN licenses l USING (license_id)
JOIN system_feature_extraction sf ON sf.system_id = s.system_id AND sf.is_primary
JOIN feature_extraction_methods f USING (method_id)
LEFT JOIN system_speaker_dependency sd ON sd.system_id = s.system_id
LEFT JOIN speaker_dependency_types d USING (dependency_id)
GROUP BY era, f.name
ORDER BY era, systems DESC, f.name;

-- 5. Победитель каждого бенчмарка с учётом направления метрики, числа участников и обучающих данных
WITH ranked AS (
    SELECT b.name AS benchmark, m.name AS metric, s.system_id, s.name AS system, r.value, r.model_variant,
           RANK() OVER (PARTITION BY b.benchmark_id, m.metric_id
                        ORDER BY CASE WHEN m.lower_is_better THEN r.value ELSE -r.value END) AS place,
           COUNT(*) OVER (PARTITION BY b.benchmark_id, m.metric_id) AS results_compared
    FROM benchmark_results r
    JOIN systems s USING (system_id)
    JOIN benchmarks b USING (benchmark_id)
    JOIN metrics m USING (metric_id)
)
SELECT k.benchmark, k.metric, k.system, k.value, k.results_compared,
       string_agg(d.name, ', ' ORDER BY d.name) AS training_data
FROM ranked k
LEFT JOIN system_training_datasets t USING (system_id)
LEFT JOIN datasets d USING (dataset_id)
WHERE k.place = 1
GROUP BY k.benchmark, k.metric, k.system, k.value, k.results_compared
ORDER BY k.benchmark, k.metric, k.system;
