enum CommentaryBookId {
  barquqi('barquqi'),
  wahidi('wahidi'),
  maarri('maarri'),
  ukbari('ukbari'),
  jurjani('jurjani'),
  ibnJinni('ibn_jinni');

  const CommentaryBookId(this.key);
  final String key;
}

class CommentaryBook {
  const CommentaryBook({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.author,
    required this.deathYearHijri,
    required this.methodology,
  });

  final CommentaryBookId id;
  final String title;
  final String shortTitle;
  final String author;
  final String deathYearHijri;
  final String methodology;

  static const List<CommentaryBook> allBooks = [
    CommentaryBook(
      id: CommentaryBookId.barquqi,
      title: 'شرح ديوان المتنبي للبرقوقي',
      shortTitle: 'شرح البرقوقي',
      author: 'عبد الرحمن البرقوقي',
      deathYearHijri: 'ت 1363هـ',
      methodology:
          'أشهر الشروح الحديثة وأوضحها عبارة؛ يجمع خلاصة الشروح القديمة مع بيان المفردات والمعاني بأسلوب ميسّر.',
    ),
    CommentaryBook(
      id: CommentaryBookId.ibnJinni,
      title: 'الفَسر (شرح ابن جني)',
      shortTitle: 'الفسر — ابن جني',
      author: 'أبو الفتح عثمان بن جني',
      deathYearHijri: 'ت 392هـ',
      methodology:
          'أقدم الشروح وأقربها إلى المتنبي؛ يُعنى بالتدقيق اللغوي والنحوي والصرفي ورواية المعاني عن الشاعر نفسه.',
    ),
    CommentaryBook(
      id: CommentaryBookId.ukbari,
      title: 'التبيان في شرح الديوان',
      shortTitle: 'التبيان — العكبري',
      author: 'أبو البقاء عبد الله العكبري',
      deathYearHijri: 'ت 616هـ',
      methodology:
          'شرح جامع يضم خلاصة الشروح السابقة مع العناية بالإعراب واللغات والروايات ووجوه المعاني.',
    ),
    CommentaryBook(
      id: CommentaryBookId.wahidi,
      title: 'شرح ديوان المتنبي للواحدي',
      shortTitle: 'شرح الواحدي',
      author: 'أبو الحسن علي بن أحمد الواحدي',
      deathYearHijri: 'ت 468هـ',
      methodology:
          'يتميز بالوضوح والإيجاز وحسن البيان في تقريب المعنى المقصود وبيان الغريب دون إطالة.',
    ),
    CommentaryBook(
      id: CommentaryBookId.maarri,
      title: 'مُعجِز أحمد',
      shortTitle: 'معجز أحمد — المعري',
      author: 'أبو العلاء أحمد بن سليمان المعري',
      deathYearHijri: 'ت 449هـ',
      methodology:
          'شرح أدبي ونقدي رفيع يغوص في دقائق البلاغة والغريب والإشارات الشعرية والموازنات.',
    ),
    CommentaryBook(
      id: CommentaryBookId.jurjani,
      title: 'شرح ديوان المتنبي للجرجاني',
      shortTitle: 'شرح الجرجاني',
      author: 'الإمام عبد القاهر بن عبد الرحمن الجرجاني',
      deathYearHijri: 'ت 471هـ',
      methodology:
          'شرح بلاغي ونحوي بديع لإمام علم البلاغة، يكشف أسرار النظم والتشبيه والاستعارة ودقائق المعاني عند المتنبي.',
    ),
  ];
}
