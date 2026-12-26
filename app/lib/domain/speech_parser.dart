class ParsedSpeech {
  const ParsedSpeech({
    required this.bottle,
    required this.sources,
    required this.safetyQuestion,
  });

  final String? bottle;
  final List<String> sources;
  final bool safetyQuestion;
}

const _devanagariDigits = '०१२३४५६७८९';

const _englishNums = [
  'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight',
  'nine', 'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen',
  'sixteen', 'seventeen', 'eighteen', 'nineteen', 'twenty',
];

const _hindiNums = [
  'शून्य', 'एक', 'दो', 'तीन', 'चार', 'पांच', 'छह', 'सात', 'आठ', 'नौ', 'दस',
  'ग्यारह', 'बारह', 'तेरह', 'चौदह', 'पंद्रह', 'सोलह', 'सत्रह', 'अठारह',
  'उन्नीस', 'बीस',
];

const _hinglishNums = [
  'shunya', 'ek', 'do', 'teen', 'char', 'paanch', 'chhe', 'saat', 'aath',
  'nau', 'das', 'gyarah', 'barah', 'terah', 'chaudah', 'pandrah', 'solah',
  'satrah', 'atharah', 'unnis', 'bees',
];

/// Parses spoken or typed field notes in English, Hindi, or Hinglish.
/// Direct port of `parseSpeech` from `public/model.js`.
ParsedSpeech parseSpeech(String text) {
  var t = text.toLowerCase();
  for (var i = 0; i < _devanagariDigits.length; i++) {
    t = t.replaceAll(_devanagariDigits[i], '$i');
  }

  t = t
      .replaceAll(RegExp(r'sattar?h|सतरह'), '17')
      .replaceAll(RegExp(r'अट्ठारह'), '18');

  for (final list in [_englishNums, _hindiNums, _hinglishNums]) {
    for (var i = 0; i < list.length; i++) {
      final pattern = RegExp(
        '(?<![\\p{L}\\p{M}])${RegExp.escape(list[i])}(?![\\p{L}\\p{M}])',
        unicode: true,
      );
      t = t.replaceAll(pattern, '$i');
    }
  }

  final bottleMatch = RegExp(
    r'(?:bottle|बोतल|बॉटल|बी|\bb)\s*(?:number|नंबर|no\.?|b|बी)?[ :.-]*(\d{1,8})',
    caseSensitive: false,
  ).firstMatch(t);
  final bottleNum = bottleMatch?.group(1);

  final sources = <String>[];
  if (RegExp(r'hand[ -]?pump|हैंड\s*पंप|हैंडपंप|चापाकल').hasMatch(t)) {
    sources.add('handpump');
  }
  if (RegExp(r'school|स्कूल|विद्यालय').hasMatch(t)) {
    sources.add('school');
  }
  if (RegExp(r'\bwell\b|कुआ|कुए').hasMatch(t)) {
    sources.add('well');
  }

  final safety = RegExp(
    r'safe|drinkable|potable|unsafe|drink|पीने|सुरक्षित|पीना|peene|pina|peena|certif|approv|approve|मंजूर',
  ).hasMatch(t);

  return ParsedSpeech(
    bottle: bottleNum != null ? 'B-$bottleNum' : null,
    sources: sources,
    safetyQuestion: safety,
  );
}
