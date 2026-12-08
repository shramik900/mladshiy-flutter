# Каталог кандидатов на визуальные ресурсы

Этот список — источники и точные файлы, используемые приложением. Перед тестами и сборкой `tool/download_3d_art.sh` загружает WebP-рендеры в `assets/images/`, проверяет MIME-тип и записывает SHA-256 в `assets/images/SHA256SUMS`. При недоступности сети остаются программные fallback-иллюстрации.

## 3D-иконки для главного экрана

Источник: [3dicons.co](https://3dicons.co/). Официальная страница указывает CC0 для текущей библиотеки; отдельные рендеры подходят как PNG/WebP-иллюстрации поверх Flutter-карточек. Они не являются 3D-моделями для вращения в сцене.

| Назначение в приложении | Кандидат / локальный файл | Прямой WebP-файл |
|---|---|---|
| Логика и игры (`puzzle.webp`) | Puzzle | https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/a68576-puzzle/dynamic/200/color.webp |
| Обучение и занятия (`notebook.webp`) | Notebook | https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/628100-notebook/dynamic/200/color.webp |
| Окружающий мир (`leaf.webp`) | Leaf | https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/2c84d9-leaf/dynamic/200/color.webp |
| Речь (`headphone.webp`), математика (`calculator.webp`), внимание (`picture.webp`) | Headphone / Calculator / Picture | открыть в каталоге 3dicons.co и сохранить выбранный вариант |
| Карта (`travel.webp`, `rocket.webp`) | Travel / Rocket |
| Игры (`money-bag.webp`, `shape.webp`) | Money Bag / 3D Shape | открыть в каталоге 3dicons.co и сохранить выбранный вариант |

Для production используются варианты 400 px. `Remote3DArt` сначала читает локальный WebP из `assets/images/`, не требует сети во время запуска и показывает объёмную Flutter-иллюстрацию, если файл отсутствует.

## 3D-модели для будущей карты-приключения

Источник: [Kenney Assets](https://kenney.nl/assets). Автор указывает CC0 для игровых наборов; всё равно сохранять License.txt из каждого скачанного ZIP.

- [Nature Kit](https://kenney.nl/assets/nature-kit) — деревья, камни и растения для островков и фона.
- [Castle Kit](https://kenney.nl/assets/castle-kit) — замки и игровые ориентиры карты.
- [Food Kit](https://kenney.nl/assets/food-kit) — предметы для заданий на распознавание и сортировку.
- [Mini Characters](https://kenney.nl/assets/mini-characters) — простые персонажи; проверить, подходит ли визуальный стиль Луми.
- [Animated Characters](https://kenney.nl/assets?series=Animated+Characters) — ригованные персонажи с анимациями; это низкополигональный стиль, поэтому не смешивать автоматически с мягкими clay-рендерами.

## Анимации

Источник: [LottieFiles](https://lottiefiles.com/). Бесплатные анимации могут распространяться по Lottie Simple License, которая разрешает коммерческое использование и включение в приложение. Перед скачиванием каждой анимации проверить, что карточка помечена Free и явно показывает эту лицензию. Искать короткие циклы: waving mascot, happy bounce, star reward, floating cloud. Не заменять оригинального персонажа Луми чужим персонажем без проверки стилистической совместимости.

## Правила приёмки файлов

1. Сохранить исходную страницу, автора, название и точную лицензию в реестре.
2. Сохранить License.txt / attribution-файл, если он входит в ZIP.
3. Проверить разрешение, прозрачность, размеры, вес и корректность файла.
4. Не использовать материалы с неясной лицензией, watermark, чужими торговыми персонажами или условиями «только личное использование».
5. Добавлять в `pubspec.yaml` и UI только после фактического скачивания и проверки файла.
6. Для отсутствующего файла оставить текущий Flutter fallback — приложение должно работать офлайн.
