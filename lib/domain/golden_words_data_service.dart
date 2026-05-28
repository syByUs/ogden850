import 'word.dart';

/// 黄金18词静态数据服务
///
/// 为 Ogden 850 词中的 18 个核心动词注入词块搭配（combinations）
/// 和降维替换词（advancedReplacements）数据。
/// 所有数据以静态 Dart 代码内置，无需网络请求。
class GoldenWordsDataService {
  GoldenWordsDataService._();

  /// 黄金18核心动词集合
  static const Set<String> goldenWords = {
    'make',
    'get',
    'give',
    'take',
    'come',
    'go',
    'send',
    'put',
    'seem',
    'let',
    'keep',
    'have',
    'do',
    'be',
    'say',
    'see',
    'know',
    'think',
  };

  // ── 词块数据 ──────────────────────────────────────────────────

  static const Map<String, List<WordCombination>> _combinations = {
    'make': [
      WordCombination(
        phrase: 'make up',
        meaning: '编造；化妆；和好',
        exampleEn: 'Do not make up stories.',
        exampleCn: '不要编故事。',
      ),
      WordCombination(
        phrase: 'make out',
        meaning: '理解；辨认',
        exampleEn: 'I cannot make out what he said.',
        exampleCn: '我听不懂他说的话。',
      ),
      WordCombination(
        phrase: 'make do',
        meaning: '将就；凑合',
        exampleEn: 'We will make do with what we have.',
        exampleCn: '我们用现有的东西凑合吧。',
      ),
      WordCombination(
        phrase: 'make sense',
        meaning: '有意义；讲得通',
        exampleEn: 'This does not make sense to me.',
        exampleCn: '这对我来说没有意义。',
      ),
    ],
    'get': [
      WordCombination(
        phrase: 'get back',
        meaning: '取回；回来',
        exampleEn: 'I need to get back my bag.',
        exampleCn: '我需要取回我的包。',
      ),
      WordCombination(
        phrase: 'get out',
        meaning: '出去；离开',
        exampleEn: 'Please get out of the way.',
        exampleCn: '请让开。',
      ),
      WordCombination(
        phrase: 'get on',
        meaning: '上车；进展',
        exampleEn: 'How are you getting on?',
        exampleCn: '你进展如何？',
      ),
      WordCombination(
        phrase: 'get over',
        meaning: '克服；恢复',
        exampleEn: 'She got over her fear.',
        exampleCn: '她克服了恐惧。',
      ),
    ],
    'give': [
      WordCombination(
        phrase: 'give up',
        meaning: '放弃',
        exampleEn: 'Do not give up so quickly.',
        exampleCn: '不要这么快就放弃。',
      ),
      WordCombination(
        phrase: 'give back',
        meaning: '归还',
        exampleEn: 'Please give back my book.',
        exampleCn: '请把我的书还给我。',
      ),
      WordCombination(
        phrase: 'give out',
        meaning: '分发；耗尽',
        exampleEn: 'They gave out free food.',
        exampleCn: '他们分发了免费食物。',
      ),
    ],
    'take': [
      WordCombination(
        phrase: 'take back',
        meaning: '取消；收回',
        exampleEn: 'I want to take back my order.',
        exampleCn: '我想取消我的订单。',
      ),
      WordCombination(
        phrase: 'take off',
        meaning: '起飞；脱下',
        exampleEn: 'The plane will take off soon.',
        exampleCn: '飞机很快就要起飞了。',
      ),
      WordCombination(
        phrase: 'take out',
        meaning: '取出；外带',
        exampleEn: 'Can I take this out?',
        exampleCn: '我可以打包带走吗？',
      ),
      WordCombination(
        phrase: 'take care',
        meaning: '照顾；小心',
        exampleEn: 'Take care of yourself.',
        exampleCn: '照顾好自己。',
      ),
    ],
    'come': [
      WordCombination(
        phrase: 'come back',
        meaning: '回来',
        exampleEn: 'Please come back later.',
        exampleCn: '请稍后再来。',
      ),
      WordCombination(
        phrase: 'come out',
        meaning: '出来；出版',
        exampleEn: 'When will it come out?',
        exampleCn: '什么时候出来？',
      ),
      WordCombination(
        phrase: 'come in',
        meaning: '进来',
        exampleEn: 'Please come in and sit down.',
        exampleCn: '请进来坐下。',
      ),
    ],
    'go': [
      WordCombination(
        phrase: 'go on',
        meaning: '继续；发生',
        exampleEn: 'What is going on here?',
        exampleCn: '这里发生了什么？',
      ),
      WordCombination(
        phrase: 'go back',
        meaning: '回去',
        exampleEn: 'I need to go back to my room.',
        exampleCn: '我需要回到我的房间。',
      ),
      WordCombination(
        phrase: 'go out',
        meaning: '出去；熄灭',
        exampleEn: 'Let us go out for food.',
        exampleCn: '我们出去吃东西吧。',
      ),
    ],
    'send': [
      WordCombination(
        phrase: 'send back',
        meaning: '退回；寄回',
        exampleEn: 'I need to send this back.',
        exampleCn: '我需要把这个退回去。',
      ),
      WordCombination(
        phrase: 'send out',
        meaning: '发出；派遣',
        exampleEn: 'They sent out a message.',
        exampleCn: '他们发出了一条消息。',
      ),
      WordCombination(
        phrase: 'send for',
        meaning: '派人去取；召唤',
        exampleEn: 'Please send for a doctor.',
        exampleCn: '请叫医生来。',
      ),
    ],
    'put': [
      WordCombination(
        phrase: 'put off',
        meaning: '推迟',
        exampleEn: 'Do not put off what you can do today.',
        exampleCn: '今天能做的事不要推迟。',
      ),
      WordCombination(
        phrase: 'put on',
        meaning: '穿上；戴上',
        exampleEn: 'Put on your coat, it is cold.',
        exampleCn: '穿上外套，天冷了。',
      ),
      WordCombination(
        phrase: 'put down',
        meaning: '放下；记下',
        exampleEn: 'Put down your name here.',
        exampleCn: '在这里写下你的名字。',
      ),
      WordCombination(
        phrase: 'put out',
        meaning: '熄灭；伸出',
        exampleEn: 'Put out the fire quickly.',
        exampleCn: '快把火扑灭。',
      ),
    ],
    'seem': [
      WordCombination(
        phrase: 'seem like',
        meaning: '看起来像',
        exampleEn: 'It seems like a good idea.',
        exampleCn: '这看起来是个好主意。',
      ),
      WordCombination(
        phrase: 'seem to be',
        meaning: '似乎是',
        exampleEn: 'He seems to be lost.',
        exampleCn: '他似乎迷路了。',
      ),
      WordCombination(
        phrase: 'not seem right',
        meaning: '感觉不对',
        exampleEn: 'This does not seem right.',
        exampleCn: '这感觉不对。',
      ),
    ],
    'let': [
      WordCombination(
        phrase: 'let go',
        meaning: '放开；放弃',
        exampleEn: 'Let go of my hand.',
        exampleCn: '放开我的手。',
      ),
      WordCombination(
        phrase: 'let in',
        meaning: '让进入',
        exampleEn: 'Please let me in.',
        exampleCn: '请让我进去。',
      ),
      WordCombination(
        phrase: 'let know',
        meaning: '告知',
        exampleEn: 'Let me know when you arrive.',
        exampleCn: '到了告诉我。',
      ),
    ],
    'keep': [
      WordCombination(
        phrase: 'keep on',
        meaning: '继续',
        exampleEn: 'Keep on trying.',
        exampleCn: '继续努力。',
      ),
      WordCombination(
        phrase: 'keep out',
        meaning: '不让进入',
        exampleEn: 'Keep out of this room.',
        exampleCn: '不要进这个房间。',
      ),
      WordCombination(
        phrase: 'keep back',
        meaning: '保留；退后',
        exampleEn: 'Keep back from the edge.',
        exampleCn: '离边缘远一点。',
      ),
    ],
    'have': [
      WordCombination(
        phrase: 'have on',
        meaning: '穿着；戴着',
        exampleEn: 'What do you have on today?',
        exampleCn: '你今天穿什么？',
      ),
      WordCombination(
        phrase: 'have out',
        meaning: '摊牌；解决',
        exampleEn: 'Let us have it out now.',
        exampleCn: '我们现在把话说清楚吧。',
      ),
      WordCombination(
        phrase: 'have to',
        meaning: '必须',
        exampleEn: 'I have to go now.',
        exampleCn: '我现在必须走了。',
      ),
    ],
    'do': [
      WordCombination(
        phrase: 'do without',
        meaning: '没有…也行',
        exampleEn: 'We can do without sugar.',
        exampleCn: '我们可以不用糖。',
      ),
      WordCombination(
        phrase: 'do over',
        meaning: '重做',
        exampleEn: 'Please do this over again.',
        exampleCn: '请重新做一遍。',
      ),
      WordCombination(
        phrase: 'do away with',
        meaning: '废除；去掉',
        exampleEn: 'We should do away with this rule.',
        exampleCn: '我们应该废除这条规定。',
      ),
    ],
    'be': [
      WordCombination(
        phrase: 'be about to',
        meaning: '即将',
        exampleEn: 'I am about to leave.',
        exampleCn: '我即将离开。',
      ),
      WordCombination(
        phrase: 'be up to',
        meaning: '取决于；在做',
        exampleEn: 'It is up to you.',
        exampleCn: '由你决定。',
      ),
      WordCombination(
        phrase: 'be out of',
        meaning: '用完；缺少',
        exampleEn: 'We are out of water.',
        exampleCn: '我们的水用完了。',
      ),
    ],
    'say': [
      WordCombination(
        phrase: 'say so',
        meaning: '这么说',
        exampleEn: 'If you say so.',
        exampleCn: '如果你这么说的话。',
      ),
      WordCombination(
        phrase: 'say again',
        meaning: '再说一遍',
        exampleEn: 'Can you say that again?',
        exampleCn: '你能再说一遍吗？',
      ),
      WordCombination(
        phrase: 'have a say',
        meaning: '有发言权',
        exampleEn: 'Everyone should have a say.',
        exampleCn: '每个人都应该有发言权。',
      ),
    ],
    'see': [
      WordCombination(
        phrase: 'see to',
        meaning: '负责；处理',
        exampleEn: 'I will see to it.',
        exampleCn: '我来处理这件事。',
      ),
      WordCombination(
        phrase: 'see off',
        meaning: '送行',
        exampleEn: 'We went to see him off.',
        exampleCn: '我们去送他。',
      ),
      WordCombination(
        phrase: 'see through',
        meaning: '看穿；坚持到底',
        exampleEn: 'I can see through your plan.',
        exampleCn: '我能看穿你的计划。',
      ),
    ],
    'know': [
      WordCombination(
        phrase: 'know about',
        meaning: '了解；知道关于',
        exampleEn: 'Do you know about this place?',
        exampleCn: '你了解这个地方吗？',
      ),
      WordCombination(
        phrase: 'know of',
        meaning: '听说过',
        exampleEn: 'I know of a good place to eat.',
        exampleCn: '我知道一个吃饭的好地方。',
      ),
      WordCombination(
        phrase: 'let know',
        meaning: '告知',
        exampleEn: 'Let me know if you need help.',
        exampleCn: '如果需要帮助请告诉我。',
      ),
    ],
    'think': [
      WordCombination(
        phrase: 'think over',
        meaning: '仔细考虑',
        exampleEn: 'Let me think it over.',
        exampleCn: '让我仔细考虑一下。',
      ),
      WordCombination(
        phrase: 'think out',
        meaning: '想清楚；想出',
        exampleEn: 'Think out a plan first.',
        exampleCn: '先想出一个计划。',
      ),
      WordCombination(
        phrase: 'think of',
        meaning: '想到；认为',
        exampleEn: 'What do you think of this?',
        exampleCn: '你觉得这个怎么样？',
      ),
    ],
  };

  // ── 降维替换词数据 ────────────────────────────────────────────

  static const Map<String, List<String>> _advancedReplacements = {
    'make': ['create', 'produce', 'manufacture', 'construct', 'fabricate'],
    'get': ['obtain', 'acquire', 'receive', 'retrieve', 'procure'],
    'give': ['provide', 'donate', 'present', 'offer', 'supply'],
    'take': ['seize', 'grasp', 'capture', 'obtain', 'acquire'],
    'come': ['arrive', 'approach', 'appear', 'emerge', 'advance'],
    'go': ['proceed', 'depart', 'travel', 'move', 'advance'],
    'send': ['dispatch', 'transmit', 'forward', 'deliver', 'convey'],
    'put': ['place', 'position', 'locate', 'deposit', 'postpone'],
    'seem': ['appear', 'look', 'feel', 'sound', 'resemble'],
    'let': ['allow', 'permit', 'enable', 'authorize', 'release'],
    'keep': ['maintain', 'retain', 'preserve', 'sustain', 'continue'],
    'have': ['possess', 'own', 'hold', 'contain', 'experience'],
    'do': ['perform', 'execute', 'accomplish', 'complete', 'achieve'],
    'be': ['exist', 'remain', 'become', 'represent', 'constitute'],
    'say': ['state', 'declare', 'express', 'mention', 'announce'],
    'see': ['observe', 'notice', 'perceive', 'witness', 'detect'],
    'know': ['understand', 'recognize', 'comprehend', 'realize', 'identify'],
    'think': ['consider', 'believe', 'suppose', 'assume', 'contemplate'],
  };

  // ── 公开方法 ──────────────────────────────────────────────────

  /// 为词汇列表注入黄金词数据
  ///
  /// 返回新列表，黄金18词的 [Word.isGolden18]、[Word.combinations]、
  /// [Word.advancedReplacements] 字段已填充数据；非黄金词保持不变。
  static List<Word> enrich(List<Word> words) {
    return words.map((word) {
      final key = word.w.toLowerCase();
      if (!goldenWords.contains(key)) return word;
      return word.copyWith(
        isGolden18: true,
        combinations: _combinations[key] ?? [],
        advancedReplacements: _advancedReplacements[key] ?? [],
      );
    }).toList();
  }

  /// 获取某个黄金词的词块搭配列表
  ///
  /// 若该词不是黄金词，返回空列表。
  static List<WordCombination> getCombinations(String word) {
    return _combinations[word.toLowerCase()] ?? [];
  }

  /// 获取某个黄金词的降维替换词列表
  ///
  /// 若该词不是黄金词，返回空列表。
  static List<String> getAdvancedReplacements(String word) {
    return _advancedReplacements[word.toLowerCase()] ?? [];
  }
}
