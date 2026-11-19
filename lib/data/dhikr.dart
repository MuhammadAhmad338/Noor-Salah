class DhikrItem {
  const DhikrItem({
    required this.id,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    this.suggestedCount,
  });

  final String id;
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final int? suggestedCount;
}

const dhikrItems = <DhikrItem>[
  DhikrItem(
    id: 'subhan',
    title: 'Subhan Allah',
    arabic: 'سُبْحَانَ اللَّهِ',
    transliteration: 'Subhan Allah',
    translation: 'Glory be to Allah.',
    suggestedCount: 33,
  ),
  DhikrItem(
    id: 'hamd',
    title: 'Alhamdulillah',
    arabic: 'الْحَمْدُ لِلَّهِ',
    transliteration: 'Alhamdulillah',
    translation: 'All praise is for Allah.',
    suggestedCount: 33,
  ),
  DhikrItem(
    id: 'takbir',
    title: 'Allahu Akbar',
    arabic: 'اللَّهُ أَكْبَرُ',
    transliteration: 'Allahu Akbar',
    translation: 'Allah is the Greatest.',
    suggestedCount: 34,
  ),
  DhikrItem(
    id: 'tahlil',
    title: 'La ilaha illallah',
    arabic: 'لَا إِلٰهَ إِلَّا اللَّهُ',
    transliteration: 'La ilaha illallah',
    translation: 'There is no god but Allah.',
    suggestedCount: 100,
  ),
  DhikrItem(
    id: 'istighfar',
    title: 'Astaghfirullah',
    arabic: 'أَسْتَغْفِرُ اللَّهَ',
    transliteration: 'Astaghfirullah',
    translation: 'I seek forgiveness from Allah.',
    suggestedCount: 100,
  ),
  DhikrItem(
    id: 'hawqala',
    title: 'Hawqala',
    arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    transliteration: 'La hawla wa la quwwata illa billah',
    translation: 'There is no power nor strength except with Allah.',
  ),
  DhikrItem(
    id: 'salawat',
    title: 'Salawat on the Prophet',
    arabic: 'اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ',
    transliteration: 'Allahumma salli ala Muhammad',
    translation: 'O Allah, send blessings upon Muhammad.',
    suggestedCount: 10,
  ),
  DhikrItem(
    id: 'bihamdihi',
    title: 'Subhan Allah wa bihamdihi',
    arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    transliteration: 'Subhan Allahi wa bihamdihi',
    translation: 'Glory and praise be to Allah.',
    suggestedCount: 100,
  ),
  DhikrItem(
    id: 'hasbunallah',
    title: 'Hasbunallah',
    arabic: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
    transliteration: 'Hasbunallahu wa ni’mal wakil',
    translation: 'Allah is sufficient for us, and He is the best disposer of affairs.',
  ),
];
