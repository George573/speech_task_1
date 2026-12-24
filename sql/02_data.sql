-- Наполнение. Связи задаются по именам: ref() падает с ошибкой, если имя не найдено.
BEGIN;
CREATE FUNCTION pg_temp.ref(tbl text, key text, val text) RETURNS int LANGUAGE plpgsql AS $$
DECLARE r int;
BEGIN
  EXECUTE format('SELECT %I FROM %I WHERE %s = $1', key, tbl,
    CASE tbl WHEN 'researchers' THEN 'last_name' WHEN 'languages' THEN 'code' ELSE 'name' END)
    INTO STRICT r USING val;
  RETURN r;
END $$;
CREATE FUNCTION pg_temp.sys(v text) RETURNS int LANGUAGE sql AS $$ SELECT pg_temp.ref('systems','system_id',v) $$;

INSERT INTO organizations (name, country) VALUES
('Bell Labs','США'),('IBM','США'),('Carnegie Mellon University','США'),('Dragon Systems','США'),
('Digital Equipment Corporation','США'),('University of Edinburgh','Великобритания'),
('Kaldi Project (Povey et al.)',NULL),('Baidu Research','США'),('Mozilla','США'),('Google','США'),
('Google DeepMind','Великобритания'),('Meta AI','США'),('OpenAI','США'),('ESPnet Project',NULL),
('NVIDIA','США'),('Alpha Cephei',NULL),('Яндекс','Россия'),('Microsoft Research Asia и Zhejiang University','Китай'),
('Kakao Enterprise и KAIST','Южная Корея');

INSERT INTO licenses (name, is_open_source) VALUES
('Proprietary',FALSE),('Research prototype',FALSE),('Code not released',FALSE),('LDC License',FALSE),
('Apache-2.0',TRUE),('MIT',TRUE),('MPL-2.0',TRUE),('BSD-style',TRUE),('MIT-style (Festival)',TRUE),('CC-BY-4.0',TRUE),('CC0-1.0',TRUE),
('Public Domain',TRUE),('Mixed (multiple sources)',FALSE),('Custom (Golos)',FALSE),('Custom (Libri-Light)',FALSE);

INSERT INTO languages (code, name) VALUES
('en','Английский'),('ru','Русский'),('zh','Китайский'),('multi','Многоязычный');

INSERT INTO tasks (name, direction, description) VALUES
('Распознавание цифр и команд','ASR','Изолированные слова из малого набора'),
('Транскрибация слитной речи','ASR','Преобразование произвольной речи в текст'),
('Диктовка','ASR','Ввод текста голосом на персональном компьютере'),
('Голосовой ассистент','ASR','Диалоговое управление сервисами голосом'),
('Перевод речи','ASR','Перевод речи на другой язык в текстовом виде'),
('Синтез речи с ручным управлением','TTS','Звуками управляет оператор, текста на входе нет'),
('Синтез речи по тексту','TTS','Преобразование текста в звучащую речь'),
('Верификация диктора','Audio','Проверка личности по голосу'),
('Генерация волновой формы','TTS','Вокодер: восстановление сигнала по признакам');

INSERT INTO vocabulary_types (name, min_words, max_words) VALUES
('малый',1,99),('средний',100,999),('большой',1000,99999),('сверхбольшой',100000,NULL),('неограниченный',NULL,NULL);

INSERT INTO systems (name, organization_id, first_release_year, description, source_url, license_id,
    vocabulary_openness, typical_accuracy, paper_url, github_url, huggingface_url, parameters_count, hf_downloads)
SELECT v.name, pg_temp.ref('organizations','organization_id',v.org), v.yr, v.descr, v.src,
    pg_temp.ref('licenses','license_id',v.lic), v.open, v.acc, v.paper, v.gh, v.hf, v.params::bigint, v.dl::bigint
FROM (VALUES
('Voder','Bell Labs',1939,'Первый электронный синтезатор речи; звуками управлял оператор с клавиатуры и педалей','https://en.wikipedia.org/wiki/Voder','Research prototype','открытый',NULL,NULL,NULL,NULL,NULL,NULL),
('Audrey','Bell Labs',1952,'Аналоговый распознаватель цифр от 0 до 9, настраиваемый на конкретного диктора','https://web.ece.ucsb.edu/Faculty/Rabiner/ece259/Reprints/354_LALI-ASRHistory-final-10-8.pdf','Research prototype','закрытый','высокая на цифрах своего диктора',NULL,NULL,NULL,NULL,NULL),
('IBM Shoebox','IBM',1961,'Распознавал 16 слов: цифры и арифметические команды','https://en.wikipedia.org/wiki/IBM_Shoebox','Research prototype','закрытый',NULL,NULL,NULL,NULL,NULL,NULL),
('Harpy','Carnegie Mellon University',1976,'Система программы DARPA SUR: слитная речь, словарь 1011 слов, поиск по графу','https://en.wikipedia.org/wiki/Speech_recognition#History','Research prototype','закрытый',NULL,NULL,NULL,NULL,NULL,NULL),
('DECtalk','Digital Equipment Corporation',1984,'Коммерческий формантный синтезатор на основе работ Д. Клатта','https://en.wikipedia.org/wiki/DECtalk','Proprietary','открытый','разборчивая, но роботизированная речь',NULL,NULL,NULL,NULL,NULL),
('CMU Sphinx','Carnegie Mellon University',1988,'Дикторонезависимое распознавание слитной речи на HMM','https://en.wikipedia.org/wiki/CMU_Sphinx','BSD-style','открытый',NULL,NULL,'https://github.com/cmusphinx',NULL,NULL,NULL),
('Festival','University of Edinburgh',1996,'Открытый фреймворк синтеза речи, конкатенативный подход','https://en.wikipedia.org/wiki/Festival_Speech_Synthesis_System','MIT-style (Festival)','открытый',NULL,NULL,'https://github.com/festvox/festival',NULL,NULL,NULL),
('Dragon NaturallySpeaking','Dragon Systems',1997,'Первый массовый продукт слитной диктовки для ПК','https://en.wikipedia.org/wiki/Dragon_NaturallySpeaking','Proprietary','открытый','растёт после адаптации к диктору',NULL,NULL,NULL,NULL,NULL),
('Kaldi','Kaldi Project (Povey et al.)',2011,'Инструментарий ASR: GMM-HMM и DNN-HMM, декодирование на WFST','https://kaldi-asr.org/doc/about.html','Apache-2.0','открытый','WER около 4 % на чистой читаемой речи',NULL,'https://github.com/kaldi-asr/kaldi',NULL,NULL,NULL),
('Deep Speech (Baidu)','Baidu Research',2014,'End-to-end ASR: рекуррентная сеть с CTC поверх спектрограмм','https://arxiv.org/abs/1412.5567','Code not released','открытый','WER 16 % на телефонных разговорах','https://arxiv.org/abs/1412.5567',NULL,NULL,NULL,NULL),
('WaveNet','Google DeepMind',2016,'Авторегрессионная генерация сигнала отсчёт за отсчётом','https://deepmind.google/discover/blog/wavenet-a-generative-model-for-raw-audio/','Code not released','открытый','MOS выше 4','https://arxiv.org/abs/1609.03499',NULL,NULL,NULL,NULL),
('DeepSpeech (Mozilla)','Mozilla',2017,'Открытая реализация идей Deep Speech на TensorFlow; развитие прекращено','https://github.com/mozilla/DeepSpeech','MPL-2.0','открытый','WER около 7 % на чистой речи','https://arxiv.org/abs/1412.5567','https://github.com/mozilla/DeepSpeech',NULL,NULL,NULL),
('Алиса','Яндекс',2017,'Голосовой ассистент с собственными распознаванием и синтезом речи','https://ru.wikipedia.org/wiki/Алиса_(голосовой_помощник)','Proprietary','открытый',NULL,NULL,NULL,NULL,NULL,NULL),
('Tacotron 2','Google',2017,'Seq2seq с вниманием: текст в мел-спектрограмму, затем вокодер WaveNet','https://arxiv.org/abs/1712.05884','Code not released','открытый','MOS около 4.5','https://arxiv.org/abs/1712.05884',NULL,NULL,NULL,NULL),
('ESPnet','ESPnet Project',2018,'Открытый end-to-end инструментарий ASR и TTS','https://arxiv.org/abs/1804.00015','Apache-2.0','открытый','WER около 2 % на чистой читаемой речи','https://arxiv.org/abs/1804.00015','https://github.com/espnet/espnet',NULL,NULL,NULL),
('Vosk','Alpha Cephei',2019,'Офлайн-распознавание на базе Kaldi, в том числе для русского языка','https://alphacephei.com/vosk/models','Apache-2.0','открытый','WER от 4 до 36 % в зависимости от условий (русская модель)',NULL,'https://github.com/alphacep/vosk-api',NULL,NULL,NULL),
('wav2vec 2.0','Meta AI',2020,'Самообучение на неразмеченном звуке с последующим дообучением на CTC','https://arxiv.org/abs/2006.11477','Apache-2.0','открытый','WER около 2 % на чистой читаемой речи','https://arxiv.org/abs/2006.11477','https://github.com/facebookresearch/fairseq','https://huggingface.co/facebook/wav2vec2-large-960h-lv60-self',317380000,244504),
('Conformer','Google',2020,'Энкодер, объединяющий свёртки и самовнимание','https://arxiv.org/abs/2005.08100','Code not released','открытый','WER около 2 % на чистой читаемой речи','https://arxiv.org/abs/2005.08100',NULL,NULL,NULL,NULL),
('FastSpeech 2','Microsoft Research Asia и Zhejiang University',2020,'Неавторегрессионный параллельный синтез мел-спектрограмм','https://arxiv.org/abs/2006.04558','Code not released','открытый','MOS около 3.8 на LJ Speech','https://arxiv.org/abs/2006.04558',NULL,NULL,NULL,NULL),
('VITS','Kakao Enterprise и KAIST',2021,'Сквозной синтез из текста в волновую форму: VAE, потоки и GAN','https://arxiv.org/abs/2106.06103','MIT','открытый','MOS около 4.4 на LJ Speech','https://arxiv.org/abs/2106.06103','https://github.com/jaywalnut310/vits','https://huggingface.co/kakao-enterprise/vits-ljs',36311472,677),
('Whisper','OpenAI',2022,'Многоязычный Transformer, обученный на 680 тыс. часов слабо размеченного звука','https://github.com/openai/whisper','MIT','открытый','WER 2.5 % на LibriSpeech test-clean (large-v2)','https://arxiv.org/abs/2212.04356','https://github.com/openai/whisper','https://huggingface.co/openai/whisper-large-v2',1543304960,78480),
('Parakeet TDT 0.6B v2','NVIDIA',2025,'Быстрая англоязычная модель FastConformer с декодером TDT','https://huggingface.co/nvidia/parakeet-tdt-0.6b-v2','CC-BY-4.0','открытый','WER около 1.7 % на LibriSpeech test-clean',NULL,'https://github.com/NVIDIA/NeMo','https://huggingface.co/nvidia/parakeet-tdt-0.6b-v2',600000000,119861)
) AS v(name,org,yr,descr,src,lic,open,acc,paper,gh,hf,params,dl);

-- Свойства систем: по строке на систему, значения через запятую.
CREATE TEMP TABLE p(sys text, langs text, tasks text, vocab text, dep text, speech text, feats text, classic text, modern text) ON COMMIT DROP;
INSERT INTO p VALUES
-- первая задача и первый признак в списке считаются основными
('Voder','en','Синтез речи с ручным управлением','неограниченный',NULL,NULL,NULL,'Формантный синтез',NULL),
('Audrey','en','Распознавание цифр и команд','малый','зависимая','дискретная','Анализ формант',NULL,NULL),
('IBM Shoebox','en','Распознавание цифр и команд','малый',NULL,'дискретная','Полосовые фильтры',NULL,NULL),
('Harpy','en','Транскрибация слитной речи','большой','адаптивная','непрерывная','LPC','Лучевой поиск',NULL),
('DECtalk','en','Синтез речи по тексту','неограниченный',NULL,NULL,NULL,'Формантный синтез',NULL),
('CMU Sphinx','en','Транскрибация слитной речи','средний,большой','независимая','непрерывная','LPC,MFCC','HMM,Алгоритм Витерби,N-граммы',NULL),
('Festival','en','Синтез речи по тексту','неограниченный',NULL,NULL,'LPC','Конкатенативный синтез',NULL),
('Dragon NaturallySpeaking','en','Диктовка','большой,сверхбольшой','адаптивная','непрерывная','MFCC','HMM,GMM,N-граммы',NULL),
('Kaldi','multi','Транскрибация слитной речи,Распознавание цифр и команд','большой,сверхбольшой','независимая,адаптивная','непрерывная,спонтанная','MFCC,Лог-мел фильтробанк','HMM,GMM,WFST,N-граммы,Алгоритм Витерби','DNN-HMM (TDNN)'),
('Deep Speech (Baidu)','en','Транскрибация слитной речи','сверхбольшой','независимая','непрерывная,спонтанная','Спектрограмма,FFT','N-граммы','RNN,CTC'),
('WaveNet','en,zh','Генерация волновой формы,Синтез речи по тексту','неограниченный',NULL,NULL,'Сырой сигнал',NULL,'Причинные расширенные свёртки'),
('DeepSpeech (Mozilla)','en,zh','Транскрибация слитной речи','сверхбольшой','независимая','непрерывная','MFCC','N-граммы','RNN,CTC'),
('Алиса','ru','Голосовой ассистент,Синтез речи по тексту,Транскрибация слитной речи','сверхбольшой','независимая','непрерывная,спонтанная',NULL,NULL,NULL),
('Tacotron 2','en','Синтез речи по тексту','неограниченный',NULL,NULL,'Лог-мел фильтробанк',NULL,'RNN,Attention Encoder-Decoder,Причинные расширенные свёртки'),
('ESPnet','multi','Транскрибация слитной речи,Синтез речи по тексту','сверхбольшой','независимая','непрерывная,спонтанная','Лог-мел фильтробанк,Сырой сигнал',NULL,'Transformer,Conformer,CTC,Attention Encoder-Decoder,RNN-T'),
('Vosk','multi,ru,en','Транскрибация слитной речи,Распознавание цифр и команд','большой,сверхбольшой','независимая,адаптивная','непрерывная,спонтанная','MFCC','HMM,WFST,N-граммы,Алгоритм Витерби','DNN-HMM (TDNN)'),
('wav2vec 2.0','en','Транскрибация слитной речи','сверхбольшой','независимая','непрерывная','Сырой сигнал','N-граммы','Self-supervised pretraining,Transformer,CTC'),
('Conformer','en','Транскрибация слитной речи','сверхбольшой','независимая','непрерывная','Лог-мел фильтробанк',NULL,'Conformer,Transformer,RNN-T'),
('FastSpeech 2','en','Синтез речи по тексту','неограниченный',NULL,NULL,'Лог-мел фильтробанк',NULL,'Transformer'),
('VITS','en','Синтез речи по тексту','неограниченный',NULL,NULL,'Спектрограмма',NULL,'VAE + Flow + GAN,Transformer'),
('Whisper','multi,en,ru','Транскрибация слитной речи,Перевод речи','сверхбольшой','независимая','непрерывная,спонтанная','Лог-мел фильтробанк',NULL,'Transformer,Attention Encoder-Decoder'),
('Parakeet TDT 0.6B v2','en','Транскрибация слитной речи','сверхбольшой','независимая','непрерывная,спонтанная','Лог-мел фильтробанк',NULL,'Conformer,RNN-T');

INSERT INTO speaker_dependency_types (name, description, requires_training) VALUES
('зависимая','Настроена на голос конкретного диктора',TRUE),
('независимая','Работает с любым диктором без настройки',FALSE),
('адаптивная','Работает сразу и улучшается на образцах голоса диктора',TRUE);

INSERT INTO speech_types (name, description, key_problems) VALUES
('дискретная','Слова произносятся раздельно, с паузами','Определение границ слова; неестественный темп для пользователя'),
('непрерывная','Слитное произнесение фраз','Неизвестные границы слов, коартикуляция'),
('спонтанная','Неподготовленная разговорная речь','Оговорки, повторы, паузы-заполнители, перебивания, шум');

INSERT INTO feature_extraction_methods (name, principle, advantages, disadvantages, complexity) VALUES
('FFT','Быстрое преобразование Фурье кадра сигнала','Быстро, точное частотное представление','Предполагает стационарность внутри кадра','O(N log N) на кадр'),
('Спектрограмма','Последовательность спектров коротких оконных кадров','Сохраняет частотно-временную картину','Компромисс разрешения по времени и частоте; высокая размерность','O(T·N log N)'),
('Лог-мел фильтробанк','Энергии спектра в мел-полосах с логарифмированием','Учитывает особенности слуха; стандарт для нейросетей','Признаки коррелированы, фаза теряется','O(N log N + N·M) на кадр'),
('MFCC','Мел-фильтробанк, логарифм и дискретное косинусное преобразование','Компактны и слабо коррелированы, удобны для GMM','Чувствительны к шуму, теряют часть информации','O(N log N + M·K) на кадр'),
('LPC','Линейное предсказание: огибающая спектра как all-pole фильтр','Компактная модель речевого тракта','Плохо описывает носовые и шумные звуки','O(N·p + p²) на кадр'),
('Анализ формант','Отслеживание резонансных частот аналоговыми фильтрами','Физически интерпретируем','Ненадёжен для согласных и разных дикторов','O(N) на кадр'),
('Полосовые фильтры','Сравнение энергии сигнала в нескольких частотных полосах','Реализуется простой аналоговой схемой','Очень грубое описание спектра','O(N) на полосу'),
('Wavelet','Разложение по масштабируемым локализованным функциям','Разное разрешение на разных частотах; хорош для взрывных звуков','Выбор базиса; мало распространён в ASR','O(N) для дискретного преобразования'),
('Сырой сигнал','Свёрточные слои выучивают признаки прямо из отсчётов','Нет ручного конструирования признаков','Требует много данных и вычислений','Зависит от размера сети');

INSERT INTO classical_algorithms (name, problem_solved, era_from, era_to, advantages, disadvantages) VALUES
('Динамическое программирование (DTW)','Нелинейное выравнивание двух реализаций слова по времени',1968,NULL,'Прост, не требует большого обучения','Плохо масштабируется на большой словарь и много дикторов'),
('HMM','Моделирование последовательности скрытых состояний речи',1975,NULL,'Строгая вероятностная модель переменной длительности','Допущения о марковости и независимости наблюдений'),
('GMM','Вероятность акустического вектора в состоянии HMM',1980,2012,'Эффективное обучение алгоритмом EM','Уступает нейросетям на коррелированных признаках'),
('Алгоритм Витерби','Поиск наиболее вероятной последовательности состояний',1967,NULL,'Точный поиск за полиномиальное время','Нужны отсечения при большом графе'),
('N-граммы','Языковая модель: вероятность слова по предыдущим',1975,NULL,'Быстрые и простые','Короткий контекст, разреженность'),
('WFST','Объединение акустики, лексикона и языковой модели в один граф',2000,NULL,'Единый оптимизированный граф декодирования','Большой расход памяти на построение'),
('Лучевой поиск','Обход графа слов и произношений с отсечением слабых гипотез',1976,NULL,'Резко сокращает перебор','Может отбросить верную гипотезу'),
('Формантный синтез','Порождение речи по правилам из формант и шума',1939,NULL,'Компактен, управляем','Роботизированное звучание'),
('Конкатенативный синтез','Склейка записанных фрагментов речи',1990,NULL,'Естественно на похожих на запись фразах','Большая база, заметные стыки');

INSERT INTO structural_units (name, context_dependent, description) VALUES
('фонема',FALSE,'Минимальная смыслоразличительная единица звука'),
('трифон',TRUE,'Фонема с учётом левого и правого соседей'),
('дифон',TRUE,'Участок от середины одной фонемы до середины следующей'),
('слово',FALSE,'Целое слово как единица распознавания'),
('графема',FALSE,'Буква или знак письменности'),
('сенон',TRUE,'Связанное состояние контекстно-зависимой HMM'),
('подслово (BPE)',FALSE,'Часто встречающийся фрагмент слова из обученного словаря'),
('отсчёт сигнала',FALSE,'Отдельное значение звуковой волны');

INSERT INTO algorithm_structural_units
SELECT pg_temp.ref('classical_algorithms','algorithm_id',a), pg_temp.ref('structural_units','unit_id',u)
FROM (VALUES ('Динамическое программирование (DTW)','слово'),('HMM','фонема'),('HMM','трифон'),('HMM','слово'),
('GMM','трифон'),('GMM','сенон'),('Алгоритм Витерби','трифон'),('Алгоритм Витерби','сенон'),('N-граммы','слово'),
('WFST','фонема'),('WFST','трифон'),('WFST','слово'),('Лучевой поиск','фонема'),('Лучевой поиск','слово'),('Формантный синтез','фонема'),('Конкатенативный синтез','дифон')) v(a,u);

INSERT INTO modern_algorithms (name, architecture, is_end_to_end, implementation_level, data_requirements, paper_url) VALUES
('DNN-HMM (TDNN)','Нейросеть оценивает состояния HMM',FALSE,4,'Сотни часов с выравниванием','https://www.cs.toronto.edu/~hinton/absps/DNN-2012-proof.pdf'),
('RNN','Рекуррентные сети (BiRNN, LSTM)',FALSE,2,'Сотни и тысячи часов','https://arxiv.org/abs/1303.5778'),
('CTC','Функция потерь для выравнивания без разметки границ',TRUE,2,'Пары «аудио — текст», от сотен часов','https://www.cs.toronto.edu/~graves/icml_2006.pdf'),
('RNN-T','Transducer: энкодер, предсказатель и объединяющая сеть',TRUE,4,'Тысячи часов, подходит для потоковой работы','https://arxiv.org/abs/1211.3711'),
('Attention Encoder-Decoder','Декодер с вниманием к выходам энкодера',TRUE,3,'Тысячи часов размеченных пар','https://arxiv.org/abs/1508.01211'),
('Transformer','Многоголовое самовнимание без рекуррентности',TRUE,3,'Большие корпуса','https://arxiv.org/abs/1706.03762'),
('Conformer','Самовнимание и depthwise-свёртка в макарон-блоке',TRUE,4,'Большие корпуса, аугментация SpecAugment','https://arxiv.org/abs/2005.08100'),
('Self-supervised pretraining','Предобучение на неразмеченном звуке',TRUE,5,'Десятки тысяч часов без разметки и мало разметки','https://arxiv.org/abs/2006.11477'),
('Причинные расширенные свёртки','Авторегрессионная свёрточная сеть (WaveNet)',FALSE,4,'Десятки часов записи диктора','https://arxiv.org/abs/1609.03499'),
('VAE + Flow + GAN','Вариационный вывод, нормализующие потоки, состязательное обучение',TRUE,5,'Десятки часов пар «текст — аудио»','https://arxiv.org/abs/2106.06103');

INSERT INTO modern_algorithm_structural_units
SELECT pg_temp.ref('modern_algorithms','algorithm_id',a), pg_temp.ref('structural_units','unit_id',u)
FROM (VALUES ('DNN-HMM (TDNN)','сенон'),('CTC','графема'),('CTC','фонема'),('CTC','подслово (BPE)'),
('RNN-T','графема'),('RNN-T','подслово (BPE)'),('Attention Encoder-Decoder','графема'),('Attention Encoder-Decoder','подслово (BPE)'),
('Причинные расширенные свёртки','отсчёт сигнала')) v(a,u);

INSERT INTO system_languages SELECT pg_temp.sys(sys), pg_temp.ref('languages','language_id',x) FROM p, unnest(string_to_array(langs,',')) x;
INSERT INTO system_tasks SELECT pg_temp.sys(sys), pg_temp.ref('tasks','task_id',x), n=1 FROM p, unnest(string_to_array(tasks,',')) WITH ORDINALITY t(x,n);
INSERT INTO system_vocabulary_types SELECT pg_temp.sys(sys), pg_temp.ref('vocabulary_types','vocabulary_type_id',x) FROM p, unnest(string_to_array(vocab,',')) x;
INSERT INTO system_speaker_dependency SELECT pg_temp.sys(sys), pg_temp.ref('speaker_dependency_types','dependency_id',x) FROM p, unnest(string_to_array(dep,',')) x;
INSERT INTO system_speech_types SELECT pg_temp.sys(sys), pg_temp.ref('speech_types','speech_type_id',x) FROM p, unnest(string_to_array(speech,',')) x;
INSERT INTO system_feature_extraction SELECT pg_temp.sys(sys), pg_temp.ref('feature_extraction_methods','method_id',x), n=1 FROM p, unnest(string_to_array(feats,',')) WITH ORDINALITY t(x,n);
INSERT INTO system_classical_algorithms SELECT pg_temp.sys(sys), pg_temp.ref('classical_algorithms','algorithm_id',x) FROM p, unnest(string_to_array(classic,',')) x;
INSERT INTO system_modern_algorithms SELECT pg_temp.sys(sys), pg_temp.ref('modern_algorithms','algorithm_id',x) FROM p, unnest(string_to_array(modern,',')) x;

INSERT INTO researchers (first_name, last_name, country, birth_date, death_date, biography) VALUES
('Homer','Dudley','США','1896-11-14',NULL,'Инженер Bell Labs, создатель вокодера и Voder'),
('K. H.','Davis','США',NULL,NULL,'Bell Labs, один из авторов распознавателя цифр Audrey'),
('William C.','Dersch','США',NULL,NULL,'Инженер IBM, разработчик Shoebox'),
('Kuniichi','Nagata','Япония',NULL,NULL,'NEC, работы по аппаратному распознаванию цифр'),
('Тарас','Винцюк','СССР / Украина','1939-03-10','2012-05-29','Киевская школа: динамическое программирование для распознавания слов'),
('Fumitada','Itakura','Япония','1940-08-06',NULL,'Один из создателей линейного предсказания речи'),
('Hiroaki','Sakoe','Япония',NULL,NULL,'NEC, алгоритм DTW с ограничениями Сакоэ — Тиба'),
('Raj','Reddy','Индия / США','1937-06-13',NULL,'Пионер распознавания слитной речи, лауреат премии Тьюринга'),
('Bruce','Lowerre','США',NULL,NULL,'Автор системы Harpy'),
('Frederick','Jelinek','Чехия / США','1932-11-18','2010-09-14','Руководил статистическим подходом к ASR в IBM'),
('James K.','Baker','США',NULL,NULL,'Применил HMM в ASR, сооснователь Dragon Systems'),
('Janet M.','Baker','США',NULL,NULL,'Сооснователь Dragon Systems'),
('Paul','Mermelstein',NULL,NULL,NULL,'Соавтор работы о мел-кепстральных признаках'),
('Lawrence','Rabiner','США','1943-09-28',NULL,'Автор классического обзора HMM для распознавания речи'),
('Dennis H.','Klatt','США','1938-03-31','1988-12-30','Формантный синтез, основа DECtalk'),
('Kai-Fu','Lee','Тайвань / США','1961-12-03',NULL,'Создал систему Sphinx в CMU'),
('Alan W.','Black',NULL,NULL,NULL,'Один из авторов Festival'),
('Paul','Taylor',NULL,NULL,NULL,'Один из авторов Festival'),
('Alex','Graves',NULL,NULL,NULL,'Автор CTC и RNN-T'),
('Geoffrey','Hinton','Великобритания / Канада','1947-12-06',NULL,'Глубокое обучение; DNN для акустического моделирования'),
('Daniel','Povey','Великобритания',NULL,NULL,'Основной автор Kaldi'),
('Awni','Hannun',NULL,NULL,NULL,'Первый автор Deep Speech'),
('Andrew','Ng','США','1976-04-18',NULL,'Соавтор Deep Speech'),
('Aäron','van den Oord',NULL,NULL,NULL,'Первый автор WaveNet'),
('Yuxuan','Wang',NULL,NULL,NULL,'Автор Tacotron'),
('Jonathan','Shen',NULL,NULL,NULL,'Первый автор Tacotron 2'),
('Shinji','Watanabe',NULL,NULL,NULL,'Руководитель ESPnet'),
('Николай','Шмырёв','Россия',NULL,NULL,'Основной разработчик Vosk'),
('Alexei','Baevski',NULL,NULL,NULL,'Первый автор wav2vec 2.0'),
('Anmol','Gulati',NULL,NULL,NULL,'Первый автор Conformer'),
('Yi','Ren',NULL,NULL,NULL,'Первый автор FastSpeech 2'),
('Jaehyeon','Kim',NULL,NULL,NULL,'Первый автор VITS'),
('Alec','Radford',NULL,NULL,NULL,'Первый автор статьи о Whisper');

INSERT INTO system_researchers
SELECT pg_temp.sys(s), pg_temp.ref('researchers','researcher_id',r), role FROM (VALUES
('Voder','Dudley','создатель'),('Audrey','Davis','разработчик'),('IBM Shoebox','Dersch','разработчик'),
('Harpy','Lowerre','ключевой разработчик'),('Harpy','Reddy','научный руководитель'),
('CMU Sphinx','Lee','создатель'),('CMU Sphinx','Reddy','научный руководитель'),
('DECtalk','Klatt','автор алгоритмов синтеза'),('Festival','Black','ключевой разработчик'),('Festival','Taylor','ключевой разработчик'),
('Kaldi','Povey','создатель'),('Deep Speech (Baidu)','Hannun','первый автор'),('Deep Speech (Baidu)','Ng','руководитель'),
('WaveNet','van den Oord','первый автор'),('Tacotron 2','Shen','первый автор'),('Tacotron 2','Wang','соавтор'),
('ESPnet','Watanabe','руководитель проекта'),('Vosk','Шмырёв','ключевой разработчик'),('wav2vec 2.0','Baevski','первый автор'),
('Conformer','Gulati','первый автор'),('FastSpeech 2','Ren','первый автор'),('VITS','Kim','первый автор'),('Whisper','Radford','первый автор')) v(s,r,role);
-- у Dragon два основателя с одной фамилией, поэтому они добавляются отдельно
INSERT INTO system_researchers
SELECT pg_temp.sys('Dragon NaturallySpeaking'), researcher_id, 'сооснователь компании-разработчика'
FROM researchers WHERE last_name = 'Baker';

INSERT INTO historical_events (name, event_date, date_precision, description, source_url) VALUES
('Демонстрация Voder на Всемирной выставке','1939-01-01','year','Первый публичный показ электронного синтеза речи','https://en.wikipedia.org/wiki/Voder'),
('Создание распознавателя цифр Audrey','1952-01-01','year','Первая известная система распознавания произнесённых цифр','https://en.wikipedia.org/wiki/Speech_recognition#History'),
('Показ IBM Shoebox на выставке в Сиэтле','1962-01-01','year','Публичная демонстрация машины, понимающей 16 слов','https://en.wikipedia.org/wiki/IBM_Shoebox'),
('Динамическое программирование для распознавания слов','1968-01-01','year','Работа Т. К. Винцюка о выравнивании речи по времени','https://doi.org/10.1007/BF01074755'),
('Старт программы DARPA Speech Understanding Research','1971-01-01','year','Пятилетняя программа распознавания слитной речи, итогом стала в том числе Harpy','https://en.wikipedia.org/wiki/Speech_recognition#History'),
('Первая конференция ICASSP','1976-01-01','year','Главная конференция IEEE по обработке сигналов и речи','https://en.wikipedia.org/wiki/International_Conference_on_Acoustics,_Speech,_and_Signal_Processing'),
('Распознаватель цифр NEC','1963-01-01','year','Аппаратный распознаватель цифр К. Нагаты и коллег','https://web.ece.ucsb.edu/Faculty/Rabiner/ece259/Reprints/354_LALI-ASRHistory-final-10-8.pdf'),
('Распознавание на основе линейного предсказания','1975-02-01','month','Статья Ф. Итакуры о мере близости для LPC','https://doi.org/10.1109/TASSP.1975.1162641'),
('Статистический подход к распознаванию речи в IBM','1976-04-01','month','Статья Ф. Елинека в Proceedings of the IEEE','https://doi.org/10.1109/PROC.1976.10159'),
('Алгоритм DTW Сакоэ — Тибы','1978-02-01','month','Оптимизация динамического программирования для распознавания слов','https://doi.org/10.1109/TASSP.1978.1163055'),
('Мел-кепстральные коэффициенты (Davis, Mermelstein)','1980-01-01','year','Сравнение признаков, закрепившее MFCC как стандарт','https://en.wikipedia.org/wiki/Mel-frequency_cepstrum'),
('Туториал Рабинера по HMM','1989-02-01','month','Обзор в Proceedings of the IEEE, сделавший HMM общедоступным инструментом','https://ieeexplore.ieee.org/document/18626'),
('Выход Dragon NaturallySpeaking','1997-01-01','year','Слитная диктовка на обычном ПК','https://en.wikipedia.org/wiki/Dragon_NaturallySpeaking'),
('Публикация CTC','2006-01-01','year','Обучение нейросетей без пофреймовой разметки (ICML 2006)','https://www.cs.toronto.edu/~graves/icml_2006.pdf'),
('Переход на DNN-HMM','2012-11-01','month','Совместная статья четырёх лабораторий о DNN в акустическом моделировании','https://www.cs.toronto.edu/~hinton/absps/DNN-2012-proof.pdf'),
('Публикация WaveNet','2016-09-01','month','Нейросетевая генерация сигнала резко повысила естественность синтеза','https://arxiv.org/abs/1609.03499'),
('Публикация Transformer','2017-06-01','month','Статья «Attention Is All You Need»','https://arxiv.org/abs/1706.03762'),
('Публикация wav2vec 2.0','2020-06-01','month','Самообучение резко снизило потребность в разметке','https://arxiv.org/abs/2006.11477'),
('Выпуск Whisper','2022-09-01','month','Открытая многоязычная модель большого масштаба','https://github.com/openai/whisper');

INSERT INTO event_researchers
SELECT pg_temp.ref('historical_events','event_id',e), pg_temp.ref('researchers','researcher_id',r) FROM (VALUES
('Демонстрация Voder на Всемирной выставке','Dudley'),('Создание распознавателя цифр Audrey','Davis'),
('Показ IBM Shoebox на выставке в Сиэтле','Dersch'),('Динамическое программирование для распознавания слов','Винцюк'),
('Алгоритм DTW Сакоэ — Тибы','Sakoe'),('Распознаватель цифр NEC','Nagata'),
('Распознавание на основе линейного предсказания','Itakura'),('Статистический подход к распознаванию речи в IBM','Jelinek'),('Старт программы DARPA Speech Understanding Research','Reddy'),
('Мел-кепстральные коэффициенты (Davis, Mermelstein)','Mermelstein'),('Туториал Рабинера по HMM','Rabiner'),
('Публикация CTC','Graves'),('Переход на DNN-HMM','Hinton'),('Публикация WaveNet','van den Oord'),
('Публикация wav2vec 2.0','Baevski'),('Выпуск Whisper','Radford')) v(e,r);

INSERT INTO system_events
SELECT pg_temp.sys(s), pg_temp.ref('historical_events','event_id',e) FROM (VALUES
('Voder','Демонстрация Voder на Всемирной выставке'),('Audrey','Создание распознавателя цифр Audrey'),
('IBM Shoebox','Показ IBM Shoebox на выставке в Сиэтле'),('Harpy','Старт программы DARPA Speech Understanding Research'),
('Dragon NaturallySpeaking','Выход Dragon NaturallySpeaking'),
('Kaldi','Переход на DNN-HMM'),('Deep Speech (Baidu)','Публикация CTC'),('DeepSpeech (Mozilla)','Публикация CTC'),
('WaveNet','Публикация WaveNet'),('Tacotron 2','Публикация WaveNet'),('Conformer','Публикация Transformer'),
('FastSpeech 2','Публикация Transformer'),('Whisper','Публикация Transformer'),('wav2vec 2.0','Публикация wav2vec 2.0'),
('Whisper','Выпуск Whisper')) v(s,e);

INSERT INTO datasets (name, description, purpose, total_duration_hours, sample_rate_hz, language_id, license_id, download_url, paper_url)
SELECT n, d, pur, h, sr, pg_temp.ref('languages','language_id',l), pg_temp.ref('licenses','license_id',lic), url, paper FROM (VALUES
('LibriSpeech','Читаемая речь из аудиокниг LibriVox','Training',1000,16000,'en','CC-BY-4.0','https://www.openslr.org/12',NULL),
('Libri-Light','Крупный неразмеченный корпус аудиокниг','Training',60000,16000,'en','Custom (Libri-Light)','https://github.com/facebookresearch/libri-light','https://arxiv.org/abs/1912.07875'),
('LJ Speech','13 100 фраз одной дикторки для синтеза речи','Training',24,22050,'en','Public Domain','https://keithito.com/LJ-Speech-Dataset/',NULL),
('Switchboard-1','Телефонные разговоры','Training',260,8000,'en','LDC License','https://catalog.ldc.upenn.edu/LDC97S62',NULL),
('2000 HUB5 English','Оценочный набор телефонных разговоров Hub5''00','Evaluation',NULL,8000,'en','LDC License','https://catalog.ldc.upenn.edu/LDC2002S09',NULL),
('Fisher','Телефонные разговоры, около 2000 часов в двух частях (LDC2004S13 и LDC2005S13)','Training',2000,8000,'en','LDC License','https://catalog.ldc.upenn.edu/LDC2004S13',NULL),
('Granary (английская часть)','Сводный корпус NVIDIA: размеченная и псевдоразмеченная речь','Training',120000,16000,'en','Mixed (multiple sources)','https://huggingface.co/datasets/nvidia/Granary','https://arxiv.org/abs/2505.13404'),
('TIMIT','Фонетически размеченный корпус','Benchmark',5.4,16000,'en','LDC License','https://catalog.ldc.upenn.edu/LDC93S1',NULL),
('Golos','Русскоязычный корпус команд и запросов (Сбер)','Training',1240,16000,'ru','Custom (Golos)','https://www.openslr.org/114/','https://arxiv.org/abs/2106.10161'),
('VCTK','Многодикторный английский корпус','Training',44,48000,'en','CC-BY-4.0','https://datashare.ed.ac.uk/handle/10283/3443',NULL),
('Common Voice','Краудсорсинговый корпус Mozilla','Training',NULL,48000,'multi','CC0-1.0','https://commonvoice.mozilla.org','https://arxiv.org/abs/1912.06670'),
('Google North American English TTS','Внутренний корпус одной дикторки (24.6 ч)','Training',24.6,NULL,'en','Proprietary',NULL,NULL),
('WebSpeech (Whisper)','Внутренний корпус OpenAI из веб-аудио','Training',680000,16000,'multi','Proprietary',NULL,'https://arxiv.org/abs/2212.04356')
) v(n,d,pur,h,sr,l,lic,url,paper);

INSERT INTO system_training_datasets
SELECT pg_temp.sys(s), pg_temp.ref('datasets','dataset_id',d) FROM (VALUES
('Kaldi','LibriSpeech'),('Deep Speech (Baidu)','Switchboard-1'),('DeepSpeech (Mozilla)','LibriSpeech'),('DeepSpeech (Mozilla)','Common Voice'),
('wav2vec 2.0','LibriSpeech'),('wav2vec 2.0','Libri-Light'),('Conformer','LibriSpeech'),('ESPnet','LibriSpeech'),
('Whisper','WebSpeech (Whisper)'),('Parakeet TDT 0.6B v2','LibriSpeech'),('FastSpeech 2','LJ Speech'),('VITS','LJ Speech'),('VITS','VCTK'),
('WaveNet','Google North American English TTS'),('Tacotron 2','Google North American English TTS'),('Parakeet TDT 0.6B v2','Granary (английская часть)'),('Deep Speech (Baidu)','Fisher'),
('DeepSpeech (Mozilla)','Fisher'),('DeepSpeech (Mozilla)','Switchboard-1')) v(s,d);

INSERT INTO metrics (name, description, lower_is_better, unit) VALUES
('WER','Доля ошибок по словам: замены, вставки и удаления к числу слов эталона',TRUE,'%'),
('CER','Доля ошибок по символам',TRUE,'%'),
('MOS','Средняя субъективная оценка качества речи по шкале 1–5',FALSE,'балл'),
('PER','Доля ошибок по фонемам',TRUE,'%'),
('EER','Равная вероятность ложного допуска и отказа',TRUE,'%'),
('F1','Гармоническое среднее точности и полноты',FALSE,'%'),
('RTF','Время обработки к длительности звука',TRUE,'отн.');

INSERT INTO benchmarks (name, task_id, language_id, dataset_id, audio_hours, year, url, description)
SELECT n, pg_temp.ref('tasks','task_id',t), pg_temp.ref('languages','language_id',l),
       CASE WHEN d IS NULL THEN NULL ELSE pg_temp.ref('datasets','dataset_id',d) END, h, y, url, descr FROM (VALUES
('LibriSpeech test-clean','Транскрибация слитной речи','en','LibriSpeech',5.4,2015,'https://www.openslr.org/12','Чистая читаемая речь'),
('Switchboard Hub5''00 (full)','Транскрибация слитной речи','en','2000 HUB5 English',NULL,2000,'https://catalog.ldc.upenn.edu/LDC2002S09','Телефонные разговоры, самый трудный из английских наборов здесь'),
('Golos Crowd test','Транскрибация слитной речи','ru','Golos',NULL,2021,'https://github.com/sberdevices/golos','Русские краудсорсинговые записи'),
('LJ Speech (MOS)','Синтез речи по тексту','en','LJ Speech',NULL,2017,'https://keithito.com/LJ-Speech-Dataset/','Субъективная оценка; протоколы разных статей различаются'),
('Google NA English (MOS)','Синтез речи по тексту','en','Google North American English TTS',NULL,2016,NULL,'Закрытый внутренний тест Google'),
('SUPERB','Транскрибация слитной речи','en',NULL,NULL,2021,'https://superbbenchmark.github.io/','Набор задач для самообучаемых представлений'),
('VoxCeleb','Верификация диктора','en',NULL,NULL,2017,'https://www.robots.ox.ac.uk/~vgg/data/voxceleb/','Речь знаменитостей из видео; проверка личности по голосу')
) v(n,t,l,d,h,y,url,descr);

INSERT INTO benchmark_results (system_id, benchmark_id, metric_id, value, test_date, report_url, model_variant, conditions)
SELECT pg_temp.sys(s), pg_temp.ref('benchmarks','benchmark_id',b), pg_temp.ref('metrics','metric_id',m), val, dt::date, url, var, cond FROM (VALUES
('Kaldi','LibriSpeech test-clean','WER',3.80,NULL,'https://github.com/kaldi-asr/kaldi/blob/master/egs/librispeech/s5/local/chain/tuning/run_tdnn_1d.sh','tdnn_1d_sp','большая 4-граммная LM (fglarge)'),
('DeepSpeech (Mozilla)','LibriSpeech test-clean','WER',7.06,'2020-12-01','https://github.com/mozilla/DeepSpeech/releases/tag/v0.9.3','0.9.3 en-US','с внешним scorer'),
('wav2vec 2.0','LibriSpeech test-clean','WER',1.8,'2020-06-01','https://arxiv.org/abs/2006.11477','Large LV-60k','с внешней LM'),
('Conformer','LibriSpeech test-clean','WER',1.9,'2020-05-01','https://arxiv.org/abs/2005.08100','Conformer-L','с внешней LM'),
('Conformer','LibriSpeech test-clean','WER',2.1,'2020-05-01','https://arxiv.org/abs/2005.08100','Conformer-L','без внешней LM'),
('ESPnet','LibriSpeech test-clean','WER',1.8,'2022-01-01','https://github.com/espnet/espnet/blob/master/egs2/librispeech/asr1/README.md','Conformer + WavLM','с Transformer LM'),
('ESPnet','LibriSpeech test-clean','CER',0.6,'2022-01-01','https://github.com/espnet/espnet/blob/master/egs2/librispeech/asr1/README.md','Conformer + WavLM','с Transformer LM'),
('Whisper','LibriSpeech test-clean','WER',2.5,'2022-12-01','https://arxiv.org/abs/2212.04356','large-v2','beam search и temperature fallback'),
('Whisper','LibriSpeech test-clean','WER',2.7,'2022-12-01','https://arxiv.org/abs/2212.04356','large-v2','greedy decoding'),
('Parakeet TDT 0.6B v2','LibriSpeech test-clean','WER',1.69,NULL,'https://huggingface.co/nvidia/parakeet-tdt-0.6b-v2','0.6B v2','greedy, без внешней LM'),
('Vosk','LibriSpeech test-clean','WER',5.69,NULL,'https://alphacephei.com/vosk/models','vosk-model-en-us-0.22','по таблице разработчика'),
('Vosk','Golos Crowd test','WER',4.4,NULL,'https://alphacephei.com/vosk/models','vosk-model-ru-0.42','по таблице разработчика'),
('Deep Speech (Baidu)','Switchboard Hub5''00 (full)','WER',16.0,'2014-12-01','https://arxiv.org/abs/1412.5567','ансамбль, SWB + Fisher','с N-граммной LM'),
('WaveNet','Google NA English (MOS)','MOS',4.21,'2016-09-01','https://arxiv.org/abs/1609.03499','WaveNet (L+F)','условие по лингвистическим признакам и F0'),
('Tacotron 2','Google NA English (MOS)','MOS',4.53,'2017-12-01','https://arxiv.org/abs/1712.05884','Tacotron 2 + WaveNet','естественная речь: 4.58'),
('FastSpeech 2','LJ Speech (MOS)','MOS',3.83,'2020-06-01','https://arxiv.org/abs/2006.04558','Mel + Parallel WaveGAN','естественная речь: 4.30'),
('VITS','LJ Speech (MOS)','MOS',4.43,'2021-06-01','https://arxiv.org/abs/2106.06103','VITS','естественная речь: 4.46'),
('wav2vec 2.0','SUPERB','PER',4.75,'2021-05-01','https://arxiv.org/abs/2105.01051','Large LV-60k','распознавание фонем, замороженный энкодер'),
('wav2vec 2.0','SUPERB','F1',87.11,'2021-05-01','https://arxiv.org/abs/2105.01051','Large LV-60k','извлечение слотов, замороженный энкодер'),
('wav2vec 2.0','VoxCeleb','EER',5.65,'2021-05-01','https://arxiv.org/abs/2105.01051','Large LV-60k','верификация диктора, замороженный энкодер')
) v(s,b,m,val,dt,url,var,cond);
COMMIT;
