class AyahModel {
  final int surahNumber;
  final String surahNameAr;
  final String surahNameEn;
  final int numberInSurah;
  final int globalNumber;
  final String rawTajweedText;
  final int page;
  final int juz;
  final int hizbQuarter;

  const AyahModel({
    required this.surahNumber,
    required this.surahNameAr,
    required this.surahNameEn,
    required this.numberInSurah,
    required this.globalNumber,
    required this.rawTajweedText,
    required this.page,
    required this.juz,
    required this.hizbQuarter,
  });

  /// Returns EveryAyah.com 6-digit filename format: e.g. 001001.mp3
  String get audioFileName {
    final s = surahNumber.toString().padLeft(3, '0');
    final a = numberInSurah.toString().padLeft(3, '0');
    return '$s$a.mp3';
  }
}

class SurahModel {
  final int number;
  final String nameAr;
  final String nameEn;
  final String englishTranslation;
  final String revelationType; // Meccan / Medinan
  final List<AyahModel> ayahs;

  const SurahModel({
    required this.number,
    required this.nameAr,
    required this.nameEn,
    required this.englishTranslation,
    required this.revelationType,
    required this.ayahs,
  });

  int get startPage => ayahs.isNotEmpty ? ayahs.first.page : 1;
}

class ReciterModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String styleAr;
  final String styleEn;
  final String folder; // EveryAyah.com directory
  final bool isKidsFriendly;

  const ReciterModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.styleAr,
    required this.styleEn,
    required this.folder,
    this.isKidsFriendly = false,
  });

  String audioUrlFor(AyahModel ayah) =>
      'https://everyayah.com/data/$folder/${ayah.audioFileName}';

  static const List<ReciterModel> all = [
    ReciterModel(
      id: 'husary_muallim',
      nameAr: 'محمود خليل الحصري',
      nameEn: 'Mahmoud Khalil Al-Husary',
      styleAr: 'المصحف المعلّم',
      styleEn: 'Muallim (Teaching)',
      folder: 'Husary_Muallim_128kbps',
      isKidsFriendly: true,
    ),
    ReciterModel(
      id: 'husary_murattal',
      nameAr: 'محمود خليل الحصري',
      nameEn: 'Mahmoud Khalil Al-Husary',
      styleAr: 'مرتّل',
      styleEn: 'Murattal',
      folder: 'Husary_128kbps',
    ),
    ReciterModel(
      id: 'minshawi_murattal',
      nameAr: 'محمد صديق المنشاوي',
      nameEn: 'Muhammad Siddiq Al-Minshawi',
      styleAr: 'مرتّل هادئ',
      styleEn: 'Murattal',
      folder: 'Minshawy_Murattal_128kbps',
      isKidsFriendly: true,
    ),
    ReciterModel(
      id: 'abdul_basit',
      nameAr: 'عبد الباسط عبد الصمد',
      nameEn: 'Abdul Basit Abdus Samad',
      styleAr: 'مرتّل',
      styleEn: 'Murattal',
      folder: 'Abdul_Basit_Murattal_192kbps',
    ),
    ReciterModel(
      id: 'alafasy',
      nameAr: 'مشاري راشد العفاسي',
      nameEn: 'Mishary Rashid Alafasy',
      styleAr: 'مرتّل',
      styleEn: 'Murattal',
      folder: 'Alafasy_128kbps',
    ),
    ReciterModel(
      id: 'maher_almuaiqly',
      nameAr: 'ماهر المعيقلي',
      nameEn: 'Maher Al-Muaiqly',
      styleAr: 'مرتّل',
      styleEn: 'Murattal',
      folder: 'MaherAlMuaiqly128kbps',
    ),
    ReciterModel(
      id: 'yasser_dossary',
      nameAr: 'ياسر الدوسري',
      nameEn: 'Yasser Al-Dosari',
      styleAr: 'مرتّل خاشع',
      styleEn: 'Murattal',
      folder: 'Yasser_Ad-Dussary_128kbps',
    ),
    ReciterModel(
      id: 'saad_ghamdi',
      nameAr: 'سعد الغامدي',
      nameEn: 'Saad Al-Ghamdi',
      styleAr: 'مرتّل',
      styleEn: 'Murattal',
      folder: 'Ghamadi_40kbps',
    ),
  ];

  static ReciterModel byId(String id) =>
      all.firstWhere((r) => r.id == id, orElse: () => all.first);
}
