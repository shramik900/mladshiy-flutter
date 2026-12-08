# Реестр ресурсов и лицензий

| Ресурс в приложении | Источник | Лицензия / статус |
|---|---|---|
| assets/models/character-male-a.glb | Kenney Mini Characters | CC0 1.0; разрешено использование и изменение |
| assets/models/ground-hills.glb, tower-base.glb, tree-large.glb, bridge-draw.glb | Kenney Castle Kit | CC0 1.0; разрешено использование и изменение |
| assets/models/water-island.glb | Kenney Hexagon | CC0 1.0; разрешено использование и изменение |
| assets/sfx/click.wav, success.wav, drop.wav, pluck.wav | Kenney Interface Sounds | CC0 1.0; WAV — исходники, MP3 создаются из них перед APK-сборкой |
| assets/animations/lumi_sparkles.json | Создана специально для проекта | Оригинальная Lottie-анимация, сторонние материалы не использованы |
| 3D-рендеры интерфейса | 3dicons.co | CC0 для текущей библиотеки; WebP загружаются скриптом `tool/download_3d_art.sh` и встраиваются в APK локально; при отсутствии файла используется локальный fallback |
| Персонаж Луми (векторный fallback) | Flutter CustomPainter, создан для проекта | Оригинальная работа проекта |
| Material Icons | Flutter SDK | Apache License 2.0 |
| flutter_3d_controller | pub.dev | MIT; использует локальные GLB-модели через Android WebView |
| Шрифт Nunito с кириллицей | Google Fonts / googlefonts/nunito | SIL Open Font License 1.1; копия лицензии хранится в assets/fonts/OFL.txt |
| Системный TTS | Android / установленный голос устройства | Условия поставщика голоса и устройства; предзаписанные голоса не включены |

## Источники моделей

- [Kenney Mini Characters](https://kenney.nl/assets/mini-characters) — CC0. В проект включена модель character-male-a.glb. Публичное зеркало исходного файла: [shorepine/kenney](https://github.com/shorepine/kenney/tree/main/3d/mini-characters).
- [Kenney Castle Kit](https://kenney.nl/assets/castle-kit) — CC0. В проект включены холмы, башня, дерево и разводной мост из каталога 3d/castle.
- [Kenney Hexagon](https://kenney.nl/assets/hexagon-kit) — CC0. В проект включён water-island.glb из каталога 3d/hexagon.
- Исходные файлы моделей получены из публичного зеркала [shorepine/kenney](https://github.com/shorepine/kenney). Официальные страницы Kenney указаны выше как источник и подтверждение лицензии; сами файлы хранятся локально и не требуют сети во время запуска 3D-просмотра.

## Источники звуков

- [Kenney Interface Sounds](https://kenney.nl/assets/interface-sounds) — CC0. WAV-файлы получены из публичного репозитория [Calinou/kenney-interface-sounds](https://github.com/Calinou/kenney-interface-sounds/tree/master/addons/kenney_interface_sounds).
- В репозитории хранятся исходные CC0 WAV; перед APK-сборкой скрипт tool/convert_sfx_to_mp3.sh преобразует их в MP3 через FFmpeg. В приложении MP3 воспроизводятся через audioplayers; WAV остаются исходниками.

## Анимации и голос

- assets/animations/lumi_sparkles.json — оригинальный Lottie JSON проекта; проигрывается пакетом lottie.
- Отдельные сторонние LottieFiles-анимации пока не включены. Для каждой будущей загрузки требуется подтвердить статус Free и лицензию конкретной карточки.
- assets/voice/ оставлен для готовых русских фраз. Сейчас используется гибридный механизм: локальная запись при наличии файла и системный русский TTS как fallback. Не включать записи Edge TTS до отдельной проверки условий распространения.

## Технические требования 3D

- GLB-модели отображаются пакетом flutter_3d_controller (MIT) и загружаются из локальных assets.
- Android требует INTERNET permission, android:usesCleartextTraffic="true" и minSdk 21 для встроенного просмотрщика. Скрипт tool/configure_android.sh применяет эти настройки после генерации Android-платформы.
- Для локального запуска сначала выполнить bash tool/convert_sfx_to_mp3.sh, затем flutter run. После flutter create для Android выполнить bash tool/configure_android.sh.
- Векторный Flutter fallback остаётся доступен, если 3D-плагин не поддерживается, модель не загрузилась или экран открыт в тестовой среде.
