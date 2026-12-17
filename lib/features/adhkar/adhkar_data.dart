class Dhikr {
  const Dhikr({required this.text, required this.translation, required this.repeat});
  final String text;
  final String translation;
  final int repeat;
}

const _ridha = Dhikr(
  text: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا',
  translation: 'I am pleased with Allah as my Lord, Islam as my religion, and Muhammad ﷺ as my Prophet.',
  repeat: 3,
);

const _bismillah = Dhikr(
  text: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
  translation: 'In the name of Allah, with whose name nothing on earth or in heaven can cause harm, and He is the All-Hearing, the All-Knowing.',
  repeat: 3,
);

const _hasbiya = Dhikr(
  text: 'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ، عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
  translation: 'Allah is sufficient for me. There is no god but Him. In Him I trust, and He is Lord of the Mighty Throne.',
  repeat: 7,
);

const _subhan = Dhikr(
  text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
  translation: 'Glory be to Allah and praise be to Him.',
  repeat: 100,
);

const _salawat = Dhikr(
  text: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَىٰ نَبِيِّنَا مُحَمَّدٍ',
  translation: 'O Allah, send blessings and peace upon our Prophet Muhammad.',
  repeat: 10,
);

const morningAdhkar = [
  Dhikr(
    text: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
    translation: 'We have entered the morning and the dominion belongs to Allah. Praise be to Allah. There is no god but Allah alone, without partner.',
    repeat: 1,
  ),
  Dhikr(
    text: 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ',
    translation: 'O Allah, by You we enter the morning and the evening, by You we live and die, and to You is the resurrection.',
    repeat: 1,
  ),
  _ridha,
  _bismillah,
  _hasbiya,
  _subhan,
  _salawat,
];

const eveningAdhkar = [
  Dhikr(
    text: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
    translation: 'We have entered the evening and the dominion belongs to Allah. Praise be to Allah. There is no god but Allah alone, without partner.',
    repeat: 1,
  ),
  Dhikr(
    text: 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ',
    translation: 'O Allah, by You we enter the evening and the morning, by You we live and die, and to You is the return.',
    repeat: 1,
  ),
  _ridha,
  Dhikr(
    text: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
    translation: 'I seek refuge in the perfect words of Allah from the evil of what He created.',
    repeat: 3,
  ),
  _bismillah,
  _hasbiya,
  _subhan,
];
