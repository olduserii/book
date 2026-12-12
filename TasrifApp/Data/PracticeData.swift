import Foundation

enum PracticeCatalog {
    static let conjugationVerbs: [ConjugationVerb] = [
        ConjugationVerb(
            id: "nasara_madi",
            title: "Здоровый (Салим)",
            arabicTitle: "نَصَرَ (المَاضِي)",
            category: "Здравый • Урок 5",
            tenseLabel: "Прошедшее время — 14 форм",
            rows: [
                ConjugationRow(id: 1, person: "3 л. муж. ед. (он)", arabicForm: "نَصَرَ", template: "فَعَلَ", note: "основа"),
                ConjugationRow(id: 2, person: "3 л. муж. дв. (они двое)", arabicForm: "نَصَرَا", template: "فَعَلَا", note: "+ ا"),
                ConjugationRow(id: 3, person: "3 л. муж. мн. (они)", arabicForm: "نَصَرُوا", template: "فَعَلُوا", note: "+ وا"),
                ConjugationRow(id: 4, person: "3 л. жен. ед. (она)", arabicForm: "نَصَرَتْ", template: "فَعَلَتْ", note: "+ تْ"),
                ConjugationRow(id: 5, person: "3 л. жен. дв. (они две)", arabicForm: "نَصَرَتَا", template: "فَعَلَتَا", note: "+ تَا"),
                ConjugationRow(id: 6, person: "3 л. жен. мн. (они жен.)", arabicForm: "نَصَرْنَ", template: "فَعَلْنَ", note: "+ نَ"),
                ConjugationRow(id: 7, person: "2 л. муж. ед. (ты м.)", arabicForm: "نَصَرْتَ", template: "فَعَلْتَ", note: "+ تَ"),
                ConjugationRow(id: 8, person: "2 л. муж. дв. (вы двое)", arabicForm: "نَصَرْتُمَا", template: "فَعَلْتُمَا", note: "+ تُمَا"),
                ConjugationRow(id: 9, person: "2 л. муж. мн. (вы м.)", arabicForm: "نَصَرْتُمْ", template: "فَعَلْتُمْ", note: "+ تُمْ"),
                ConjugationRow(id: 10, person: "2 л. жен. ед. (ты ж.)", arabicForm: "نَصَرْتِ", template: "فَعَلْتِ", note: "+ تِ"),
                ConjugationRow(id: 11, person: "2 л. жен. дв. (вы две)", arabicForm: "نَصَرْتُمَا", template: "فَعَلْتُمَا", note: "+ تُمَا"),
                ConjugationRow(id: 12, person: "2 л. жен. мн. (вы ж.)", arabicForm: "نَصَرْتُنَّ", template: "فَعَلْتُنَّ", note: "+ تُنَّ"),
                ConjugationRow(id: 13, person: "1 л. ед. (я)", arabicForm: "نَصَرْتُ", template: "فَعَلْتُ", note: "+ تُ"),
                ConjugationRow(id: 14, person: "1 л. мн. (мы)", arabicForm: "نَصَرْنَا", template: "فَعَلْنَا", note: "+ نَا")
            ]
        ),
        ConjugationVerb(
            id: "madda_madi",
            title: "Удвоенный (Муда‘аф)",
            arabicTitle: "مَدَّ (إِدْغَامٌ)",
            category: "Муда‘аф • Урок 16",
            tenseLabel: "Обязательный (1–5) и Запрещённый (6–14) идгам",
            rows: [
                ConjugationRow(id: 1, person: "3 л. муж. ед.", arabicForm: "مَدَّ", template: "فَعَلَ", note: "идгам обязат."),
                ConjugationRow(id: 2, person: "3 л. муж. дв.", arabicForm: "مَدَّا", template: "فَعَلَا", note: "идгам обязат."),
                ConjugationRow(id: 3, person: "3 л. муж. мн.", arabicForm: "مَدُّوا", template: "فَعَلُوا", note: "идгам обязат."),
                ConjugationRow(id: 4, person: "3 л. жен. ед.", arabicForm: "مَدَّتْ", template: "فَعَلَتْ", note: "идгам обязат."),
                ConjugationRow(id: 5, person: "3 л. жен. дв.", arabicForm: "مَدَّتَا", template: "فَعَلَتَا", note: "идгам обязат."),
                ConjugationRow(id: 6, person: "3 л. жен. мн.", arabicForm: "مَدَدْنَ", template: "فَعَلْنَ", note: "идгам запрещён!"),
                ConjugationRow(id: 7, person: "2 л. муж. ед.", arabicForm: "مَدَدْتَ", template: "فَعَلْتَ", note: "раскрыто"),
                ConjugationRow(id: 8, person: "2 л. муж. дв.", arabicForm: "مَدَدْتُمَا", template: "فَعَلْتُمَا", note: "раскрыто"),
                ConjugationRow(id: 9, person: "2 л. муж. мн.", arabicForm: "مَدَدْتُمْ", template: "فَعَلْتُمْ", note: "раскрыто"),
                ConjugationRow(id: 10, person: "2 л. жен. ед.", arabicForm: "مَدَدْتِ", template: "فَعَلْتِ", note: "раскрыто"),
                ConjugationRow(id: 11, person: "2 л. жен. дв.", arabicForm: "مَدَدْتُمَا", template: "فَعَلْتُمَا", note: "раскрыто"),
                ConjugationRow(id: 12, person: "2 л. жен. мн.", arabicForm: "مَدَدْتُنَّ", template: "فَعَلْتُنَّ", note: "раскрыто"),
                ConjugationRow(id: 13, person: "1 л. ед.", arabicForm: "مَدَدْتُ", template: "فَعَلْتُ", note: "раскрыто"),
                ConjugationRow(id: 14, person: "1 л. мн.", arabicForm: "مَدَدْنَا", template: "فَعَلْنَا", note: "раскрыто")
            ]
        ),
        ConjugationVerb(
            id: "sana_madi",
            title: "Аджваф с و (صَانَ)",
            arabicTitle: "صَانَ (أَجْوَفُ وَاوِيٌّ)",
            category: "2-й му‘талль • Урок 19",
            tenseLabel: "С 6-й формы переход на дамму (فَعُلَ)",
            rows: [
                ConjugationRow(id: 1, person: "3 л. муж. ед.", arabicForm: "صَانَ", template: "صَوَنَ", note: "алиф сохр."),
                ConjugationRow(id: 2, person: "3 л. муж. дв.", arabicForm: "صَانَا", template: "صَوَنَا", note: "алиф сохр."),
                ConjugationRow(id: 3, person: "3 л. муж. мн.", arabicForm: "صَانُوا", template: "صَوَنُوا", note: "алиф сохр."),
                ConjugationRow(id: 4, person: "3 л. жен. ед.", arabicForm: "صَانَتْ", template: "صَوَنَتْ", note: "алиф сохр."),
                ConjugationRow(id: 5, person: "3 л. жен. дв.", arabicForm: "صَانَتَا", template: "صَوَنَتَا", note: "алиф сохр."),
                ConjugationRow(id: 6, person: "3 л. жен. мн.", arabicForm: "صُنَّ", template: "صَوُنَّ", note: "сброс + дамма"),
                ConjugationRow(id: 7, person: "2 л. муж. ед.", arabicForm: "صُنْتَ", template: "صَوُنْتَ", note: "дамма → و"),
                ConjugationRow(id: 8, person: "2 л. муж. дв.", arabicForm: "صُنْتُمَا", template: "صَوُنْتُمَا", note: "дамма → و"),
                ConjugationRow(id: 9, person: "2 л. муж. мн.", arabicForm: "صُنْتُمْ", template: "صَوُنْتُمْ", note: "дамма → و"),
                ConjugationRow(id: 10, person: "2 л. жен. ед.", arabicForm: "صُنْتِ", template: "صَوُنْتِ", note: "дамма → و"),
                ConjugationRow(id: 11, person: "2 л. жен. дв.", arabicForm: "صُنْتُمَا", template: "صَوُنْتُمَا", note: "дамма → و"),
                ConjugationRow(id: 12, person: "2 л. жен. мн.", arabicForm: "صُنْتُنَّ", template: "صَوُنْتُنَّ", note: "дамма → و"),
                ConjugationRow(id: 13, person: "1 л. ед.", arabicForm: "صُنْتُ", template: "صَوُنْتُ", note: "3 буквы!"),
                ConjugationRow(id: 14, person: "1 л. мн.", arabicForm: "صُنَّا", template: "صَوُنَّا", note: "дамма → و")
            ]
        ),
        ConjugationVerb(
            id: "baa_madi",
            title: "Аджваф с ي (بَاعَ)",
            arabicTitle: "بَاعَ (أَجْوَفُ يَائِيٌّ)",
            category: "2-й му‘талль • Урок 19",
            tenseLabel: "С 6-й формы переход на касру (فَعِلَ)",
            rows: [
                ConjugationRow(id: 1, person: "3 л. муж. ед.", arabicForm: "بَاعَ", template: "بَيَعَ", note: "алиф сохр."),
                ConjugationRow(id: 2, person: "3 л. муж. дв.", arabicForm: "بَاعَا", template: "بَيَعَا", note: "алиф сохр."),
                ConjugationRow(id: 3, person: "3 л. муж. мн.", arabicForm: "بَاعُوا", template: "بَيَعُوا", note: "алиф сохр."),
                ConjugationRow(id: 4, person: "3 л. жен. ед.", arabicForm: "بَاعَتْ", template: "بَيَعَتْ", note: "алиф сохр."),
                ConjugationRow(id: 5, person: "3 л. жен. дв.", arabicForm: "بَاعَتَا", template: "بَيَعَتَا", note: "алиф сохр."),
                ConjugationRow(id: 6, person: "3 л. жен. мн.", arabicForm: "بِعْنَ", template: "بَيِعْنَ", note: "сброс + касра"),
                ConjugationRow(id: 7, person: "2 л. муж. ед.", arabicForm: "بِعْتَ", template: "بَيِعْتَ", note: "касра → ي"),
                ConjugationRow(id: 8, person: "2 л. муж. дв.", arabicForm: "بِعْتُمَا", template: "بَيِعْتُمَا", note: "касра → ي"),
                ConjugationRow(id: 9, person: "2 л. муж. мн.", arabicForm: "بِعْتُمْ", template: "بَيِعْتُمْ", note: "касра → ي"),
                ConjugationRow(id: 10, person: "2 л. жен. ед.", arabicForm: "بِعْتِ", template: "بَيِعْتِ", note: "касра → ي"),
                ConjugationRow(id: 11, person: "2 л. жен. дв.", arabicForm: "بِعْتُمَا", template: "بَيِعْتُمَا", note: "касра → ي"),
                ConjugationRow(id: 12, person: "2 л. жен. мн.", arabicForm: "بِعْتُنَّ", template: "بَيِعْتُنَّ", note: "касра → ي"),
                ConjugationRow(id: 13, person: "1 л. ед.", arabicForm: "بِعْتُ", template: "بَيِعْتُ", note: "3 буквы!"),
                ConjugationRow(id: 14, person: "1 л. мн.", arabicForm: "بِعْنَا", template: "بَيِعْنَا", note: "касра → ي")
            ]
        ),
        ConjugationVerb(
            id: "ghaza_madi",
            title: "Накис с و (غَزَا)",
            arabicTitle: "غَزَا (نَاقِصٌ)",
            category: "3-й му‘талль • Урок 23",
            tenseLabel: "Сброс лям-филь в формах 3, 4 и 5",
            rows: [
                ConjugationRow(id: 1, person: "3 л. муж. ед.", arabicForm: "غَزَا", template: "غَزَوَ", note: "و → ا"),
                ConjugationRow(id: 2, person: "3 л. муж. дв.", arabicForm: "غَزَوَا", template: "فَعَلَا", note: "و сохр."),
                ConjugationRow(id: 3, person: "3 л. муж. мн.", arabicForm: "غَزَوْا", template: "غَزَوُوا", note: "сброс лям!"),
                ConjugationRow(id: 4, person: "3 л. жен. ед.", arabicForm: "غَزَتْ", template: "غَزَوَتْ", note: "сброс лям!"),
                ConjugationRow(id: 5, person: "3 л. жен. дв.", arabicForm: "غَزَتَا", template: "غَزَوَتَا", note: "сброс лям!"),
                ConjugationRow(id: 6, person: "3 л. жен. мн.", arabicForm: "غَزَوْنَ", template: "فَعَلْنَ", note: "و сохр."),
                ConjugationRow(id: 7, person: "2 л. муж. ед.", arabicForm: "غَزَوْتَ", template: "فَعَلْتَ", note: "как здоровый"),
                ConjugationRow(id: 8, person: "2 л. муж. дв.", arabicForm: "غَزَوْتُمَا", template: "فَعَلْتُمَا", note: "как здоровый"),
                ConjugationRow(id: 9, person: "2 л. муж. мн.", arabicForm: "غَزَوْتُمْ", template: "فَعَلْتُمْ", note: "как здоровый"),
                ConjugationRow(id: 10, person: "2 л. жен. ед.", arabicForm: "غَزَوْتِ", template: "فَعَلْتِ", note: "как здоровый"),
                ConjugationRow(id: 11, person: "2 л. жен. дв.", arabicForm: "غَزَوْتُمَا", template: "فَعَلْتُمَا", note: "как здоровый"),
                ConjugationRow(id: 12, person: "2 л. жен. мн.", arabicForm: "غَزَوْتُنَّ", template: "فَعَلْتُنَّ", note: "как здоровый"),
                ConjugationRow(id: 13, person: "1 л. ед.", arabicForm: "غَزَوْتُ", template: "فَعَلْتُ", note: "4 буквы!"),
                ConjugationRow(id: 14, person: "1 л. мн.", arabicForm: "غَزَوْنَا", template: "فَعَلْنَا", note: "как здоровый")
            ]
        ),
        ConjugationVerb(
            id: "yara_mudari",
            title: "Махмуз + Накис (يَرَى)",
            arabicTitle: "يَرَى (مُضَارِعُ رَأَى)",
            category: "Махмуз • Урок 32",
            tenseLabel: "Хамза сброшена во всех 14 формах",
            rows: [
                ConjugationRow(id: 1, person: "3 л. муж. ед.", arabicForm: "يَرَى", template: "يَفَلُ", note: "из يَرْأَيُ"),
                ConjugationRow(id: 2, person: "3 л. муж. дв.", arabicForm: "يَرَيَانِ", template: "يَفَلَانِ", note: "ي сохр."),
                ConjugationRow(id: 3, person: "3 л. муж. мн.", arabicForm: "يَرَوْنَ", template: "يَفَوْنَ", note: "сброс лям"),
                ConjugationRow(id: 4, person: "3 л. жен. ед.", arabicForm: "تَرَى", template: "تَفَلُ", note: "хамза сброш."),
                ConjugationRow(id: 5, person: "3 л. жен. дв.", arabicForm: "تَرَيَانِ", template: "تَفَلَانِ", note: "ي сохр."),
                ConjugationRow(id: 6, person: "3 л. жен. мн.", arabicForm: "يَرَيْنَ", template: "يَفَلْنَ", note: "ي коренная"),
                ConjugationRow(id: 7, person: "2 л. муж. ед.", arabicForm: "تَرَى", template: "تَفَلُ", note: "хамза сброш."),
                ConjugationRow(id: 8, person: "2 л. муж. дв.", arabicForm: "تَرَيَانِ", template: "تَفَلَانِ", note: "ي сохр."),
                ConjugationRow(id: 9, person: "2 л. муж. мн.", arabicForm: "تَرَوْنَ", template: "تَفَوْنَ", note: "сброс лям"),
                ConjugationRow(id: 10, person: "2 л. жен. ед.", arabicForm: "تَرَيْنَ", template: "تَفْعَيْنَ", note: "совп. с №12!"),
                ConjugationRow(id: 11, person: "2 л. жен. дв.", arabicForm: "تَرَيَانِ", template: "تَفَلَانِ", note: "ي сохр."),
                ConjugationRow(id: 12, person: "2 л. жен. мн.", arabicForm: "تَرَيْنَ", template: "تَفْعَلْنَ", note: "ي коренная"),
                ConjugationRow(id: 13, person: "1 л. ед.", arabicForm: "أَرَى", template: "أَفَلُ", note: "я вижу"),
                ConjugationRow(id: 14, person: "1 л. мн.", arabicForm: "نَرَى", template: "نَفَلُ", note: "мы видим")
            ]
        )
    ]

    static let flashcards: [Flashcard] = [
        Flashcard(id: "fc1", category: "Основы", frontArabic: "حُرُوفُ الْحَلْقِ (6)", frontHint: "Гортанные буквы для породы فَعَلَ — يَفْعَلُ", backRussian: "ء، هـ، ع، ح، غ، خ — если одна из них стоит на ع или ل, возможна порода فَعَلَ — يَفْعَلُ.", example: "سَأَلَ يَسْأَلُ، مَنَعَ يَمْنَعُ (искл.: أَبَى يَأْبَى)"),
        Flashcard(id: "fc2", category: "Основы", frontArabic: "أَنَيْتَ", frontHint: "4 буквы мудари‘", backRussian: "أ (1 место), ن (1 место), ي (4 места), ت (8 мест) — всего 14 форм.", example: "أَنْصُرُ / نَنْصُرُ / يَنْصُرُ / تَنْصُرُ"),
        Flashcard(id: "fc3", category: "Залоги", frontArabic: "يُدَحْرِجُ / يُكْرِمُ / يُقَاتِلُ / يُفَرِّحُ", frontHint: "4 породы с даммой в действительном залоге", backRussian: "Глаголы из 4 букв в мады имеют дамму на букве мудари‘ в действ. залоге, но касру перед концом.", example: "Действ.: يُكْرِمُ ≠ Страд.: يُكْرَمُ"),
        Flashcard(id: "fc4", category: "Фонетика", frontArabic: "اِفْتَعَلَ ← ط / د", frontHint: "Замены ت в породе اِفْتَعَلَ", backRussian: "После ص، ض، ط، ظ буква ت → ط (اِصْطَلَحَ). После د، ذ، ز буква ت → د (اِزْدَجَرَ).", example: "اِصْتَلَحَ ← اِصْطَلَحَ | اِدْتَرَأَ ← اِدَّرَأَ"),
        Flashcard(id: "fc5", category: "Причастия", frontArabic: "مَمْرُورٌ بِهِ / بِهَا / بِهِمْ", frontHint: "Исм аль-маф‘уль от непереходного глагола", backRussian: "Основа مَمْرُورٌ не меняется никогда; склоняется только слитное местоимение на предлоге.", example: "مَمْرُورٌ بِهِنَّ (нельзя: مَمْرُورَاتٌ)"),
        Flashcard(id: "fc6", category: "Муда‘аф", frontArabic: "مُدَّ / مُدُّ / مُدِّ / اُمْدُدْ", frontHint: "Допустимый идгам в джазме и амре", backRussian: "При касре и фатхе на ع — 3 варианта; при дамме на ع — 4 варианта.", example: "فِرَّ/فِرِّ/اِفْرِرْ (3) | مُدَّ/مُدُّ/مُدِّ/اُمْدُدْ (4)"),
        Flashcard(id: "fc7", category: "Мисаль", frontArabic: "يَطَأُ، يَسَعُ، يَضَعُ، يَدَعُ، يَذَرُ", frontHint: "5 исключений يَفْعَلُ со сброшенной و", backRussian: "Первые 4 были на يَفْعِلُ (фатха из-за гортанной), а يَذَرُ уподоблен يَدَعُ по смыслу.", example: "У يَدَعُ и يَذَرُ нет мады (заменяют на تَرَكَ)"),
        Flashcard(id: "fc8", category: "Аджваф", frontArabic: "أَجَابَ، اِسْتَقَامَ، اِنْقَادَ، اِخْتَارَ", frontHint: "4 изменяемые добавленные породы Аджвафа", backRussian: "Только в أَفْعَلَ، اِسْتَفْعَلَ، اِنْفَعَلَ، اِفْتَعَلَ идёт и‘лаль. Остальные породы (زَيَّنَ، سَايَرَ) здоровые.", example: "أَجِبْ / اِسْتَقِمْ / اِنْقَدْ / اِخْتَرْ"),
        Flashcard(id: "fc9", category: "Аджваф", frontArabic: "مَصُونٌ / مَبِيعٌ / مَبْيُوعٌ", frontHint: "Спор Сибавейхи, Ахфаша и Бану Тамим", backRussian: "Сибавейхи: удалена و модели مَفْعُولٌ. Ахфаш: удалён коренной ع. Бану Тамим сохраняют ي → مَبْيُوعٌ.", example: "مَصْوُونٌ ← مَصُونٌ | مَبْيُوعٌ ← مَبِيعٌ"),
        Flashcard(id: "fc10", category: "Накис", frontArabic: "و + ي (первая с сукуном)", frontHint: "Золотое правило урока 27", backRussian: "و всегда меняется на ي + идгам в يّ + дамма перед ними меняется на касру.", example: "مَرْمُويٌ ← مَرْمِيٌّ | صَبِيوٌ ← صَبِيٌّ"),
        Flashcard(id: "fc11", category: "Ляфиф", frontArabic: "قِ ← قِهْ | رَ ← رَهْ", frontHint: "Однобуквенный амр при остановке", backRussian: "При остановке (الْوَقْف) на слове из одной огласованной буквы обязательно добавляется هـ.", example: "وَقَى ← قِهْ | رَأَى ← رَهْ"),
        Flashcard(id: "fc12", category: "Махмуз", frontArabic: "كُلْ / خُذْ / مُرْ", frontHint: "3 исключения со сбросом обеих хамз", backRussian: "Сброшены из-за частого употребления (основы: أُؤْكُلْ، أُؤْخُذْ، أُؤْمُرْ). В связной речи: وَأْمُرْ أَهْلَكَ.", example: "وَأْمُرْ أَهْلَكَ بِالصَّلَاةِ"),
        Flashcard(id: "fc13", category: "Имена", frontArabic: "مَسْجِدٌ، مَشْرِقٌ، مَغْرِبٌ... (11)", frontHint: "11 исключений имени места/времени", backRussian: "Пришли по модели مَفْعِلٌ вместо مَفْعَلٌ; во всех 11 словах учёные разрешили и фатху.", example: "مَطْلِعٌ، مَجْزِرٌ، مَرْفِقٌ، مَفْرِقٌ، مَسْكِنٌ، مَنْسِكٌ، مَنْبِتٌ، مَسْقِطٌ"),
        Flashcard(id: "fc14", category: "Имена", frontArabic: "مُدْهُنٌ، مُسْعُطٌ، مُدُقٌّ، مُنْخُلٌ، مُكْحُلَةٌ، مُحْرُضَةٌ", frontHint: "6 исключений اِسْمُ الْآلَةِ с двумя даммами", backRussian: "Вопреки обычной касре на مِـ пришли на مُفْعُلٌ / مُفْعُلَةٌ. По правилу также есть مِدَقٌّ / مِدَقَّةٌ.", example: "Стандарт: مِحْلَبٌ، مِكْسَحَةٌ، مِفْتَاحٌ"),
        Flashcard(id: "fc15", category: "Масдар", frontArabic: "فَعْلَةٌ ≠ فِعْلَةٌ", frontHint: "Имя однократности vs имя вида", backRussian: "Фатха (فَعْلَةٌ) = 1 раз (ضَرْبَةً). Касра (فِعْلَةٌ) = манера/вид (الْجِلْسَةِ). Если ة уже есть → + وَاحِدَةً.", example: "رَحْمَةً وَاحِدَةً | حَسَنُ الطِّعْمَةِ")
    ]
}
