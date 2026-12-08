enum AgeBand { threeToFour, fiveToSix }

extension AgeBandLabel on AgeBand {
  String get label => this == AgeBand.threeToFour ? '3–4 года' : '5–6 лет';
  String get storageValue => this == AgeBand.threeToFour ? '3-4' : '5-6';
  static AgeBand fromStorage(String? value) => value == '5-6' ? AgeBand.fiveToSix : AgeBand.threeToFour;
}

class LearningActivity {
  const LearningActivity({required this.id, required this.title, required this.subject, required this.prompt, required this.options, required this.correctIndex, required this.explanation, required this.ageBand, required this.emoji});
  final String id;
  final String title;
  final String subject;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final AgeBand ageBand;
  final String emoji;
}

const learningActivities = <LearningActivity>[
  LearningActivity(id:'34-speech-1',title:'Найди звук',subject:'Речь',prompt:'Какое слово начинается со звука «М»?',options:['Мяч','Дом','Сок'],correctIndex:0,explanation:'«Мяч» начинается со звука М.',ageBand:AgeBand.threeToFour,emoji:'🗣️'),
  LearningActivity(id:'34-math-1',title:'Сосчитай',subject:'Математика',prompt:'Сколько здесь яблок? 🍎 🍎',options:['1','2','3'],correctIndex:1,explanation:'Два яблока: одно и ещё одно.',ageBand:AgeBand.threeToFour,emoji:'🔢'),
  LearningActivity(id:'34-focus-1',title:'Найди цвет',subject:'Внимание',prompt:'Какого цвета трава летом?',options:['Синяя','Зелёная','Красная'],correctIndex:1,explanation:'Летом трава обычно зелёная.',ageBand:AgeBand.threeToFour,emoji:'🎨'),
  LearningActivity(id:'34-logic-1',title:'Что дальше?',subject:'Логика',prompt:'Продолжи ряд: круг, квадрат, круг, ...',options:['Квадрат','Звезда','Круг'],correctIndex:0,explanation:'Фигуры чередуются: круг, квадрат.',ageBand:AgeBand.threeToFour,emoji:'🧩'),
  LearningActivity(id:'34-world-1',title:'Кто говорит «мяу»?',subject:'Окружающий мир',prompt:'Кто говорит «мяу»?',options:['Кошка','Корова','Утка'],correctIndex:0,explanation:'Кошка мяукает.',ageBand:AgeBand.threeToFour,emoji:'🌿'),
  LearningActivity(id:'56-speech-1',title:'Первый звук',subject:'Речь',prompt:'Какой первый звук в слове «РЫБА»?',options:['[Р]','[Б]','[А]'],correctIndex:0,explanation:'Слово «рыба» начинается со звука [Р].',ageBand:AgeBand.fiveToSix,emoji:'🗣️'),
  LearningActivity(id:'56-math-1',title:'Сложи вместе',subject:'Математика',prompt:'У Маши было 4 груши, ей дали ещё 3. Сколько стало?',options:['6','7','8'],correctIndex:1,explanation:'4 + 3 = 7.',ageBand:AgeBand.fiveToSix,emoji:'🔢'),
  LearningActivity(id:'56-focus-1',title:'Заметь отличие',subject:'Внимание',prompt:'Какое число пропущено: 2, 4, __, 8?',options:['5','6','7'],correctIndex:1,explanation:'Считаем через два: 2, 4, 6, 8.',ageBand:AgeBand.fiveToSix,emoji:'🎨'),
  LearningActivity(id:'56-logic-1',title:'Продолжи закономерность',subject:'Логика',prompt:'Красный, синий, синий, красный, синий, синий, ... Что дальше?',options:['Красный','Зелёный','Синий'],correctIndex:0,explanation:'Повторяется группа: красный, синий, синий.',ageBand:AgeBand.fiveToSix,emoji:'🧩'),
  LearningActivity(id:'56-world-1',title:'Времена года',subject:'Окружающий мир',prompt:'После зимы наступает…',options:['Осень','Весна','Лето'],correctIndex:1,explanation:'За зимой приходит весна.',ageBand:AgeBand.fiveToSix,emoji:'🌿'),
  LearningActivity(id:'56-speech-2',title:'Собери слово',subject:'Речь',prompt:'Какое слово получится из звуков М-А-М-А?',options:['Мама','Рама','Лама'],correctIndex:0,explanation:'Соединяем звуки по порядку: М-А-М-А — мама.',ageBand:AgeBand.fiveToSix,emoji:'🗣️'),
  LearningActivity(id:'56-math-2',title:'Сравни числа',subject:'Математика',prompt:'Какое число больше: 6 или 9?',options:['6','9','Одинаковые'],correctIndex:1,explanation:'Девять больше шести.',ageBand:AgeBand.fiveToSix,emoji:'🔢'),
  LearningActivity(id:'56-focus-2',title:'Посчитай предметы',subject:'Внимание',prompt:'Сколько углов у квадрата?',options:['3','4','5'],correctIndex:1,explanation:'У квадрата четыре угла.',ageBand:AgeBand.fiveToSix,emoji:'🎨'),
  LearningActivity(id:'56-logic-2',title:'Найди лишнее',subject:'Логика',prompt:'Что лишнее: яблоко, груша, морковь?',options:['Яблоко','Груша','Морковь'],correctIndex:2,explanation:'Морковь — овощ, а яблоко и груша — фрукты.',ageBand:AgeBand.fiveToSix,emoji:'🧩'),
  LearningActivity(id:'56-world-2',title:'Кому что нужно?',subject:'Окружающий мир',prompt:'Что помогает рыбе дышать под водой?',options:['Лёгкие','Жабры','Крылья'],correctIndex:1,explanation:'Рыбы дышат в воде с помощью жабр.',ageBand:AgeBand.fiveToSix,emoji:'🌿'),
];

List<LearningActivity> activitiesFor(AgeBand ageBand) => learningActivities.where((item) => item.ageBand == ageBand).toList();
