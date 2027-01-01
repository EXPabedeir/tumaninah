class DhikrItem {
  final String id;
  final String textAr;
  final String textEn;
  final int targetCount;
  final String categoryId;
  final bool isCustom;
  final String? titleAr;
  final String? titleEn;
  final String? noteAr;
  final String? noteEn;

  const DhikrItem({
    required this.id,
    required this.textAr,
    required this.textEn,
    required this.targetCount,
    required this.categoryId,
    this.isCustom = false,
    this.titleAr,
    this.titleEn,
    this.noteAr,
    this.noteEn,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'textAr': textAr,
        'textEn': textEn,
        'targetCount': targetCount,
        'categoryId': categoryId,
        'isCustom': isCustom,
        if (titleAr != null) 'titleAr': titleAr,
        if (titleEn != null) 'titleEn': titleEn,
        if (noteAr != null) 'noteAr': noteAr,
        if (noteEn != null) 'noteEn': noteEn,
      };

  factory DhikrItem.fromJson(Map<String, dynamic> json) => DhikrItem(
        id: json['id'] as String,
        textAr: json['textAr'] as String,
        textEn: (json['textEn'] as String?) ?? json['textAr'] as String,
        targetCount: json['targetCount'] as int,
        categoryId: (json['categoryId'] as String?) ?? 'custom',
        isCustom: (json['isCustom'] as bool?) ?? true,
        titleAr: json['titleAr'] as String?,
        titleEn: json['titleEn'] as String?,
        noteAr: json['noteAr'] as String?,
        noteEn: json['noteEn'] as String?,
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
  static const String _ayatKursiAr =
      'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ';
  static const String _ayatKursiEn =
      'Allah — there is no deity except Him, the Ever-Living, the Sustainer of all existence. Neither drowsiness overtakes Him nor sleep... (Ayat al-Kursi, 2:255)';

  static const String _ikhlasAr =
      'قُلْ هُوَ اللَّهُ أَحَدٌ ﴿١﴾ اللَّهُ الصَّمَدُ ﴿٢﴾ لَمْ يَلِدْ وَلَمْ يُولَدْ ﴿٣﴾ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ ﴿٤﴾';
  static const String _ikhlasEn = 'Say: He is Allah, the One. Allah, the Eternal Refuge. He neither begets nor is born, nor is there to Him any equivalent. (Surah Al-Ikhlas)';

  static const String _falaqAr =
      'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ﴿١﴾ مِن شَرِّ مَا خَلَقَ ﴿٢﴾ وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ ﴿٣﴾ وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ﴿٤﴾ وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ ﴿٥﴾';
  static const String _falaqEn = 'Say: I seek refuge in the Lord of daybreak, from the evil of that which He created... (Surah Al-Falaq)';

  static const String _nasAr =
      'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ﴿١﴾ مَلِكِ النَّاسِ ﴿٢﴾ إِلَٰهِ النَّاسِ ﴿٣﴾ مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ﴿٤﴾ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ﴿٥﴾ مِنَ الْجِنَّةِ وَالنَّاسِ ﴿٦﴾';
  static const String _nasEn = 'Say: I seek refuge in the Lord of mankind, the Sovereign of mankind, the God of mankind... (Surah An-Nas)';

  static const List<AdhkarCategory> categories = [
    // =========================================================================
    // 1. أذكار بعد الصلاة المفروضة الكاملة (تفاعلية)
    // =========================================================================
    AdhkarCategory(
      id: 'after_prayer',
      titleAr: 'أذكار بعد الصلاة',
      titleEn: 'After Prayer Adhkar',
      subtitleAr: 'الأذكار الكاملة بعد الصلاة المفروضة • تفاعلية',
      subtitleEn: 'Complete authentic after-prayer Adhkar',
      items: [
        DhikrItem(
          id: 'p1',
          titleAr: 'الاستغفار ثلاثاً',
          titleEn: 'Seeking Forgiveness (3×)',
          textAr: 'أَسْتَغْفِرُ اللَّهَ',
          textEn: 'I seek the forgiveness of Allah',
          targetCount: 3,
          categoryId: 'after_prayer',
          noteAr: 'رواه مسلم',
          noteEn: 'Sahih Muslim',
        ),
        DhikrItem(
          id: 'p2',
          titleAr: 'دعاء السلام',
          titleEn: 'Supplication of Peace',
          textAr: 'اللَّهُمَّ أَنْتَ السَّلَامُ، وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
          textEn: 'O Allah, You are Peace and from You comes peace. Blessed are You, O Possessor of majesty and honor.',
          targetCount: 1,
          categoryId: 'after_prayer',
          noteAr: 'رواه مسلم',
          noteEn: 'Sahih Muslim',
        ),
        DhikrItem(
          id: 'p3',
          titleAr: 'التهليل والدعاء',
          titleEn: 'Tahlil & Supplication',
          textAr: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ',
          textEn: 'None has the right to be worshipped but Allah alone, with no partner... O Allah, none can withhold what You give, nor give what You withhold.',
          targetCount: 1,
          categoryId: 'after_prayer',
          noteAr: 'متفق عليه',
          noteEn: 'Agreed upon (Bukhari & Muslim)',
        ),
        DhikrItem(
          id: 'p4',
          titleAr: 'التوحيد والثناء الحسن',
          titleEn: 'Praise & Devotion',
          textAr: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ، وَلَا نَعْبُدُ إِلَّا إِيَّاهُ، لَهُ النِّعْمَةُ وَلَهُ الْفَضْلُ وَلَهُ الثَّنَاءُ الْحَسَنُ، لَا إِلَٰهَ إِلَّا اللَّهُ مُخْلِصِينَ لَهُ الدِّينَ وَلَوْ كَرِهَ الْكَافِرُونَ',
          textEn: 'None has the right to be worshipped except Allah alone... There is no power nor might except through Allah. To Him belong grace, bounty, and best praise.',
          targetCount: 1,
          categoryId: 'after_prayer',
          noteAr: 'رواه مسلم',
          noteEn: 'Sahih Muslim',
        ),
        DhikrItem(
          id: 'p5',
          titleAr: 'التسبيح (٣٣)',
          titleEn: 'SubhanAllah (33×)',
          textAr: 'سُبْحَانَ اللَّهِ',
          textEn: 'Glory be to Allah (SubhanAllah)',
          targetCount: 33,
          categoryId: 'after_prayer',
          noteAr: 'رواه مسلم',
          noteEn: 'Sahih Muslim',
        ),
        DhikrItem(
          id: 'p6',
          titleAr: 'التحميد (٣٣)',
          titleEn: 'Alhamdulillah (33×)',
          textAr: 'الْحَمْدُ لِلَّهِ',
          textEn: 'All praise is due to Allah (Alhamdulillah)',
          targetCount: 33,
          categoryId: 'after_prayer',
          noteAr: 'رواه مسلم',
          noteEn: 'Sahih Muslim',
        ),
        DhikrItem(
          id: 'p7',
          titleAr: 'التكبير (٣٣)',
          titleEn: 'Allahu Akbar (33×)',
          textAr: 'اللَّهُ أَكْبَرُ',
          textEn: 'Allah is the Greatest (Allahu Akbar)',
          targetCount: 33,
          categoryId: 'after_prayer',
          noteAr: 'رواه مسلم',
          noteEn: 'Sahih Muslim',
        ),
        DhikrItem(
          id: 'p8',
          titleAr: 'تمام المئة',
          titleEn: 'Completing the Hundred',
          textAr: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
          textEn: 'None has the right to be worshipped but Allah alone, with no partner; His is the dominion and His is the praise, and He is over all things Omnipotent.',
          targetCount: 1,
          categoryId: 'after_prayer',
          noteAr: 'غُفرت خطاياه وإن كانت مثل زبد البحر • رواه مسلم',
          noteEn: 'Sahih Muslim',
        ),
        DhikrItem(
          id: 'p9',
          titleAr: 'سورة الإخلاص',
          titleEn: 'Surah Al-Ikhlas',
          textAr: _ikhlasAr,
          textEn: _ikhlasEn,
          targetCount: 1,
          categoryId: 'after_prayer',
          noteAr: 'مرة بعد كل صلاة (و٣ مرات بعد الفجر والمغرب)',
          noteEn: '1× after each prayer (3× after Fajr & Maghrib)',
        ),
        DhikrItem(
          id: 'p10',
          titleAr: 'سورة الفلق',
          titleEn: 'Surah Al-Falaq',
          textAr: _falaqAr,
          textEn: _falaqEn,
          targetCount: 1,
          categoryId: 'after_prayer',
          noteAr: 'مرة بعد كل صلاة (و٣ مرات بعد الفجر والمغرب)',
          noteEn: '1× after each prayer (3× after Fajr & Maghrib)',
        ),
        DhikrItem(
          id: 'p11',
          titleAr: 'سورة الناس',
          titleEn: 'Surah An-Nas',
          textAr: _nasAr,
          textEn: _nasEn,
          targetCount: 1,
          categoryId: 'after_prayer',
          noteAr: 'مرة بعد كل صلاة (و٣ مرات بعد الفجر والمغرب)',
          noteEn: '1× after each prayer (3× after Fajr & Maghrib)',
        ),
        DhikrItem(
          id: 'p12',
          titleAr: 'آية الكرسي',
          titleEn: 'Ayat al-Kursi',
          textAr: _ayatKursiAr,
          textEn: _ayatKursiEn,
          targetCount: 1,
          categoryId: 'after_prayer',
          noteAr: 'لم يمنعه من دخول الجنة إلا أن يموت • رواه النسائي',
          noteEn: 'An-Nasa’i (Sahih)',
        ),
        DhikrItem(
          id: 'p13',
          titleAr: 'ذكر بعد المغرب والصبح',
          titleEn: 'After Maghrib & Fajr (10×)',
          textAr: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، يُحْيِي وَيُمِيتُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
          textEn: 'None has the right to be worshipped but Allah alone... He gives life and causes death, and He is over all things Omnipotent.',
          targetCount: 10,
          categoryId: 'after_prayer',
          noteAr: '١٠ مرات بعد صلاة المغرب والصبح • رواه الترمذي وأحمد',
          noteEn: '10× after Maghrib & Fajr • At-Tirmidhi & Ahmad',
        ),
      ],
    ),

    // =========================================================================
    // 2. أذكار الصباح الكاملة من الكتاب والسنة
    // =========================================================================
    AdhkarCategory(
      id: 'morning',
      titleAr: 'أذكار الصباح',
      titleEn: 'Morning Adhkar',
      subtitleAr: 'أذكار الصباح الكاملة من الكتاب والسنة',
      subtitleEn: 'Complete Morning Adhkar from Quran & Sunnah',
      items: [
        DhikrItem(id: 'm1', titleAr: 'آية الكرسي', titleEn: 'Ayat al-Kursi', textAr: _ayatKursiAr, textEn: _ayatKursiEn, targetCount: 1, categoryId: 'morning', noteAr: 'من قرأها حين يصبح أُجير من الجن حتى يمسي'),
        DhikrItem(id: 'm2', titleAr: 'سورة الإخلاص', titleEn: 'Surah Al-Ikhlas', textAr: _ikhlasAr, textEn: _ikhlasEn, targetCount: 3, categoryId: 'morning', noteAr: 'ثلاث مرات • تكفيك من كل شيء'),
        DhikrItem(id: 'm3', titleAr: 'سورة الفلق', titleEn: 'Surah Al-Falaq', textAr: _falaqAr, textEn: _falaqEn, targetCount: 3, categoryId: 'morning', noteAr: 'ثلاث مرات • تكفيك من كل شيء'),
        DhikrItem(id: 'm4', titleAr: 'سورة الناس', titleEn: 'Surah An-Nas', textAr: _nasAr, textEn: _nasEn, targetCount: 3, categoryId: 'morning', noteAr: 'ثلاث مرات • تكفيك من كل شيء'),
        DhikrItem(
          id: 'm5',
          titleAr: 'سيد الاستغفار',
          titleEn: 'Master Supplication of Forgiveness',
          textAr: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
          textEn: 'O Allah, You are my Lord, none has the right to be worshipped except You. You created me and I am Your servant...',
          targetCount: 1,
          categoryId: 'morning',
          noteAr: 'من قالها موقناً بها حين يصبح فمات من يومه دخل الجنة',
        ),
        DhikrItem(
          id: 'm6',
          textAr: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَٰذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَٰذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ',
          textEn: 'We have reached the morning and at this very time unto Allah belongs all sovereignty...',
          targetCount: 1,
          categoryId: 'morning',
        ),
        DhikrItem(
          id: 'm7',
          textAr: 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ',
          textEn: 'O Allah, by Your leave we have reached the morning and by Your leave we have reached the evening, by Your leave we live and die and unto You is our resurrection.',
          targetCount: 1,
          categoryId: 'morning',
        ),
        DhikrItem(
          id: 'm8',
          textAr: 'اللَّهُمَّ مَا أَصْبَحَ بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ',
          textEn: 'O Allah, what blessing I or any of Your creation have risen upon is from You alone, without partner; so for You is all praise and unto You all thanks.',
          targetCount: 1,
          categoryId: 'morning',
          noteAr: 'من قالها حين يصبح فقد أدى شكر يومه',
        ),
        DhikrItem(
          id: 'm9',
          textAr: 'اللَّهُمَّ إِنِّي أَصْبَحْتُ أُشْهِدُكَ، وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ، وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَٰهَ إِلَّا أَنْتَ وَحْدَكَ لَا شَرِيكَ لَكَ، وَأَنَّ مُحَمَّدًا عَبْدُكَ وَرَسُولُكَ',
          textEn: 'O Allah, verily I have reached the morning and call on You, the bearers of Your throne, Your angels, and all of Your creation to witness that You are Allah...',
          targetCount: 4,
          categoryId: 'morning',
          noteAr: 'أربع مرات • أعتقه الله من النار',
        ),
        DhikrItem(
          id: 'm10',
          textAr: 'أَصْبَحْنَا عَلَى فِطْرَةِ الْإِسْلَامِ، وَعَلَى كَلِمَةِ الْإِخْلَاصِ، وَعَلَى دِينِ نَبِيِّنَا مُحَمَّدٍ ﷺ، وَعَلَى مِلَّةِ أَبِينَا إِبْرَاهِيمَ حَنِيفًا مُسْلِمًا وَمَا كَانَ مِنَ الْمُشْرِكِينَ',
          textEn: 'We rise upon the fitrah of Islam, the word of pure faith, the religion of our Prophet Muhammad ﷺ, and the way of our forefather Ibrahim.',
          targetCount: 1,
          categoryId: 'morning',
        ),
        DhikrItem(
          id: 'm11',
          textAr: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ رَبِّ الْعَالَمِينَ، اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَٰذَا الْيَوْمِ: فَتْحَهُ، وَنَصْرَهُ، وَنُورَهُ، وَبَرَكَتَهُ، وَهُدَاهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِيهِ وَشَرِّ مَا بَعْدَهُ',
          textEn: 'We have entered the morning and sovereignty belongs to Allah, Lord of the worlds. O Allah, I ask You for the goodness of this day: its opening, victory, light, blessing, and guidance.',
          targetCount: 1,
          categoryId: 'morning',
        ),
        DhikrItem(
          id: 'm12',
          textAr: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
          textEn: 'In the Name of Allah with whose Name nothing can harm on earth or in heaven, and He is the All-Hearing, All-Knowing.',
          targetCount: 3,
          categoryId: 'morning',
          noteAr: 'ثلاث مرات • لم يضره شيء',
        ),
        DhikrItem(
          id: 'm13',
          textAr: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا',
          textEn: 'I am pleased with Allah as my Lord, with Islam as my religion, and with Muhammad ﷺ as my Prophet.',
          targetCount: 3,
          categoryId: 'morning',
          noteAr: 'ثلاث مرات • كان حقاً على الله أن يرضيه يوم القيامة',
        ),
        DhikrItem(
          id: 'm14',
          textAr: 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَٰهَ إِلَّا أَنْتَ، اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ وَالْفَقْرِ، اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ، لَا إِلَٰهَ إِلَّا أَنْتَ',
          textEn: 'O Allah, grant my body health, grant my hearing health, grant my sight health. None has the right to be worshipped except You.',
          targetCount: 3,
          categoryId: 'morning',
          noteAr: 'ثلاث مرات',
        ),
        DhikrItem(
          id: 'm15',
          textAr: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي، اللَّهُمَّ اسْتُرْ عَوْرَاتِي وَآمِنْ رَوْعَاتِي، وَاحْفَظْنِي مِنْ بَيْنِ يَدَيَّ، وَمِنْ خَلْفِي، وَعَنْ يَمِينِي، وَعَنْ شِمَالِي، وَمِنْ فَوْقِي، وَأَعُوذُ بِعَظَمَتِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي',
          textEn: 'O Allah, I ask You for pardon and well-being in this life and the next, in my religion, worldly affairs, family, and wealth...',
          targetCount: 1,
          categoryId: 'morning',
        ),
        DhikrItem(
          id: 'm16',
          textAr: 'اللَّهُمَّ عَالِمَ الْغَيْبِ وَالشَّهَادَةِ، فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ، رَبَّ كُلِّ شَيْءٍ وَمَلِيكَهُ، أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا أَنْتَ، أَعُوذُ بِكَ مِنْ شَرِّ نَفْسِي، وَمِنْ شَرِّ الشَّيْطَانِ وَشِرْكِهِ',
          textEn: 'O Allah, Knower of the unseen and the seen, Creator of the heavens and the earth, Lord and Sovereign of all things, I seek refuge in You from the evil of my soul and of Satan.',
          targetCount: 1,
          categoryId: 'morning',
        ),
        DhikrItem(
          id: 'm17',
          textAr: 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ',
          textEn: 'O Ever-Living, O Sustainer, in Your mercy I seek relief; rectify for me all of my affairs and do not leave me to myself even for the blink of an eye.',
          targetCount: 1,
          categoryId: 'morning',
        ),
        DhikrItem(
          id: 'm18',
          textAr: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
          textEn: 'O Allah, I seek refuge in You from anxiety and sorrow, weakness and laziness, miserliness and cowardice, the burden of debts and from being overpowered by men.',
          targetCount: 1,
          categoryId: 'morning',
        ),
        DhikrItem(
          id: 'm19',
          textAr: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا',
          textEn: 'O Allah, I ask You for beneficial knowledge, goodly provision, and acceptable deeds.',
          targetCount: 1,
          categoryId: 'morning',
        ),
        DhikrItem(
          id: 'm20',
          textAr: 'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
          textEn: 'Allah is sufficient for me; none has the right to be worshipped except Him. Upon Him I have relied, and He is the Lord of the Mighty Throne.',
          targetCount: 7,
          categoryId: 'morning',
          noteAr: 'سبع مرات • كفاه الله ما أهمّه',
        ),
        DhikrItem(
          id: 'm21',
          textAr: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ',
          textEn: 'Glory is to Allah and praise is to Him, by the multitude of His creation, by His pleasure, by the weight of His Throne, and by the extent of His words.',
          targetCount: 3,
          categoryId: 'morning',
          noteAr: 'ثلاث مرات',
        ),
        DhikrItem(
          id: 'm22',
          textAr: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
          textEn: 'None has the right to be worshipped except Allah alone, with no partner; His is the dominion and His is the praise, and He is over all things Omnipotent.',
          targetCount: 10,
          categoryId: 'morning',
          noteAr: 'عشر مرات',
        ),
        DhikrItem(
          id: 'm23',
          textAr: 'اللَّهُمَّ صَلِّ وَسَلِّمْ وَبَارِكْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
          textEn: 'O Allah, send prayers, peace, and blessings upon our Prophet Muhammad ﷺ.',
          targetCount: 10,
          categoryId: 'morning',
          noteAr: 'عشر مرات • أدركته شفاعتي يوم القيامة',
        ),
        DhikrItem(
          id: 'm24',
          textAr: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
          textEn: 'Glory is to Allah and praise is to Him (SubhanAllahi wa bihamdihi).',
          targetCount: 100,
          categoryId: 'morning',
          noteAr: 'مئة مرة • لم يأت أحد يوم القيامة بأفضل مما جاء به',
        ),
        DhikrItem(
          id: 'm25',
          textAr: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَٰهَ إِلَّا هُوَ الْحَيَّ الْقَيُّومَ وَأَتُوبُ إِلَيْهِ',
          textEn: 'I seek the forgiveness of Allah the Almighty, besides Whom there is no deity, the Ever-Living, the Sustainer, and I repent to Him.',
          targetCount: 3,
          categoryId: 'morning',
        ),
        DhikrItem(
          id: 'm26',
          textAr: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
          textEn: 'I seek the forgiveness of Allah and repent to Him.',
          targetCount: 100,
          categoryId: 'morning',
          noteAr: 'مئة مرة',
        ),
      ],
    ),

    // =========================================================================
    // 3. أذكار المساء الكاملة من الكتاب والسنة
    // =========================================================================
    AdhkarCategory(
      id: 'evening',
      titleAr: 'أذكار المساء',
      titleEn: 'Evening Adhkar',
      subtitleAr: 'أذكار المساء الكاملة من الكتاب والسنة',
      subtitleEn: 'Complete Evening Adhkar from Quran & Sunnah',
      items: [
        DhikrItem(id: 'e1', titleAr: 'آية الكرسي', titleEn: 'Ayat al-Kursi', textAr: _ayatKursiAr, textEn: _ayatKursiEn, targetCount: 1, categoryId: 'evening', noteAr: 'من قرأها حين يمسي أُجير من الجن حتى يصبح'),
        DhikrItem(
          id: 'e2',
          titleAr: 'آخر آيتين من سورة البقرة',
          titleEn: 'Last 2 Ayahs of Surah Al-Baqarah',
          textAr: 'آمَنَ الرَّسُولُ بِمَا أُنزِلَ إِلَيْهِ مِن رَّبِّهِ وَالْمُؤْمِنُونَ ۚ كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِّن رُّسُلِهِ ۚ وَقَالُوا سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ الْمَصِيرُ ﴿٢٨٥﴾ لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا ۚ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا اكْتَسَبَتْ ۗ رَبَّنَا لَا تُؤَاخِذْنَا إِن نَّسِينَا أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِن قَبْلِنَا ۚ رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ أَنتَ مَوْلَانَا فَانصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ ﴿٢٨٦﴾',
          textEn: 'The Messenger has believed in what was revealed to him from his Lord, and so have the believers... (Al-Baqarah 2:285-286)',
          targetCount: 1,
          categoryId: 'evening',
          noteAr: 'من قرأهما في ليلة كفتاه',
        ),
        DhikrItem(id: 'e3', titleAr: 'سورة الإخلاص', titleEn: 'Surah Al-Ikhlas', textAr: _ikhlasAr, textEn: _ikhlasEn, targetCount: 3, categoryId: 'evening', noteAr: 'ثلاث مرات • تكفيك من كل شيء'),
        DhikrItem(id: 'e4', titleAr: 'سورة الفلق', titleEn: 'Surah Al-Falaq', textAr: _falaqAr, textEn: _falaqEn, targetCount: 3, categoryId: 'evening', noteAr: 'ثلاث مرات • تكفيك من كل شيء'),
        DhikrItem(id: 'e5', titleAr: 'سورة الناس', titleEn: 'Surah An-Nas', textAr: _nasAr, textEn: _nasEn, targetCount: 3, categoryId: 'evening', noteAr: 'ثلاث مرات • تكفيك من كل شيء'),
        DhikrItem(
          id: 'e6',
          titleAr: 'سيد الاستغفار',
          titleEn: 'Master Supplication of Forgiveness',
          textAr: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
          textEn: 'O Allah, You are my Lord, none has the right to be worshipped except You. You created me and I am Your servant...',
          targetCount: 1,
          categoryId: 'evening',
          noteAr: 'من قالها موقناً بها حين يمسي فمات من ليلته دخل الجنة',
        ),
        DhikrItem(
          id: 'e7',
          textAr: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَٰذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَٰذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ',
          textEn: 'We have reached the evening and at this very time unto Allah belongs all sovereignty...',
          targetCount: 1,
          categoryId: 'evening',
        ),
        DhikrItem(
          id: 'e8',
          textAr: 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ',
          textEn: 'O Allah, by Your leave we have reached the evening and by Your leave we have reached the morning, by Your leave we live and die and unto You is our return.',
          targetCount: 1,
          categoryId: 'evening',
        ),
        DhikrItem(
          id: 'e9',
          textAr: 'اللَّهُمَّ مَا أَمْسَى بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ',
          textEn: 'O Allah, what blessing I or any of Your creation have reached evening upon is from You alone, without partner; so for You is all praise and unto You all thanks.',
          targetCount: 1,
          categoryId: 'evening',
          noteAr: 'من قالها حين يمسي فقد أدى شكر ليلته',
        ),
        DhikrItem(
          id: 'e10',
          textAr: 'اللَّهُمَّ إِنِّي أَمْسَيْتُ أُشْهِدُكَ، وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ، وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَٰهَ إِلَّا أَنْتَ وَحْدَكَ لَا شَرِيكَ لَكَ، وَأَنَّ مُحَمَّدًا عَبْدُكَ وَرَسُولُكَ',
          textEn: 'O Allah, verily I have reached the evening and call on You, the bearers of Your throne, Your angels, and all of Your creation to witness that You are Allah...',
          targetCount: 4,
          categoryId: 'evening',
          noteAr: 'أربع مرات • أعتقه الله من النار',
        ),
        DhikrItem(
          id: 'e11',
          textAr: 'أَمْسَيْنَا عَلَى فِطْرَةِ الْإِسْلَامِ، وَعَلَى كَلِمَةِ الْإِخْلَاصِ، وَعَلَى دِينِ نَبِيِّنَا مُحَمَّدٍ ﷺ، وَعَلَى مِلَّةِ أَبِينَا إِبْرَاهِيمَ حَنِيفًا مُسْلِمًا وَمَا كَانَ مِنَ الْمُشْرِكِينَ',
          textEn: 'We enter the evening upon the fitrah of Islam, the word of pure faith, the religion of our Prophet Muhammad ﷺ, and the way of our forefather Ibrahim.',
          targetCount: 1,
          categoryId: 'evening',
        ),
        DhikrItem(
          id: 'e12',
          textAr: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ رَبِّ الْعَالَمِينَ، اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَٰذِهِ اللَّيْلَةِ: فَتْحَهَا، وَنَصْرَهَا، وَنُورَهَا، وَبَرَكَتَهَا، وَهُدَاهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِيهَا وَشَرِّ مَا بَعْدَهَا',
          textEn: 'We have entered the evening and sovereignty belongs to Allah, Lord of the worlds. O Allah, I ask You for the goodness of this night...',
          targetCount: 1,
          categoryId: 'evening',
        ),
        DhikrItem(
          id: 'e13',
          textAr: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
          textEn: 'In the Name of Allah with whose Name nothing can harm on earth or in heaven, and He is the All-Hearing, All-Knowing.',
          targetCount: 3,
          categoryId: 'evening',
          noteAr: 'ثلاث مرات • لم يضره شيء',
        ),
        DhikrItem(
          id: 'e14',
          textAr: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
          textEn: 'I seek refuge in the perfect words of Allah from the evil of what He has created.',
          targetCount: 3,
          categoryId: 'evening',
          noteAr: 'ثلاث مرات • لم تضره حمة تلك الليلة',
        ),
        DhikrItem(
          id: 'e15',
          textAr: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا',
          textEn: 'I am pleased with Allah as my Lord, with Islam as my religion, and with Muhammad ﷺ as my Prophet.',
          targetCount: 3,
          categoryId: 'evening',
          noteAr: 'ثلاث مرات',
        ),
        DhikrItem(
          id: 'e16',
          textAr: 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَٰهَ إِلَّا أَنْتَ، اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ وَالْفَقْرِ، اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ، لَا إِلَٰهَ إِلَّا أَنْتَ',
          textEn: 'O Allah, grant my body health, grant my hearing health, grant my sight health. None has the right to be worshipped except You.',
          targetCount: 3,
          categoryId: 'evening',
          noteAr: 'ثلاث مرات',
        ),
        DhikrItem(
          id: 'e17',
          textAr: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي، اللَّهُمَّ اسْتُرْ عَوْرَاتِي وَآمِنْ رَوْعَاتِي، وَاحْفَظْنِي مِنْ بَيْنِ يَدَيَّ، وَمِنْ خَلْفِي، وَعَنْ يَمِينِي، وَعَنْ شِمَالِي، وَمِنْ فَوْقِي، وَأَعُوذُ بِعَظَمَتِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي',
          textEn: 'O Allah, I ask You for pardon and well-being in this life and the next, in my religion, worldly affairs, family, and wealth...',
          targetCount: 1,
          categoryId: 'evening',
        ),
        DhikrItem(
          id: 'e18',
          textAr: 'اللَّهُمَّ عَالِمَ الْغَيْبِ وَالشَّهَادَةِ، فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ، رَبَّ كُلِّ شَيْءٍ وَمَلِيكَهُ، أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا أَنْتَ، أَعُوذُ بِكَ مِنْ شَرِّ نَفْسِي، وَمِنْ شَرِّ الشَّيْطَانِ وَشِرْكِهِ',
          textEn: 'O Allah, Knower of the unseen and the seen, Creator of the heavens and the earth, Lord and Sovereign of all things, I seek refuge in You from the evil of my soul and of Satan.',
          targetCount: 1,
          categoryId: 'evening',
        ),
        DhikrItem(
          id: 'e19',
          textAr: 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ',
          textEn: 'O Ever-Living, O Sustainer, in Your mercy I seek relief; rectify for me all of my affairs and do not leave me to myself even for the blink of an eye.',
          targetCount: 1,
          categoryId: 'evening',
        ),
        DhikrItem(
          id: 'e20',
          textAr: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
          textEn: 'O Allah, I seek refuge in You from anxiety and sorrow, weakness and laziness, miserliness and cowardice, the burden of debts and from being overpowered by men.',
          targetCount: 1,
          categoryId: 'evening',
        ),
        DhikrItem(
          id: 'e21',
          textAr: 'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
          textEn: 'Allah is sufficient for me; none has the right to be worshipped except Him. Upon Him I have relied, and He is the Lord of the Mighty Throne.',
          targetCount: 7,
          categoryId: 'evening',
          noteAr: 'سبع مرات • كفاه الله ما أهمّه',
        ),
        DhikrItem(
          id: 'e22',
          textAr: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ',
          textEn: 'Glory is to Allah and praise is to Him, by the multitude of His creation, by His pleasure, by the weight of His Throne, and by the extent of His words.',
          targetCount: 3,
          categoryId: 'evening',
          noteAr: 'ثلاث مرات',
        ),
        DhikrItem(
          id: 'e23',
          textAr: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
          textEn: 'None has the right to be worshipped except Allah alone, with no partner; His is the dominion and His is the praise, and He is over all things Omnipotent.',
          targetCount: 10,
          categoryId: 'evening',
          noteAr: 'عشر مرات',
        ),
        DhikrItem(
          id: 'e24',
          textAr: 'اللَّهُمَّ صَلِّ وَسَلِّمْ وَبَارِكْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
          textEn: 'O Allah, send prayers, peace, and blessings upon our Prophet Muhammad ﷺ.',
          targetCount: 10,
          categoryId: 'evening',
          noteAr: 'عشر مرات • أدركته شفاعتي يوم القيامة',
        ),
        DhikrItem(
          id: 'e25',
          textAr: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
          textEn: 'Glory is to Allah and praise is to Him (SubhanAllahi wa bihamdihi).',
          targetCount: 100,
          categoryId: 'evening',
          noteAr: 'مئة مرة • لم يأت أحد يوم القيامة بأفضل مما جاء به',
        ),
        DhikrItem(
          id: 'e26',
          textAr: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَٰهَ إِلَّا هُوَ الْحَيَّ الْقَيُّومَ وَأَتُوبُ إِلَيْهِ',
          textEn: 'I seek the forgiveness of Allah the Almighty, besides Whom there is no deity, the Ever-Living, the Sustainer, and I repent to Him.',
          targetCount: 3,
          categoryId: 'evening',
        ),
        DhikrItem(
          id: 'e27',
          textAr: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
          textEn: 'I seek the forgiveness of Allah and repent to Him.',
          targetCount: 100,
          categoryId: 'evening',
          noteAr: 'مئة مرة',
        ),
      ],
    ),

    // =========================================================================
    // 4. أذكار البطل السهلة (للأطفال)
    // =========================================================================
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
