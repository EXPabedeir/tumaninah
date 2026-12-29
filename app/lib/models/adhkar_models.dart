class DhikrItem {
  final String id;
  final String textAr;
  final String textEn;
  final int targetCount;
  final String categoryId;
  final bool isCustom;

  const DhikrItem({
    required this.id,
    required this.textAr,
    required this.textEn,
    required this.targetCount,
    required this.categoryId,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'textAr': textAr,
        'textEn': textEn,
        'targetCount': targetCount,
        'categoryId': categoryId,
        'isCustom': isCustom,
      };

  factory DhikrItem.fromJson(Map<String, dynamic> json) => DhikrItem(
        id: json['id'] as String,
        textAr: json['textAr'] as String,
        textEn: (json['textEn'] as String?) ?? json['textAr'] as String,
        targetCount: json['targetCount'] as int,
        categoryId: (json['categoryId'] as String?) ?? 'custom',
        isCustom: (json['isCustom'] as bool?) ?? true,
      );
}

class AdhkarCategory {
  final String id;
  final String titleAr;
  final String titleEn;
  final String subtitleAr;
  final String subtitleEn;
  final List<DhikrItem> items;

  const AdhkarCategory({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.subtitleAr,
    required this.subtitleEn,
    required this.items,
  });
}

class DefaultAdhkarData {
  static const List<AdhkarCategory> categories = [
    AdhkarCategory(
      id: 'morning',
      titleAr: 'أذكار الصباح',
      titleEn: 'Morning Adhkar',
      subtitleAr: 'أذكار بداية اليوم • انتقال تلقائي',
      subtitleEn: 'Start your day calmly • Auto-advance',
      items: [
        DhikrItem(id: 'm1', textAr: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ', textEn: 'We have entered a new morning and with it all dominion is Allah’s', targetCount: 1, categoryId: 'morning'),
        DhikrItem(id: 'm2', textAr: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا', textEn: 'I am pleased with Allah as my Lord, Islam as my religion, and Muhammad ﷺ as my Prophet', targetCount: 3, categoryId: 'morning'),
        DhikrItem(id: 'm3', textAr: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ', textEn: 'In the Name of Allah with whose Name nothing can harm on earth or in heaven', targetCount: 3, categoryId: 'morning'),
        DhikrItem(id: 'm4', textAr: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', textEn: 'SubhanAllahi wa bihamdihi', targetCount: 33, categoryId: 'morning'),
      ],
    ),
    AdhkarCategory(
      id: 'evening',
      titleAr: 'أذكار المساء',
      titleEn: 'Evening Adhkar',
      subtitleAr: 'سكينة المساء • انتقال تلقائي',
      subtitleEn: 'Evening tranquility • Auto-advance',
      items: [
        DhikrItem(id: 'e1', textAr: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ', textEn: 'We have entered the evening and with it all dominion is Allah’s', targetCount: 1, categoryId: 'evening'),
        DhikrItem(id: 'e2', textAr: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ', textEn: 'I seek refuge in the perfect words of Allah from the evil of what He created', targetCount: 3, categoryId: 'evening'),
        DhikrItem(id: 'e3', textAr: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ', textEn: 'O Allah, send prayers and peace upon our Prophet Muhammad ﷺ', targetCount: 10, categoryId: 'evening'),
      ],
    ),
    AdhkarCategory(
      id: 'after_prayer',
      titleAr: 'أذكار بعد الصلاة',
      titleEn: 'After Prayer Tasbih',
      subtitleAr: 'تسبيح متسلسل تلقائي ٣٣–٣٣–٣٤',
      subtitleEn: 'Sequential auto-advance 33-33-34',
      items: [
        DhikrItem(id: 'p1', textAr: 'سُبْحَانَ اللَّهِ', textEn: 'SubhanAllah', targetCount: 33, categoryId: 'after_prayer'),
        DhikrItem(id: 'p2', textAr: 'الْحَمْدُ لِلَّهِ', textEn: 'Alhamdulillah', targetCount: 33, categoryId: 'after_prayer'),
        DhikrItem(id: 'p3', textAr: 'اللَّهُ أَكْبَرُ', textEn: 'Allahu Akbar', targetCount: 34, categoryId: 'after_prayer'),
      ],
    ),
    AdhkarCategory(
      id: 'kids',
      titleAr: 'أذكار البطل السهلة',
      titleEn: 'Kids Easy Adhkar',
      subtitleAr: 'أعداد خفيفة ونجوم تشجيعية (٧ مرات)',
      subtitleEn: 'Fun light counts with stars (7×)',
      items: [
        DhikrItem(id: 'k1', textAr: 'سُبْحَانَ اللَّهِ', textEn: 'SubhanAllah', targetCount: 7, categoryId: 'kids'),
        DhikrItem(id: 'k2', textAr: 'الْحَمْدُ لِلَّهِ', textEn: 'Alhamdulillah', targetCount: 7, categoryId: 'kids'),
        DhikrItem(id: 'k3', textAr: 'اللَّهُ أَكْبَرُ', textEn: 'Allahu Akbar', targetCount: 7, categoryId: 'kids'),
      ],
    ),
  ];
}
