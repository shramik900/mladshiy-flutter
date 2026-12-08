# Каталог внешних ресурсов для «Младшего» (3–6 лет)

Дата проверки источников: 2026-12-08. Каталог относится к ветке `feature/asset-catalog-preschool` и не меняет `main`.

## Задача

Подобрать совместимые по стилю и лицензиям ресурсы для детского приложения: дружелюбные персонажи, животные, островной мир, предметы для заданий, короткие анимации, звуковая обратная связь и русская озвучка. Приоритеты: CC0 / разрешённое коммерческое использование, GLB/glTF, небольшой размер, автономная работа Android, отсутствие водяных знаков и чужих узнаваемых персонажей.

## Что уже лежит в проекте

| Категория | Файлы | Текущее состояние |
|---|---|---|
| Персонаж | `assets/models/character-male-a.glb` | Kenney Mini Characters, CC0; кандидат ребёнка, ещё нужна визуальная оценка в UI |
| Островной мир | `ground-hills.glb`, `tower-base.glb`, `tree-large.glb`, `bridge-draw.glb`, `water-island.glb` | Набор простых GLB; база для карты-приключения |
| Lumi | `lib/shared/mascot.dart`, `assets/animations/lumi_sparkles.json` | Оригинальный Flutter-персонаж и оригинальная Lottie-анимация |
| UI-иконки | `assets/images/` | WebP-кандидаты из 3dicons.co; загрузка и SHA-256 предусмотрены скриптом |
| Звуки | `assets/sfx/click.wav`, `drop.wav`, `pluck.wav`, `success.wav` | Kenney Interface Sounds, CC0 |
| Шрифт | `assets/fonts/Nunito[wght].ttf` | SIL OFL 1.1; копия лицензии рядом |

Подробный текущий реестр: [ASSET_LICENSES.md](../ASSET_LICENSES.md) и [assets/images/SOURCES.md](../assets/images/SOURCES.md).

## Проверенные кандидаты для следующего скачивания

| Приоритет | Источник и прямая страница | Что взять | Лицензия / формат | Роль |
|---|---|---|---|---|
| P1 | [Quaternius Universal Base Characters](https://quaternius.com/packs/universalbasecharacters.html) | 6 базовых гуманоидов, причёски и вариации | CC0; GLB/glTF, FBX, Blend | Основной кандидат для ребёнка/взрослого-помощника; совместимый humanoid rig |
| P1 | [Quaternius Ultimate Animated Animals](https://quaternius.com/packs/ultimateanimatedanimals.html) | Животные с готовыми циклами | CC0 на странице набора; проверить содержимое ZIP и формат GLB | Животные в заданиях «Окружающий мир» |
| P1 | [Quaternius Ultimate Animated Character](https://quaternius.com/packs/ultimatedanimatedcharacter.html) | Набор готовых анимированных персонажей | Страница набора указывает CC0; FBX/OBJ/Blend | Альтернативы и клипы; проверить совместимость ригов |
| P1 | [KayKit Character Animations](https://kaylousberg.com/game-assets/character-animations) | Жесты, приветствие, радость, ходьба, прыжок | CC0; FBX/glTF; retarget на совместимый humanoid rig | Анимации персонажа; не импортировать боевые клипы в детский UX |
| P1 | [Kenney Mini Characters](https://kenney.nl/assets/mini-characters) | Дополнительные мини-персонажи | CC0; 3D-модели с анимацией | Уже есть один персонаж; оценить остальные перед добавлением |
| P2 | [Kenney Nature Kit](https://kenney.nl/assets/nature-kit) | Растения, деревья, камни | CC0; сохранить License.txt из ZIP | Декор островов и природных сцен |
| P2 | [Kenney Castle Kit](https://kenney.nl/assets/castle-kit) | Башни, мосты, замковые детали | CC0; сохранить License.txt | Расширить карту мира; часть ассетов уже импортирована |
| P2 | [3dicons](https://3dicons.co/) | Предметные 3D-рендеры: фрукты, формы, книги, транспорт | Текущая библиотека обозначена CC0; PNG/WebP-рендеры, не вращаемые 3D-модели | Иллюстрации карточек и категорий |
| P2 | [Kenney UI Pack](https://kenney.nl/assets/ui-pack) | Кнопки, панели, состояния UI | CC0; 2D-графика | Только как набор отдельных элементов, не менять визуальный стиль приложения на плоский |
| P2 | [Poly Haven](https://polyhaven.com/) | HDRI, материалы, отдельные модели | CC0; форматы зависят от ассета | Для света/материалов 3D-сцен; применять выборочно из-за размера |
| P2 | [LottieFiles](https://lottiefiles.com/) | Короткие циклы звёзд, облаков, наград, жестов | Только конкретные карточки с пометкой Free и Lottie Simple License | Дополнительные микроанимации; не заменять Lumi |
| P3 | [Mixkit Sound Effects](https://mixkit.co/free-sound-effects/) | Мягкие клики, успех, переходы, природа | Mixkit Free License; проверять ограничения на каждый файл | Дополнить звуки без навязчивости |
| P3 | [Pixabay Sound Effects](https://pixabay.com/sound-effects/) | Природа, животные, мягкие UI-звуки | Pixabay Content License; проверять сторонние права и запрет перепродажи исходников | Звуковые сцены |
| P3 | [Freesound](https://freesound.org/) | Отдельные записи животных/природы | Фильтровать CC0 или CC-BY; избегать CC-BY-NC | Реалистичные короткие звуки с атрибуцией при необходимости |

## Озвучка

1. **Базовый путь — `flutter_tts` + системный русский голос Android.** Не добавлять тяжёлую модель в APK; проверять наличие русского голоса на устройстве, темп и произношение.
2. **Дополнительный путь — локальный neural TTS только после замера.** `supertonic_flutter` поддерживает много языков, но модель может добавить сотни мегабайт. Не включать в стандартную сборку до проверки размера APK, RAM, времени первого запуска и качества русского произношения на реальном Android.
3. **Записанные фразы** — только собственные записи или файлы с явно подтверждёнными правами на распространение внутри приложения. Не скачивать голоса из роликов, TikTok, VK, Telegram или мультфильмов.

## Правила отбора для детского продукта

- Предпочитать мягкий мультяшный стиль, большие читаемые формы и спокойную палитру; не смешивать реалистичные PBR-модели с low-poly персонажами без художественной проверки.
- Для экранов 3–4 лет — одна цель на экран, крупные зоны нажатия, минимум текста, голосовая инструкция.
- Для 5–6 лет — более сложные пары/последовательности/сортировка, но те же персонажи и визуальный язык.
- Для Android загружать локальные GLB и аудио; приложение должно запускаться без сети.
- Не включать весь ZIP в APK. Выбирать только нужные модели, оптимизировать текстуры и аудио, сохранять исходную лицензию.
- Каждая загружаемая единица должна иметь: publisher, exact page URL, download URL (если официальный), license, license evidence date, format, byte size, SHA-256, attribution text, app destination, approval status.
- Не добавлять ресурс в UI, пока файл реально не скачан, не проверен и не протестирован на Android.
- Не использовать персонажей Disney/Pixar/других франшиз, музыку/голоса из сериалов и пользовательские материалы из соцсетей без письменного разрешения.

## План интеграции

1. P1: проверить визуально Quaternius Universal Base и животных, подобрать один основной humanoid rig.
2. P1: загрузить 3–5 безопасных анимаций: idle, wave, happy, jump, walk; retarget и экспортировать в GLB.
3. P2: добавить 8–12 предметных иллюстраций для существующих категорий обучения, с локальным fallback.
4. P2: расширить островную карту 3–5 объектами природы, сохранив умеренный размер.
5. P3: прослушать 10–15 коротких звуков и выбрать не более 5 для прототипа.
6. Проверить на Android: размер APK, время старта, FPS, расход памяти, офлайн-режим, корректность TTS.
7. Только после проверки — отдельный PR; `main` не затрагивать автоматически.

## Важное о поиске

Каталог составлен по открытым индексируемым страницам авторов/поставщиков. Частные группы и закрытые чаты Telegram/VK не являются общедоступными источниками; материалы из них не включать без разрешения и проверяемой лицензии. У Quaternius лицензия может различаться между наборами: FAQ просит смотреть лицензию конкретного пака и файл лицензии внутри ZIP. У KayKit также проверять страницу именно выбранного пака, а не считать весь магазин единым CC0.

## Источники для проверки

- [Quaternius Universal Base Characters](https://quaternius.com/packs/universalbasecharacters.html)
- [Quaternius FAQ — лицензии наборов](https://quaternius.com/faq.html)
- [Quaternius Ultimate Animated Animals](https://quaternius.com/packs/ultimateanimatedanimals.html)
- [KayKit Character Animations](https://kaylousberg.com/game-assets/character-animations)
- [Kenney Mini Characters](https://kenney.nl/assets/mini-characters)
- [Kenney UI Pack](https://kenney.nl/assets/ui-pack)
- [Kenney Interface Sounds](https://kenney.nl/assets/interface-sounds)
- [3dicons](https://3dicons.co/)
- [Poly Haven](https://polyhaven.com/)
- [LottieFiles licensing](https://lottiefiles.com/page/license)
- [flutter_tts](https://pub.dev/packages/flutter_tts)
- [Mixkit Free Sound Effects](https://mixkit.co/free-sound-effects/)
- [Pixabay Sound Effects](https://pixabay.com/sound-effects/)
- [Freesound](https://freesound.org/)

## Статус

- [x] Проанализировано дерево текущей 3D-ветки и существующие лицензии.
- [x] Создана отдельная ветка каталога.
- [x] Добавлен список источников и порядок приоритетов.
- [ ] Фактическое скачивание новых ZIP/GLB/аудиофайлов.
- [ ] Проверка SHA-256 и размеров скачанных новых файлов.
- [ ] Импорт новых файлов в Flutter и проверка Android.
