/// 生存降维测验题目模型
///
/// 以中文生存场景为题干，选项为 Ogden 词组组合的英文表达。
class SurvivalQuizQuestion {
  final String scenarioCn; // 中文场景描述（题干）
  final List<String> options; // 4 个 Ogden 词组选项
  final int correctIndex; // 正确答案索引
  final String explanation; // 正确答案的场景解析（答错后显示）

  const SurvivalQuizQuestion({
    required this.scenarioCn,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

/// 预设生存降维题库
///
/// 覆盖酒店、餐厅、交通、海关、购物等常见出行场景，共 12 道题。
const List<SurvivalQuizQuestion> kSurvivalQuizBank = [
  // ── 酒店场景 ──────────────────────────────────────────────────
  SurvivalQuizQuestion(
    scenarioCn: '在国外住酒店，你想取消房间预订，但不会说 "cancellation"，应该怎么表达？',
    options: [
      'I do not want the room now.',
      'Give me money back.',
      'I go away from hotel.',
      'Room is not good.',
    ],
    correctIndex: 0,
    explanation:
        '"I do not want the room now." 是最地道的 Ogden 降维表达，直接说明意图，前台完全能理解。',
  ),
  SurvivalQuizQuestion(
    scenarioCn: '酒店房间的空调坏了，你想让前台派人来修，但不会说 "repair" 或 "maintenance"，怎么说？',
    options: [
      'Cold machine is not working. Can you send someone?',
      'Air is broken. Fix it.',
      'I need cold. Come here.',
      'Room has problem with air.',
    ],
    correctIndex: 0,
    explanation:
        '"Cold machine is not working. Can you send someone?" 用 Ogden 小词清楚描述了问题和请求。',
  ),
  SurvivalQuizQuestion(
    scenarioCn: '你想延迟退房到下午两点，但不会说 "late checkout"，怎么表达？',
    options: [
      'I want to keep the room until two in the afternoon.',
      'I stay more time in room.',
      'Give me more hours.',
      'Not go out now, later.',
    ],
    correctIndex: 0,
    explanation:
        '"I want to keep the room until two in the afternoon." 用 "keep" 这个黄金词完美替代了 "late checkout"。',
  ),

  // ── 餐厅场景 ──────────────────────────────────────────────────
  SurvivalQuizQuestion(
    scenarioCn: '在餐厅，你对某道菜过敏，想告诉服务员不要放坚果，但不会说 "allergy" 或 "nuts"，怎么说？',
    options: [
      'Please do not put hard seeds in my food. They make me ill.',
      'No seeds food please.',
      'I cannot eat some things.',
      'Food without small hard things.',
    ],
    correctIndex: 0,
    explanation:
        '"hard seeds" 是对坚果的 Ogden 降维描述，"make me ill" 清楚表达了过敏的后果，服务员会明白。',
  ),
  SurvivalQuizQuestion(
    scenarioCn: '餐厅上错菜了，你想让服务员换一道，但不会说 "wrong order" 或 "replace"，怎么说？',
    options: [
      'This is not what I asked for. Can I have the right one?',
      'Wrong food. Change it.',
      'I want other food.',
      'This food is not mine.',
    ],
    correctIndex: 0,
    explanation:
        '"This is not what I asked for." 用简单的 Ogden 词清楚说明了问题，"Can I have the right one?" 礼貌地提出了请求。',
  ),
  SurvivalQuizQuestion(
    scenarioCn: '你想打包剩菜带走，但不会说 "doggy bag" 或 "takeaway box"，怎么说？',
    options: [
      'Can I take the rest of my food with me?',
      'Put food in bag for me.',
      'I want food to go.',
      'Give me box for food.',
    ],
    correctIndex: 0,
    explanation:
        '"Can I take the rest of my food with me?" 用 "take" 和 "rest" 这两个 Ogden 词完美表达了打包的意思。',
  ),

  // ── 交通场景 ──────────────────────────────────────────────────
  SurvivalQuizQuestion(
    scenarioCn: '你在机场迷路了，想问工作人员去登机口的路，但不会说 "boarding gate" 或 "terminal"，怎么说？',
    options: [
      'Where do I go to get on the plane?',
      'Where is plane door?',
      'How to go to fly?',
      'Show me where plane is.',
    ],
    correctIndex: 0,
    explanation:
        '"Where do I go to get on the plane?" 用 "get on" 这个黄金词组完美替代了 "boarding gate"，简单直接。',
  ),
  SurvivalQuizQuestion(
    scenarioCn:
        '你的行李在传送带上没有出现，想向工作人员报告行李丢失，但不会说 "lost luggage" 或 "baggage claim"，怎么说？',
    options: [
      'My bags did not come out. I cannot find them.',
      'Bags are lost. Help me.',
      'Where are my things?',
      'My bags not here.',
    ],
    correctIndex: 0,
    explanation:
        '"My bags did not come out." 用最简单的 Ogden 词描述了行李未出现的事实，工作人员立刻能明白。',
  ),

  // ── 海关场景 ──────────────────────────────────────────────────
  SurvivalQuizQuestion(
    scenarioCn: '海关官员问你来这个国家的目的，你想说是来旅游的，但不会说 "tourism" 或 "sightseeing"，怎么说？',
    options: [
      'I am here to see the country and have a good time.',
      'I come for looking around.',
      'I am tourist here.',
      'I want to see things.',
    ],
    correctIndex: 0,
    explanation:
        '"I am here to see the country and have a good time." 用 Ogden 小词完整表达了旅游的目的，自然流畅。',
  ),
  SurvivalQuizQuestion(
    scenarioCn:
        '海关要求你申报携带的物品，你想说只有个人用品，但不会说 "personal belongings" 或 "declare"，怎么说？',
    options: [
      'I only have things for my own use.',
      'My things are for me only.',
      'I have personal items.',
      'Nothing to say about my things.',
    ],
    correctIndex: 0,
    explanation:
        '"I only have things for my own use." 用 "things" 和 "own use" 完美替代了 "personal belongings"，清晰无歧义。',
  ),

  // ── 购物场景 ──────────────────────────────────────────────────
  SurvivalQuizQuestion(
    scenarioCn: '你买的东西回家发现有质量问题，想去退货，但不会说 "refund" 或 "defective"，怎么说？',
    options: [
      'This thing I got from you is broken. I want my money back.',
      'Bad thing. Give money.',
      'I want return this.',
      'Product is not good. Refund.',
    ],
    correctIndex: 0,
    explanation:
        '"This thing I got from you is broken. I want my money back." 用 "broken" 和 "money back" 完整表达了退货退款的诉求。',
  ),
  SurvivalQuizQuestion(
    scenarioCn: '你想问店员某件商品是否有更小的尺码，但不会说 "size" 或 "smaller"，怎么说？',
    options: [
      'Do you have this in a smaller one?',
      'I need little size.',
      'This is too big. Other?',
      'Have you got small one?',
    ],
    correctIndex: 0,
    explanation:
        '"Do you have this in a smaller one?" 用 "smaller" 这个 Ogden 词（small 的比较级）简洁地询问了尺码问题。',
  ),
];
