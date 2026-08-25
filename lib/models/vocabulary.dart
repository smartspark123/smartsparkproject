enum Quarter {
  quarter1,
  quarter2,
  quarter3,
  quarter4,
}

class VocabularyWord {
  final String word;
  final String definition;
  final Quarter quarter;
  final String? example;
  final String? synonym;
  final String? antonym;

  VocabularyWord({
    required this.word,
    required this.definition,
    required this.quarter,
    this.example,
    this.synonym,
    this.antonym,
  });
}

// Grade 6 English Vocabulary Content
class VocabularyContent {
  static List<VocabularyWord> getWordsForQuarter(Quarter quarter) {
    switch (quarter) {
      case Quarter.quarter1:
        return _quarter1Words;
      case Quarter.quarter2:
        return _quarter2Words;
      case Quarter.quarter3:
        return _quarter3Words;
      case Quarter.quarter4:
        return _quarter4Words;
    }
  }

  static List<VocabularyWord> getAllWords() {
    return [
      ..._quarter1Words,
      ..._quarter2Words,
      ..._quarter3Words,
      ..._quarter4Words,
    ];
  }

  // Quarter 1 - Basic Vocabulary, understanding the meaning
  static final List<VocabularyWord> _quarter1Words = [
    VocabularyWord(
      word: 'Abundant',
      definition: 'Existing or available in large quantities; plentiful',
      quarter: Quarter.quarter1,
      example: 'The forest had abundant wildlife.',
      synonym: 'Plentiful',
      antonym: 'Scarce',
    ),
    VocabularyWord(
      word: 'Capacity',
      definition: 'The maximum amount that something can contain',
      quarter: Quarter.quarter1,
      example: 'The stadium has a capacity of 50,000 people.',
      synonym: 'Volume',
      antonym: 'Incapacity',
    ),
    VocabularyWord(
      word: 'Decline',
      definition: 'To become smaller, fewer, or less; decrease',
      quarter: Quarter.quarter1,
      example: 'The company profits declined last year.',
      synonym: 'Decrease',
      antonym: 'Increase',
    ),
    VocabularyWord(
      word: 'Enhance',
      definition: 'To improve the quality, value, or extent of something',
      quarter: Quarter.quarter1,
      example: 'The new software will enhance productivity.',
      synonym: 'Improve',
      antonym: 'Worsen',
    ),
    VocabularyWord(
      word: 'Fundamental',
      definition: 'Forming a necessary base or core; of central importance',
      quarter: Quarter.quarter1,
      example: 'Trust is fundamental to any relationship.',
      synonym: 'Essential',
      antonym: 'Secondary',
    ),
    VocabularyWord(
      word: 'Generate',
      definition: 'To produce or create something',
      quarter: Quarter.quarter1,
      example: 'The power plant generates electricity.',
      synonym: 'Create',
      antonym: 'Destroy',
    ),
    VocabularyWord(
      word: 'Hypothesis',
      definition: 'A proposed explanation or prediction that can be tested',
      quarter: Quarter.quarter1,
      example: 'The scientist formed a hypothesis about the experiment.',
      synonym: 'Theory',
      antonym: 'Fact',
    ),
    VocabularyWord(
      word: 'Innovation',
      definition: 'The action or process of introducing new ideas or methods',
      quarter: Quarter.quarter1,
      example: 'The company is known for its innovation in technology.',
      synonym: 'Novelty',
      antonym: 'Tradition',
    ),
  ];

  // Quarter 2 - Context Clues and Synonyms
  static final List<VocabularyWord> _quarter2Words = [
    VocabularyWord(
      word: 'Analyze',
      definition: 'To examine methodically and in detail the constitution or structure of something',
      quarter: Quarter.quarter2,
      example: 'We need to analyze the data carefully.',
      synonym: 'Examine',
      antonym: 'Ignore',
    ),
    VocabularyWord(
      word: 'Beneficial',
      definition: 'Favorable or advantageous; resulting in good',
      quarter: Quarter.quarter2,
      example: 'Exercise is beneficial for health.',
      synonym: 'Helpful',
      antonym: 'Harmful',
    ),
    VocabularyWord(
      word: 'Comprehend',
      definition: 'To grasp the meaning or nature of something; understand',
      quarter: Quarter.quarter2,
      example: 'It took time to comprehend the complex problem.',
      synonym: 'Understand',
      antonym: 'Misunderstand',
    ),
    VocabularyWord(
      word: 'Distinguish',
      definition: 'To recognize or treat someone or something as different',
      quarter: Quarter.quarter2,
      example: 'Can you distinguish between the twins?',
      synonym: 'Differentiate',
      antonym: 'Confuse',
    ),
    VocabularyWord(
      word: 'Evaluate',
      definition: 'To form an idea of the amount, number, or value of; assess',
      quarter: Quarter.quarter2,
      example: 'We need to evaluate the effectiveness of the program.',
      synonym: 'Assess',
      antonym: 'Guess',
    ),
    VocabularyWord(
      word: 'Formulate',
      definition: 'To create or devise something carefully and methodically',
      quarter: Quarter.quarter2,
      example: 'The team formulated a new strategy.',
      synonym: 'Develop',
      antonym: 'Destroy',
    ),
    VocabularyWord(
      word: 'Interpret',
      definition: 'To explain the meaning of something; make sense of',
      quarter: Quarter.quarter2,
      example: 'The historian interpreted the ancient text.',
      synonym: 'Explain',
      antonym: 'Confuse',
    ),
    VocabularyWord(
      word: 'Justify',
      definition: 'To show or prove to be right or reasonable',
      quarter: Quarter.quarter2,
      example: 'You need to justify your decision.',
      synonym: 'Defend',
      antonym: 'Condemn',
    ),
  ];

  // Quarter 3 - Antonyms and Multiple Meanings
  static final List<VocabularyWord> _quarter3Words = [
    VocabularyWord(
      word: 'Ambiguous',
      definition: 'Open to more than one interpretation; having a double meaning',
      quarter: Quarter.quarter3,
      example: 'The message was ambiguous and unclear.',
      synonym: 'Unclear',
      antonym: 'Clear',
    ),
    VocabularyWord(
      word: 'Coherent',
      definition: '(of an argument, theory, or policy) logical and consistent',
      quarter: Quarter.quarter3,
      example: 'Her presentation was coherent and well-organized.',
      synonym: 'Logical',
      antonym: 'Confused',
    ),
    VocabularyWord(
      word: 'Diverse',
      definition: 'Showing a great deal of variety; very different',
      quarter: Quarter.quarter3,
      example: 'The city has a diverse population.',
      synonym: 'Varied',
      antonym: 'Similar',
    ),
    VocabularyWord(
      word: 'Elaborate',
      definition: 'Involving many careful details; detailed and complicated',
      quarter: Quarter.quarter3,
      example: 'She gave an elaborate explanation of the process.',
      synonym: 'Detailed',
      antonym: 'Simple',
    ),
    VocabularyWord(
      word: 'Feasible',
      definition: 'Possible to do easily or conveniently; likely',
      quarter: Quarter.quarter3,
      example: 'The plan seems feasible given our resources.',
      synonym: 'Possible',
      antonym: 'Impossible',
    ),
    VocabularyWord(
      word: 'Genuine',
      definition: 'Truly what something is said to be; authentic',
      quarter: Quarter.quarter3,
      example: 'The expert confirmed the painting was genuine.',
      synonym: 'Authentic',
      antonym: 'Fake',
    ),
    VocabularyWord(
      word: 'Hypothesis',
      definition: 'A supposition or proposed explanation made on the basis of limited evidence',
      quarter: Quarter.quarter3,
      example: 'The researcher tested her hypothesis through experiments.',
      synonym: 'Theory',
      antonym: 'Fact',
    ),
    VocabularyWord(
      word: 'Intricate',
      definition: 'Very complicated or detailed; having many small parts arranged in a complex way',
      quarter: Quarter.quarter3,
      example: 'The intricate design of the palace amazed visitors.',
      synonym: 'Complex',
      antonym: 'Simple',
    ),
  ];

  // Quarter 4 - Academic and Domain-Specific Words
  static final List<VocabularyWord> _quarter4Words = [
    VocabularyWord(
      word: 'Acquisition',
      definition: 'The learning or developing of a skill, habit, or quality',
      quarter: Quarter.quarter4,
      example: 'Language acquisition happens naturally in children.',
      synonym: 'Learning',
      antonym: 'Loss',
    ),
    VocabularyWord(
      word: 'Bias',
      definition: 'Prejudice in favor of or against one thing, person, or group compared with another',
      quarter: Quarter.quarter4,
      example: 'The reporter tried to avoid bias in the article.',
      synonym: 'Prejudice',
      antonym: 'Impartiality',
    ),
    VocabularyWord(
      word: 'Criterion',
      definition: 'A principle or standard by which something may be judged or decided',
      quarter: Quarter.quarter4,
      example: 'What are the criteria for winning the award?',
      synonym: 'Standard',
      antonym: 'Exception',
    ),
    VocabularyWord(
      word: 'Deduce',
      definition: 'To arrive at a conclusion by reasoning from evidence',
      quarter: Quarter.quarter4,
      example: 'From the clues, we deduced who committed the crime.',
      synonym: 'Infer',
      antonym: 'Assume',
    ),
    VocabularyWord(
      word: 'Empirical',
      definition: 'Based on, concerned with, or verifiable by observation or experience rather than theory or pure logic',
      quarter: Quarter.quarter4,
      example: 'The scientist relied on empirical evidence.',
      synonym: 'Observable',
      antonym: 'Theoretical',
    ),
    VocabularyWord(
      word: 'Fluctuate',
      definition: 'To rise and fall irregularly in number or amount',
      quarter: Quarter.quarter4,
      example: 'Prices fluctuate based on supply and demand.',
      synonym: 'Vary',
      antonym: 'Stabilize',
    ),
    VocabularyWord(
      word: 'Gratuitous',
      definition: 'Uncalled for; lacking good reason; unwarranted',
      quarter: Quarter.quarter4,
      example: 'The movie contained gratuitous violence.',
      synonym: 'Unnecessary',
      antonym: 'Necessary',
    ),
    VocabularyWord(
      word: 'Hypothesize',
      definition: 'To put something forward as a hypothesis',
      quarter: Quarter.quarter4,
      example: 'Scientists hypothesize about the causes of climate change.',
      synonym: 'Propose',
      antonym: 'Prove',
    ),
  ];
}
