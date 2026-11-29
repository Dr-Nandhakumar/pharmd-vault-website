import 'dart:math';

enum ChallengeType {
  color,
  stroop,
  memory,
  odd,
  math,
  swipe,
  pattern,
  reaction,
}

extension ChallengeInfo on ChallengeType {
  String get title => [
    'Color tap',
    'Stroop switch',
    'Memory sequence',
    'Odd one out',
    'Quick math',
    'Direction swipe',
    'Number pattern',
    'Reaction target',
  ][index];
  String get description => [
    'Tap the named color. Labels help distinguish every shade.',
    'Read the rule: choose the written WORD or its INK color.',
    'Remember the symbols, then select the requested position.',
    'Find the shape that differs from all the others.',
    'Solve a short calculation and choose the answer.',
    'Swipe in the requested direction. REVERSED means the opposite.',
    'Find the next number in a simple sequence.',
    'Wait for TAP NOW. Tapping early costs a heart.',
  ][index];
  String get domain => switch (this) {
    ChallengeType.memory => 'Memory',
    ChallengeType.math || ChallengeType.pattern => 'Logic',
    ChallengeType.swipe || ChallengeType.reaction => 'Reaction',
    _ => 'Focus',
  };
}

class Choice {
  final String label;
  final int? color;
  const Choice(this.label, [this.color]);
}

/// Immutable challenge contract; generators can be registered in ChallengeManager.
abstract class Challenge {
  ChallengeType get type;
  String get instruction;
  String get prompt;
  List<Choice> get choices;
  String get answer;
  double get previewSeconds;
  double get responseSeconds;
  bool accepts(String input) => input == answer;
}

class GeneratedChallenge extends Challenge {
  @override
  final ChallengeType type;
  @override
  final String instruction;
  @override
  final String prompt;
  @override
  final List<Choice> choices;
  @override
  final String answer;
  @override
  final double previewSeconds;
  @override
  final double responseSeconds;
  final int? ink;
  final List<String> sequence;
  final bool moving;
  GeneratedChallenge({
    required this.type,
    required this.instruction,
    required this.answer,
    required this.responseSeconds,
    this.prompt = '',
    this.choices = const [],
    this.previewSeconds = 0,
    this.ink,
    this.sequence = const [],
    this.moving = false,
  });
}

typedef ChallengeFactory =
    GeneratedChallenge Function(Random random, int level);
const colorNames = ['BLUE', 'PINK', 'GREEN', 'ORANGE', 'PURPLE', 'CYAN'];
const colorValues = [
  0xFF548CFF,
  0xFFFF65BF,
  0xFF53F1A9,
  0xFFFFB15C,
  0xFFB49AFF,
  0xFF45E4EF,
];
const symbols = ['★', '◆', '●', '▲', '✚', '■'];
const directions = ['LEFT', 'RIGHT', 'UP', 'DOWN'];
double responseTime(int level) => [2.9, 2.4, 1.9, 1.4, 1.05][level - 1];
List<Choice> numberChoices(Random r, int answer) {
  final values = <int>{answer};
  while (values.length < 4) {
    values.add(answer + r.nextInt(11) - 5);
  }
  return (values.map((v) => Choice('$v')).toList()..shuffle(r));
}

GeneratedChallenge colorChallenge(Random r, int l) {
  final ids = List.generate(l >= 3 ? 6 : 4, (i) => i)..shuffle(r);
  final target = ids[r.nextInt(ids.length)];
  return GeneratedChallenge(
    type: ChallengeType.color,
    instruction: 'TAP ${colorNames[target]}',
    answer: colorNames[target],
    responseSeconds: responseTime(l),
    moving: l >= 4,
    choices: ids.map((i) => Choice(colorNames[i], colorValues[i])).toList(),
  );
}

GeneratedChallenge stroopChallenge(Random r, int l) {
  final word = r.nextInt(4), ink = (word + 1 + r.nextInt(3)) % 4;
  final readWord = r.nextBool();
  return GeneratedChallenge(
    type: ChallengeType.stroop,
    instruction: readWord
        ? 'TAP THE WORD\nNOT THE COLOR'
        : 'TAP THE COLOR\nNOT THE WORD',
    prompt: colorNames[word],
    ink: colorValues[ink],
    answer: colorNames[readWord ? word : ink],
    responseSeconds: responseTime(l) + .3,
    choices: List.generate(4, (i) => Choice(colorNames[i]))..shuffle(r),
  );
}

GeneratedChallenge memoryChallenge(Random r, int l) {
  final sequence = List.generate(
    3 + l,
    (_) => symbols[r.nextInt(symbols.length)],
  );
  final position = r.nextInt(sequence.length);
  final options = <String>{sequence[position]};
  while (options.length < 4) {
    options.add(symbols[r.nextInt(symbols.length)]);
  }
  return GeneratedChallenge(
    type: ChallengeType.memory,
    instruction: 'WHAT WAS NUMBER ${position + 1}?',
    answer: sequence[position],
    sequence: sequence,
    previewSeconds: 2.2 - l * .18,
    responseSeconds: responseTime(l) + .4,
    choices: options.map(Choice.new).toList()..shuffle(r),
  );
}

GeneratedChallenge oddChallenge(Random r, int l) {
  final count = l < 3 ? 9 : (l < 5 ? 12 : 16),
      odd = r.nextInt(l < 3 ? 9 : (l < 5 ? 12 : 16));
  final pair = r.nextBool() ? ['●', '○'] : ['◆', '◇'];
  return GeneratedChallenge(
    type: ChallengeType.odd,
    instruction: 'FIND THE ODD ONE',
    answer: '$odd',
    responseSeconds: responseTime(l) + .3,
    choices: List.generate(count, (i) => Choice(pair[i == odd ? 1 : 0])),
  );
}

GeneratedChallenge mathChallenge(Random r, int l) {
  final a = 2 + r.nextInt(7 + l * 2), b = 1 + r.nextInt(8);
  final operation = r.nextInt(l >= 2 ? 3 : 2);
  final answer = operation == 0
      ? a + b
      : operation == 1
      ? a - b
      : (a % 8 + 2) * b;
  return GeneratedChallenge(
    type: ChallengeType.math,
    instruction: 'SOLVE IT',
    prompt: operation == 0
        ? '$a + $b'
        : operation == 1
        ? '$a − $b'
        : '${a % 8 + 2} × $b',
    answer: '$answer',
    responseSeconds: responseTime(l) + .6,
    choices: numberChoices(r, answer),
  );
}

GeneratedChallenge swipeChallenge(Random r, int l) {
  final d = r.nextInt(4), reversed = l >= 3 && r.nextBool();
  return GeneratedChallenge(
    type: ChallengeType.swipe,
    instruction: '${reversed ? 'RULE REVERSED\n' : ''}SWIPE ${directions[d]}',
    prompt: ['←', '→', '↑', '↓'][d],
    answer: directions[reversed ? d ^ 1 : d],
    responseSeconds: responseTime(l) + (reversed ? .25 : 0),
  );
}

GeneratedChallenge patternChallenge(Random r, int l) {
  final start = 1 + r.nextInt(9), step = 1 + r.nextInt(l + 3);
  final doubling = l >= 3 && r.nextBool();
  final values = List.generate(
    4,
    (i) => doubling ? start * (1 << i) : start + step * i,
  );
  return GeneratedChallenge(
    type: ChallengeType.pattern,
    instruction: 'WHAT COMES NEXT?',
    prompt: '${values.take(3).join('  ·  ')}  ·  ?',
    answer: '${values.last}',
    responseSeconds: responseTime(l) + .6,
    choices: numberChoices(r, values.last),
  );
}

GeneratedChallenge reactionChallenge(Random r, int l) => GeneratedChallenge(
  type: ChallengeType.reaction,
  instruction: 'TAP NOW!',
  answer: 'tap',
  previewSeconds: 1 + r.nextDouble() * 2,
  responseSeconds: responseTime(l),
);

class ChallengeManager {
  final Random random;
  final List<ChallengeType> _bag = [];
  ChallengeType? _last;
  final Map<ChallengeType, ChallengeFactory> factories = {
    ChallengeType.color: colorChallenge,
    ChallengeType.stroop: stroopChallenge,
    ChallengeType.memory: memoryChallenge,
    ChallengeType.odd: oddChallenge,
    ChallengeType.math: mathChallenge,
    ChallengeType.swipe: swipeChallenge,
    ChallengeType.pattern: patternChallenge,
    ChallengeType.reaction: reactionChallenge,
  };
  ChallengeManager({Random? random}) : random = random ?? Random();
  GeneratedChallenge next(int level, {ChallengeType? practice}) {
    if (practice != null) {
      return factories[practice]!(random, level);
    }
    if (_bag.isEmpty) {
      _bag.addAll(factories.keys);
      _bag.shuffle(random);
      if (_bag.last == _last) {
        final first = _bag.removeAt(0);
        _bag.add(first);
      }
    }
    _last = _bag.removeLast();
    return factories[_last]!(random, level);
  }
}
