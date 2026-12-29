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
  final String folder; // EveryAyah.com directory
  final bool isKidsFriendly;

  const ReciterModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.folder,
    this.isKidsFriendly = false,
  });

  String audioUrlFor(AyahModel ayah) =>
      'https://everyayah.com/data/$folder/${ayah.audioFileName}';

  static const List<ReciterModel> all = [
    ReciterModel(
      id: 'husary_muallim',
      nameAr: 'الشيخ محمود خليل الحصري (المعلّم)',
      nameEn: 'Sheikh Al-Husary (Muallim)',
      folder: 'Husary_Muallim_128kbps',
      isKidsFriendly: true,
    ),
    ReciterModel(
      id: 'minshawi_murattal',
      nameAr: 'الشيخ محمد صديق المنشاوي (مرتّل)',
      nameEn: 'Sheikh Al-Minshawi (Murattal)',
      folder: 'Minshawy_Murattal_128kbps',
      isKidsFriendly: true,
    ),
    ReciterModel(
      id: 'alafasy',
      nameAr: 'الشيخ مشاري راشد العفاسي',
      nameEn: 'Sheikh Mishary Alafasy',
      folder: 'Alafasy_128kbps',
    ),
  ];

  static ReciterModel byId(String id) =>
      all.firstWhere((r) => r.id == id, orElse: () => all.first);
}
