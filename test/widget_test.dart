import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mladshiy/app/mladshiy_app.dart';
import 'package:mladshiy/features/games/data/game_rewards.dart';
import 'package:mladshiy/features/animals/animal_world_screen.dart';
import 'package:mladshiy/features/world/lumi_world_screen.dart';
import 'package:mladshiy/features/games/games_screen.dart';
import 'package:mladshiy/features/learning/data/learning_content.dart';
import 'package:mladshiy/features/parents/parents_screen.dart';
import 'package:mladshiy/features/progress/adventure_screen.dart';
import 'package:mladshiy/features/progress/progress_screen.dart';
import 'package:mladshiy/shared/mascot.dart';
import 'package:mladshiy/shared/adaptive_difficulty.dart';
import 'package:mladshiy/shared/app_language.dart';
import 'package:mladshiy/shared/speech_answer_button.dart';
import 'package:mladshiy/shared/local_3d_model.dart';
import 'package:mladshiy/shared/star_reward.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppLanguage.locale.value = const Locale('ru');
  });

  Widget testApp(Widget home) => MaterialApp(locale: const Locale('ru'), supportedLocales: const [Locale('ru'), Locale('tt'), Locale('en')], localizationsDelegates: GlobalMaterialLocalizations.delegates, home: home);

  test('adaptive difficulty rises after a three-answer streak and falls after two misses', () {
    var state = const AdaptiveDifficultyState(level: 2);
    state = AdaptiveDifficulty.record(state, correct: true);
    state = AdaptiveDifficulty.record(state, correct: true);
    expect(AdaptiveDifficulty.record(state, correct: true).level, 3);
    state = const AdaptiveDifficultyState(level: 3);
    state = AdaptiveDifficulty.record(state, correct: false);
    expect(AdaptiveDifficulty.record(state, correct: false).level, 2);
  });

  test('spoken answers match choices independent of case and punctuation', () {
    expect(SpeechAnswerMatcher.matchIndex(['Кошка', 'Собака'], 'КОШКА!'), 0);
    expect(SpeechAnswerMatcher.matchIndex(['Кошка', 'Собака'], 'это собака'), isNull);
  });

  test('translations cover the three app languages', () {
    expect(AppLanguage.translate('Выбери занятие', 'en'), 'Choose an activity');
    expect(AppLanguage.translate('Выбери занятие', 'tt'), 'Шөгыльне сайла');
    expect(AppLanguage.translate('Выбери занятие', 'ru'), 'Выбери занятие');
  });

  test('animated GLB chooses idle rather than an attack clip', () {
    expect(Local3DModel.chooseAnimation(
      ['AnimalArmature|Attack_Headbutt', 'AnimalArmature|Idle', 'AnimalArmature|Walk'],
      'idle',
    ), 'AnimalArmature|Idle');
  });

  test('age groups contain separate activities', () {
    final younger = activitiesFor(AgeBand.threeToFour);
    final older = activitiesFor(AgeBand.fiveToSix);
    expect(younger, isNotEmpty);
    expect(older, isNotEmpty);
    expect(younger.every((a) => a.ageBand == AgeBand.threeToFour), isTrue);
    expect(older.every((a) => a.ageBand == AgeBand.fiveToSix), isTrue);
  });

  test('each age band has a balanced preschool activity library', () {
    for (final ageBand in AgeBand.values) {
      final activities = activitiesFor(ageBand);
      expect(activities, hasLength(25));
      expect(activities.map((item) => item.subject).toSet(), {
        'Речь',
        'Математика',
        'Внимание',
        'Логика',
        'Окружающий мир',
      });
      for (final subject in [
        'Речь',
        'Математика',
        'Внимание',
        'Логика',
        'Окружающий мир',
      ]) {
        expect(
          activities.where((item) => item.subject == subject),
          hasLength(5),
          reason: '${ageBand.label}: $subject should have five activities',
        );
      }
      expect(activities.every((item) => item.explanation.trim().isNotEmpty), isTrue);
    }
  });

  test('all activities have unique ids and valid answer indexes', () {
    final ids = learningActivities.map((a) => a.id).toSet();
    expect(ids.length, learningActivities.length);
    for (final activity in learningActivities) {
      expect(activity.options, isNotEmpty);
      expect(activity.correctIndex, inInclusiveRange(0, activity.options.length - 1));
    }
  });

  test('game win persists stars, wins and daily counters', () async {
    await GameRewards.recordWin('test_game');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('game_test_game_wins'), 1);
    expect(prefs.getInt('game_stars'), 1);
    expect(prefs.getInt('games_completed'), 1);
    final now = DateTime.now();
    final stamp = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    expect(prefs.getInt('daily_${stamp}_games'), 1);
    expect(prefs.getInt('daily_${stamp}_stars'), 1);
  });

  testWidgets('application starts on the child home screen', (tester) async {
    await tester.pumpWidget(const MladshiyApp());
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.textContaining('Привет'), findsWidgets);
    expect(find.text('Исследуй мир Луми'), findsOneWidget);
  });

  testWidgets('Tatar app language keeps Material AppBar localizations available', (tester) async {
    AppLanguage.locale.value = const Locale('tt');
    await tester.pumpWidget(const MladshiyApp(enable3D: false));
    await tester.pump(const Duration(milliseconds: 100));

    final explore = find.text('Өйрәнергә');
    await tester.ensureVisible(explore);
    await tester.tap(explore);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Зур Луми дөньясы'), findsOneWidget);
  });

  testWidgets('Lumi world exposes exploration places and animal discovery', (tester) async {
    // This screen uses the app-wide language notifier rather than MaterialApp.locale.
    AppLanguage.locale.value = const Locale('ru');
    expect(AppLanguage.translate('Лес друзей', AppLanguage.locale.value.languageCode), 'Лес друзей');
    await tester.pumpWidget(
      testApp(const LumiWorldScreen(ageBand: AgeBand.threeToFour, enable3D: false)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Большой мир Луми'), findsOneWidget);
    expect(find.text('Куда отправимся?'), findsOneWidget);

    // ListView lazily builds the destination chips only when their sliver is visible.
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Лес друзей'), findsOneWidget);
    expect(find.text('Озеро открытий'), findsOneWidget);
    await tester.ensureVisible(find.text('Лес друзей'));
    await tester.tap(find.text('Лес друзей'));
    await tester.pump(const Duration(milliseconds: 950));
    expect(find.text('Лес друзей'), findsWidgets);
  });

  testWidgets('animal world opens with a local animal fact', (tester) async {
    await tester.pumpWidget(
      testApp(const AnimalWorldScreen(ageBand: AgeBand.threeToFour)),
    );
    expect(find.text('Животные Луми'), findsOneWidget);
    expect(find.text('Альпака'), findsOneWidget);
    expect(find.text('У альпаки мягкая и пушистая шерсть.'), findsOneWidget);
    expect(find.text('Послушать Луми'), findsOneWidget);
  });

  testWidgets('home navigation opens games', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 1200);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(const MladshiyApp());
    await tester.pump(const Duration(milliseconds: 100));
    final gamesButton = find.text('Все игры');
    await tester.ensureVisible(gamesButton);
    await tester.tap(gamesButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byType(GamesScreen), findsOneWidget);
    expect(find.text('Играй и узнавай'), findsOneWidget);
  });

  testWidgets('new lesson reward has an accessible animated star', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: StarReward())));
    expect(find.text('Звёздочка получена!'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });

  testWidgets('mascot renders as a local vector illustration', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: MladshiyMascot(animate: false))));
    expect(find.byType(MladshiyMascot), findsOneWidget);
    expect(find.byKey(const ValueKey<MascotMood>(MascotMood.gentle)), findsOneWidget);
  });

  testWidgets('games hub shows five distinct games', (tester) async {
    await tester.pumpWidget(testApp(const GamesScreen(ageBand: '3-4')));
    await tester.pump();
    expect(find.text('Разложи по домикам'), findsOneWidget);
    expect(find.text('Найди пары'), findsOneWidget);
    expect(find.text('Посчитай предметы'), findsOneWidget);
    expect(find.text('Проведи робота'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('Продолжи узор'), findsOneWidget);
  });

  testWidgets('parent gate blocks settings until math answer is correct', (tester) async {
    await tester.pumpWidget(testApp(const ParentsScreen()));
    expect(find.textContaining('Сколько будет'), findsOneWidget);
    expect(find.text('Возрастная группа'), findsNothing);
    final challenge = tester.widget<Text>(find.textContaining('Сколько будет'));
    final numbers = RegExp(r'(\d+) \+ (\d+)').firstMatch(challenge.data!)!;
    final correctAnswer = int.parse(numbers.group(1)!) + int.parse(numbers.group(2)!);
    await tester.enterText(find.byType(TextField), '0');
    await tester.ensureVisible(find.text('Продолжить'));
    await tester.tap(find.text('Продолжить'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Ответ неверный. Попробуйте ещё раз.'), findsOneWidget);
    expect(find.text('Возрастная группа'), findsNothing);
    await tester.enterText(find.byType(TextField), '$correctAnswer');
    await tester.ensureVisible(find.text('Продолжить'));
    await tester.tap(find.text('Продолжить'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Настройки семьи'), findsOneWidget);
  });

  testWidgets('progress is protected by parent gate', (tester) async {
    await tester.pumpWidget(testApp(const ProgressScreen()));
    expect(find.textContaining('Сколько будет'), findsOneWidget);
    expect(find.text('Награды Луми'), findsNothing);
  });

  testWidgets('adventure screen shows daily quests and trail', (tester) async {
    await tester.pumpWidget(testApp(const AdventureScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Задания на сегодня'), findsOneWidget);
    expect(find.text('Тропа приключений'), findsOneWidget);
    expect(find.text('Лес загадок', skipOffstage: false), findsOneWidget);
  });
}
