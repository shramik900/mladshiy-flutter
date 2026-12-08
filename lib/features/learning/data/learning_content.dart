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

  // Дополнительные короткие задания для детей 3–4 лет.
  LearningActivity(id:'34-speech-2',title:'Услышь звук',subject:'Речь',prompt:'Какое слово начинается со звука «С»?',options:['Сок','Дом','Мак'],correctIndex:0,explanation:'Сок начинается со звука С.',ageBand:AgeBand.threeToFour,emoji:'🗣️'),
  LearningActivity(id:'34-speech-3',title:'Кто как говорит?',subject:'Речь',prompt:'Какое животное говорит «му»?',options:['Корова','Кошка','Собака'],correctIndex:0,explanation:'Корова мычит: му-у.',ageBand:AgeBand.threeToFour,emoji:'🗣️'),
  LearningActivity(id:'34-speech-4',title:'Найди длинное слово',subject:'Речь',prompt:'Какое слово звучит длиннее?',options:['Дом','Машина','Мяч'],correctIndex:1,explanation:'В слове «машина» больше слогов: ма-ши-на.',ageBand:AgeBand.threeToFour,emoji:'🗣️'),
  LearningActivity(id:'34-speech-5',title:'Назови предмет',subject:'Речь',prompt:'Что мы надеваем на ноги?',options:['Шапку','Носки','Перчатки'],correctIndex:1,explanation:'Носки надевают на ноги.',ageBand:AgeBand.threeToFour,emoji:'🗣️'),
  LearningActivity(id:'34-math-2',title:'Сосчитай мячики',subject:'Математика',prompt:'Сколько мячиков? ⚽ ⚽ ⚽',options:['2','3','4'],correctIndex:1,explanation:'Посчитаем: один, два, три. Всего три.',ageBand:AgeBand.threeToFour,emoji:'🔢'),
  LearningActivity(id:'34-math-3',title:'Где больше?',subject:'Математика',prompt:'Где больше предметов?',options:['🍓 🍓','🍓 🍓 🍓','Поровну'],correctIndex:1,explanation:'Три ягодки больше, чем две.',ageBand:AgeBand.threeToFour,emoji:'🔢'),
  LearningActivity(id:'34-math-4',title:'Найди один',subject:'Математика',prompt:'На какой картинке один предмет?',options:['🍐 🍐','🍐','🍐 🍐 🍐'],correctIndex:1,explanation:'На второй картинке только одна груша.',ageBand:AgeBand.threeToFour,emoji:'🔢'),
  LearningActivity(id:'34-math-5',title:'Большой и маленький',subject:'Математика',prompt:'Какой предмет самый маленький?',options:['Слон','Мышка','Лошадь'],correctIndex:1,explanation:'Мышка меньше слона и лошади.',ageBand:AgeBand.threeToFour,emoji:'🔢'),
  LearningActivity(id:'34-focus-2',title:'Найди круг',subject:'Внимание',prompt:'На что похож круг?',options:['На колесо','На окно-квадрат','На книгу'],correctIndex:0,explanation:'Колесо круглое.',ageBand:AgeBand.threeToFour,emoji:'🎨'),
  LearningActivity(id:'34-focus-3',title:'Выбери красное',subject:'Внимание',prompt:'Какой предмет обычно красный?',options:['Помидор','Огурец','Лимон'],correctIndex:0,explanation:'Спелый помидор часто красный.',ageBand:AgeBand.threeToFour,emoji:'🎨'),
  LearningActivity(id:'34-focus-4',title:'Что летает?',subject:'Внимание',prompt:'Кто умеет летать?',options:['Рыба','Птица','Кот'],correctIndex:1,explanation:'У большинства птиц есть крылья, и они летают.',ageBand:AgeBand.threeToFour,emoji:'🎨'),
  LearningActivity(id:'34-focus-5',title:'Найди пару',subject:'Внимание',prompt:'Что подходит к чашке?',options:['Блюдце','Ботинок','Мяч'],correctIndex:0,explanation:'Чашку часто ставят на блюдце.',ageBand:AgeBand.threeToFour,emoji:'🎨'),
  LearningActivity(id:'34-logic-2',title:'Продолжи узор',subject:'Логика',prompt:'Продолжи ряд: 🍎 🍐 🍎 ...',options:['🍌','🍐','🍎'],correctIndex:1,explanation:'Яблоко и груша повторяются по очереди.',ageBand:AgeBand.threeToFour,emoji:'🧩'),
  LearningActivity(id:'34-logic-3',title:'Кто живёт в воде?',subject:'Логика',prompt:'Кого поселим в аквариум?',options:['Рыбку','Кролика','Курицу'],correctIndex:0,explanation:'Рыбки живут в воде.',ageBand:AgeBand.threeToFour,emoji:'🧩'),
  LearningActivity(id:'34-logic-4',title:'Что сначала?',subject:'Логика',prompt:'Что нужно сделать сначала, чтобы съесть яблоко?',options:['Помыть яблоко','Выбросить огрызок','Почистить зубы после еды'],correctIndex:0,explanation:'Сначала яблоко нужно вымыть.',ageBand:AgeBand.threeToFour,emoji:'🧩'),
  LearningActivity(id:'34-logic-5',title:'Найди лишнее',subject:'Логика',prompt:'Что не относится к одежде?',options:['Куртка','Шапка','Тарелка'],correctIndex:2,explanation:'Тарелка — посуда, а не одежда.',ageBand:AgeBand.threeToFour,emoji:'🧩'),
  LearningActivity(id:'34-world-2',title:'Кто даёт молоко?',subject:'Окружающий мир',prompt:'Какое домашнее животное даёт молоко?',options:['Корова','Утка','Кошка'],correctIndex:0,explanation:'Люди получают молоко от коров и некоторых других животных.',ageBand:AgeBand.threeToFour,emoji:'🌿'),
  LearningActivity(id:'34-world-3',title:'Что растёт на дереве?',subject:'Окружающий мир',prompt:'Что может расти на яблоне?',options:['Яблоки','Картофель','Морковь'],correctIndex:0,explanation:'На яблоне созревают яблоки.',ageBand:AgeBand.threeToFour,emoji:'🌿'),
  LearningActivity(id:'34-world-4',title:'Когда темно?',subject:'Окружающий мир',prompt:'Когда обычно видно Луну и звёзды?',options:['Ночью','Утром в полдень','Всегда только днём'],correctIndex:0,explanation:'Луну и звёзды чаще всего наблюдают вечером и ночью.',ageBand:AgeBand.threeToFour,emoji:'🌿'),
  LearningActivity(id:'34-world-5',title:'Береги природу',subject:'Окружающий мир',prompt:'Куда нужно выбросить бумажную обёртку?',options:['В реку','В мусорную корзину','На траву'],correctIndex:1,explanation:'Мусор нужно выбрасывать в корзину, чтобы вокруг было чисто.',ageBand:AgeBand.threeToFour,emoji:'🌿'),

  // Дополнительные задания с более сложными связями для детей 5–6 лет.
  LearningActivity(id:'56-speech-3',title:'Подбери рифму',subject:'Речь',prompt:'Какое слово рифмуется со словом «КОТ»?',options:['Рот','Дом','Лес'],correctIndex:0,explanation:'«Кот» и «рот» заканчиваются одинаковым сочетанием звуков.',ageBand:AgeBand.fiveToSix,emoji:'🗣️'),
  LearningActivity(id:'56-speech-4',title:'Сколько слогов?',subject:'Речь',prompt:'Сколько слогов в слове «МА-ШИ-НА»?',options:['2','3','4'],correctIndex:1,explanation:'Ма-ши-на — три слога. Их удобно прохлопать.',ageBand:AgeBand.fiveToSix,emoji:'🗣️'),
  LearningActivity(id:'56-speech-5',title:'Найди последний звук',subject:'Речь',prompt:'Какой последний звук слышится в слове «СУП»?',options:['[С]','[У]','[П]'],correctIndex:2,explanation:'В конце слова «суп» слышится звук [П].',ageBand:AgeBand.fiveToSix,emoji:'🗣️'),
  LearningActivity(id:'56-math-3',title:'Вычти предметы',subject:'Математика',prompt:'Было 8 кубиков. 3 убрали. Сколько осталось?',options:['4','5','6'],correctIndex:1,explanation:'8 − 3 = 5. Можно отсчитать три кубика назад.',ageBand:AgeBand.fiveToSix,emoji:'🔢'),
  LearningActivity(id:'56-math-4',title:'Соседи числа',subject:'Математика',prompt:'Какое число стоит перед числом 10?',options:['8','9','11'],correctIndex:1,explanation:'Перед десятью стоит девять.',ageBand:AgeBand.fiveToSix,emoji:'🔢'),
  LearningActivity(id:'56-math-5',title:'Сравни количество',subject:'Математика',prompt:'Что больше: 5 пар носков или 8 носков?',options:['5 пар носков','8 носков','Одинаково'],correctIndex:0,explanation:'Пять пар — это десять носков. Десять больше восьми.',ageBand:AgeBand.fiveToSix,emoji:'🔢'),
  LearningActivity(id:'56-focus-3',title:'Посчитай стороны',subject:'Внимание',prompt:'Сколько сторон у треугольника?',options:['2','3','4'],correctIndex:1,explanation:'У треугольника три стороны.',ageBand:AgeBand.fiveToSix,emoji:'🎨'),
  LearningActivity(id:'56-focus-4',title:'Найди отличие',subject:'Внимание',prompt:'Какой предмет отличается от остальных?',options:['Ложка','Вилка','Сапог'],correctIndex:2,explanation:'Сапог — обувь, а ложка и вилка — столовые приборы.',ageBand:AgeBand.fiveToSix,emoji:'🎨'),
  LearningActivity(id:'56-focus-5',title:'Что изменилось?',subject:'Внимание',prompt:'Было: красный, синий, жёлтый. Стало: красный, зелёный, жёлтый. Что изменилось?',options:['Красный','Синий заменили зелёным','Жёлтый'],correctIndex:1,explanation:'На месте синего появился зелёный цвет.',ageBand:AgeBand.fiveToSix,emoji:'🎨'),
  LearningActivity(id:'56-logic-3',title:'Упорядочь события',subject:'Логика',prompt:'Что обычно делают после того, как почистили зубы перед сном?',options:['Ложатся спать','Завтракают','Идут гулять'],correctIndex:0,explanation:'Вечером после чистки зубов обычно готовятся ко сну.',ageBand:AgeBand.fiveToSix,emoji:'🧩'),
  LearningActivity(id:'56-logic-4',title:'Найди правило',subject:'Логика',prompt:'Продолжи ряд: 2, 4, 6, 8, ...',options:['9','10','12'],correctIndex:1,explanation:'Каждый раз прибавляем два: следующее число — 10.',ageBand:AgeBand.fiveToSix,emoji:'🧩'),
  LearningActivity(id:'56-logic-5',title:'Раздели по группам',subject:'Логика',prompt:'Что можно объединить в группу «транспорт»?',options:['Автобус','Яблоко','Подушка'],correctIndex:0,explanation:'Автобус перевозит людей и относится к транспорту.',ageBand:AgeBand.fiveToSix,emoji:'🧩'),
  LearningActivity(id:'56-world-3',title:'Части растения',subject:'Окружающий мир',prompt:'Что помогает растению получать воду из почвы?',options:['Корни','Цветы','Плоды'],correctIndex:0,explanation:'Корни удерживают растение и поглощают воду из почвы.',ageBand:AgeBand.fiveToSix,emoji:'🌿'),
  LearningActivity(id:'56-world-4',title:'Дом животного',subject:'Окружающий мир',prompt:'Где обычно живёт белый медведь?',options:['В жаркой пустыне','В Арктике','В тропическом лесу'],correctIndex:1,explanation:'Белые медведи приспособлены к холодной Арктике.',ageBand:AgeBand.fiveToSix,emoji:'🌿'),
  LearningActivity(id:'56-world-5',title:'Круговорот воды',subject:'Окружающий мир',prompt:'Что происходит с лужей в тёплый солнечный день?',options:['Вода постепенно испаряется','Лужа превращается в камень','Вода становится песком'],correctIndex:0,explanation:'Под действием тепла часть воды испаряется и переходит в воздух.',ageBand:AgeBand.fiveToSix,emoji:'🌿'),
];

List<LearningActivity> activitiesFor(AgeBand ageBand) => learningActivities.where((item) => item.ageBand == ageBand).toList();
