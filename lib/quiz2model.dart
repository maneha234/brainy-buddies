class CountingItems {
  final String question;
  final String number;
  final String image;
  final List<String> options;
  final String correctAnswer;

  CountingItems({
    required this.question,
    required this.number,
    required this.image,
    required this.options,
    required this.correctAnswer,
  });

  factory CountingItems.fromMap(Map<String, dynamic> map) {
    return CountingItems(
      question: map['question'] ?? '',
      number: map['number'] ?? '1',
      image: map['image'] ?? '',
      options: List<String>.from(map['options'] ?? []),
      correctAnswer: map['correctAnswer'] ?? '',
    );
  }
}