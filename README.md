# Младший

Flutter-приложение для мягкого обучения детей 3–6 лет. Android — первая целевая платформа.

## Реализовано
- Возрастные группы 3–4 и 5–6 лет с сохранением выбора.
- Пять направлений: речь, математика, внимание, логика, окружающий мир.
- Отдельные задания и уровень сложности для каждой возрастной группы.
- Проверка ответа, доброжелательная обратная связь и объяснение.
- Начисление звёзд один раз за каждое задание, локальное сохранение прогресса.
- Родительские настройки, звук и спокойный режим.
- Необязательная озвучка через системный TTS; без собственного облачного сервиса.

## Запуск
1. Установить Flutter stable.
2. Выполнить `flutter create . --platforms=android` (если папка `android/` отсутствует).
3. Выполнить `flutter pub get`.
4. Выполнить `flutter run`.

Проверки: `flutter analyze --fatal-infos` и `flutter test`.

## Ограничения прототипа
- Настройка дневного времени — напоминание/ориентир, не блокировка Android.
- TTS использует установленный на устройстве голос; наличие русского голоса зависит от устройства.
- В проект не включены сторонние картинки, шрифты или аудиофайлы. Персонаж Луми нарисован средствами Flutter; дополнительные иллюстрации будут добавляться отдельно.
- APK не считается проверенным, пока CI или локальная среда действительно не выполнит сборку.


### Версия 0.3.0
- На главном экране появился оригинальный векторный персонаж Луми. Он рисуется средствами Flutter и работает офлайн.
- Приветственная панель обновлена: мягкий цветовой градиент, приветствие персонажа и быстрый переход к занятию.


### Версия 0.4.0
Экран занятий обновлён крупными интерактивными карточками, визуальной обратной связью, доступными подписями и адаптацией ширины для больших экранов.

### Игры (версия 0.7.0)
В приложении есть пять офлайн-мини-игр: сортировка предметов, поиск пар, счёт, подбор геометрических форм перетаскиванием и продолжение закономерностей. Сложность счёта и узоров зависит от выбранной возрастной группы. Результаты и игровые звёзды сохраняются локально.

### Игры (версия 0.7.0)
В приложении есть пять офлайн-мини-игр: сортировка предметов, поиск пар, счёт, подбор геометрических форм перетаскиванием и продолжение закономерностей. Сложность счёта и узоров зависит от выбранной возрастной группы. Результаты и игровые звёзды сохраняются локально.


### Игровые награды (версия 0.6.0)
Мини-игры дают локальные игровые звёзды и сохраняют число побед отдельно для сортировки, пар и счёта. На экране достижений показываются игровые результаты и пять наград. Победа сопровождается короткой анимацией, системным звуковым сигналом и тактильным откликом (если устройство поддерживает их). Неверный ответ в игре на счёт не сбрасывает раунд: ребёнок может попробовать ещё раз. Все результаты хранятся на устройстве.


### Версия 0.8.0
Добавлен экран «Приключение Луми»: ежедневные задания и карта прогресса с открываемыми остановками. Ежедневные счётчики занятий и игр хранятся локально на устройстве; смена даты автоматически начинает новый набор ежедневных целей.


## Quality checks (0.9.0)

Run these commands from the project root:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test --reporter expanded
flutter build apk --debug
```

The parent section and progress/statistics screen use a simple arithmetic gate to reduce accidental child access. It is not a secure PIN or account authentication mechanism. Speech uses the device's installed Russian TTS voice when available; missing speech services do not block activities.


## UI, feedback and parent access (0.10.0)

- Central Material 3 theme with a soft child-friendly palette and a dedicated high-contrast theme.
- Shared cards and the Lumi mascot use short motion transitions; interactive cards provide light haptic feedback.
- System TTS and system sound effects are optional. If the device has no Russian speech engine or system sound support, the visual activity flow continues without interruption. No audio files are required.
- Lesson rewards animate when a new star is earned. Mini-game completion uses an animated reward dialog.
- The parent settings and progress screens are protected by a randomly generated arithmetic question. This is a casual child barrier, not secure authentication.
- Progress, game rewards, age selection, sound preference and daily time recommendation are stored locally with SharedPreferences.
- CI checks formatting, runs static analysis and tests, then builds and uploads a debug APK.


### Версия 0.12.0 — расширение дошкольной программы

- Библиотека расширена до 50 коротких заданий: по 25 для возраста 3–4 и 5–6 лет.
- В каждой возрастной группе пять направлений: речь, математика, внимание, логика и окружающий мир; по пять заданий на направление.
- Добавлены упражнения на рифмы и слоги, вычитание и числовые последовательности, наблюдательность, классификацию, растения, животных и круговорот воды.
- Добавлен международный обзор дошкольных образовательных проектов и открытых ресурсов: `docs/GLOBAL_PRESCHOOL_RESEARCH.md`.
- Добавлен тест баланса учебного контента по возрасту и направлению.
- Используются только собственные задания и ассеты с проверяемыми лицензиями; закрытые сообщения, детские фото и чужие голоса не импортируются.
