const Set<String> _singleProfanityTerms = {
  'arrombado', 'arrombada', 'babaca', 'bacanal', 'baitola', 'bicha', 'bixa',
  'boquete', 'bosta', 'bostinha', 'buceta', 'bucetinha', 'burro', 'burra',
  'cacete', 'cagado', 'cagada', 'cagar', 'cagao', 'cagona', 'canalha',
  'caralho', 'caralhao', 'corno', 'corna', 'corninho', 'cretino', 'cretina',
  'cu', 'cuzinho', 'cuzao', 'cuzona', 'desgraca', 'desgracado', 'desgracada',
  'escroto', 'escrota', 'estupido', 'estupida', 'fdp', 'foda', 'fodase',
  'foder', 'fodido', 'fodida', 'fudendo', 'fuder', 'fudido', 'fudida',
  'gozar', 'gozo', 'idiota', 'imbecil', 'inferno', 'macaco', 'maldito',
  'maldita', 'merda', 'merdinha', 'mija', 'mijar', 'mijo', 'otario', 'otaria',
  'peidar', 'peido', 'pica', 'pilantra', 'pinto', 'piranha', 'piroca', 'porra',
  'prostituta', 'punheta', 'puta', 'putaria', 'putinha', 'puto', 'pqp', 'rabo',
  'retardado', 'retardada', 'rola', 'sacana', 'sacanagem', 'safado', 'safada',
  'siririca', 'tnc', 'trouxa', 'troxa', 'vadia', 'vagabundo', 'vagabunda',
  'viado', 'viadinho', 'vsf', 'xereca', 'xota', 'xoxota',
  'asshole', 'bastard', 'bitch', 'bullshit', 'cock', 'cunt', 'dick', 'dickhead',
  'dumbass', 'faggot', 'fuck', 'fucker', 'fucking', 'motherfucker', 'nigger',
  'pussy', 'retard', 'shit', 'shitty', 'slut', 'whore', 'wtf',
};

final Set<String> _collapsedProfanityTerms = _singleProfanityTerms
    .map((t) => _collapseRepeats(t))
    .toSet();

const List<String> _compositePhrases = [
  'lixo humano', 'pau no cu', 'filho da puta', 'filha da puta', 'vai se foder',
  'vai se fuder', 'vai tomar no cu', 'toma no cu', 'tomar no cu',
  'vai pro inferno', 'vai pra puta que pariu', 'puta que pariu', 'cala a boca',
  'seu lixo', 'sua vadia', 'seu merda', 'son of a bitch',
];

const Set<String> _whitelistTerms = {
  'computador', 'computadores', 'computacao', 'analise', 'analises', 'analista',
  'analistas', 'analitico', 'analitica', 'analytics', 'assistente', 'assistentes',
  'assistencia', 'classificacao', 'classificar', 'classe', 'classes', 'classico',
  'especialista', 'especializacao', 'especial', 'especificacao', 'documentacao',
  'documento', 'documentos', 'curriculo', 'curso', 'cursos', 'cultura',
  'culturais', 'custo', 'custos', 'curitiba', 'execucao', 'executar', 'executivo',
  'executiva', 'calculo', 'calculos', 'circulo', 'faculdade', 'dificuldade',
  'secundario', 'seculo', 'ocupacao', 'ocupado', 'recuperacao', 'recuperar',
  'seguro', 'seguranca', 'procurar', 'recurso', 'recursos', 'concurso',
  'discussao', 'canal', 'canais', 'final', 'profissional', 'processo',
  'sucesso', 'acesso', 'trabalho', 'trabalhaki', 'colaborador', 'tecnologia',
  'metodologia', 'psicologia', 'scrum', 'customer', 'security', 'execute',
  'documentation', 'curriculum', 'assistant', 'class', 'classic', 'pass',
  'password', 'bypass', 'hello', 'shell',
};

const Map<String, String> _diacriticsMap = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'ç': 'c', 'ñ': 'n',
};

String _stripInvisibleAndAccents(String input) {
  final noInvisible = input.replaceAll(
    RegExp(r'[\u200B-\u200D\uFEFF\u00AD\u2060\u180E]'),
    '',
  );
  final sb = StringBuffer();
  for (final rune in noInvisible.toLowerCase().runes) {
    final ch = String.fromCharCode(rune);
    sb.write(_diacriticsMap[ch] ?? ch);
  }
  return sb.toString();
}

String _applyLeetspeak(String token) {
  final sb = StringBuffer();
  for (final rune in token.runes) {
    final ch = String.fromCharCode(rune);
    sb.write(switch (ch) {
      '0' => 'o',
      '1' || '!' => 'i',
      '3' => 'e',
      '4' || '@' => 'a',
      '5' || '\$' => 's',
      '7' => 't',
      _ => ch,
    });
  }
  return sb.toString();
}

String _collapseRepeats(String input) {
  return input.replaceAllMapped(RegExp(r'(.)\1+'), (m) => m.group(1)!);
}

bool containsProfanity(String? rawText) {
  if (rawText == null || rawText.trim().isEmpty) return false;

  final cleaned = _stripInvisibleAndAccents(rawText);
  final rawTokens = cleaned.split(RegExp(r'\s+'));

  final normalizedWords = <String>[];
  final collapsedWords = <String>[];
  final singleChars = <({int wordIndex, String letter})>[];

  for (final rawToken in rawTokens) {
    if (rawToken.isEmpty || !RegExp(r'[a-z@$!]').hasMatch(rawToken)) {
      continue;
    }

    final leetToken = _applyLeetspeak(rawToken);
    final joined = leetToken.replaceAll(RegExp(r'[^a-z]'), '');
    if (joined.isEmpty) continue;

    final collapsed = _collapseRepeats(joined);
    if (!_whitelistTerms.contains(joined)) {
      if (_singleProfanityTerms.contains(joined) ||
          _collapsedProfanityTerms.contains(collapsed)) {
        return true;
      }
      final subTokens = leetToken.split(RegExp(r'[^a-z]+'));
      for (final sub in subTokens) {
        if (sub.isEmpty || _whitelistTerms.contains(sub)) continue;
        if (_singleProfanityTerms.contains(sub) ||
            _collapsedProfanityTerms.contains(_collapseRepeats(sub))) {
          return true;
        }
      }
    }

    normalizedWords.add(joined);
    collapsedWords.add(collapsed);

    if (joined.length == 1 && !rawToken.contains('+') && !rawToken.contains('#')) {
      singleChars.add((wordIndex: normalizedWords.length - 1, letter: joined));
    }
  }

  var idx = 0;
  while (idx < singleChars.length) {
    final sb = StringBuffer(singleChars[idx].letter);
    var end = idx;
    while (end + 1 < singleChars.length &&
        singleChars[end + 1].wordIndex == singleChars[end].wordIndex + 1) {
      end++;
      sb.write(singleChars[end].letter);
    }
    if (end > idx) {
      final joined = sb.toString();
      if (!_whitelistTerms.contains(joined) &&
          (_singleProfanityTerms.contains(joined) ||
              _collapsedProfanityTerms.contains(_collapseRepeats(joined)))) {
        return true;
      }
    }
    idx = end + 1;
  }

  if (normalizedWords.isNotEmpty) {
    final padded = ' ${normalizedWords.join(' ')} ';
    final paddedCollapsed = ' ${collapsedWords.join(' ')} ';
    for (final phrase in _compositePhrases) {
      if (padded.contains(' $phrase ') ||
          paddedCollapsed.contains(' ${_collapseRepeats(phrase)} ')) {
        return true;
      }
    }
  }

  return false;
}

String profanityErrorMessage(String fieldLabel) {
  return 'Conteúdo inadequado detectado no campo $fieldLabel. Por favor, utilize linguagem profissional.';
}
