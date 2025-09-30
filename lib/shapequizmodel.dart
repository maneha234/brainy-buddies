class ShapeQuizModel {
  final String image;       // original shape image (left side)
  final String answerImage; // outline/target shape (right side)

  ShapeQuizModel({
    required this.image,
    required this.answerImage,
  });

  factory ShapeQuizModel.fromMap(Map<dynamic, dynamic> map) {
    return ShapeQuizModel(
      image: map['image'] ?? '',
      answerImage: map['answerImage'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'image': image,
      'answerImage': answerImage,
    };
  }
}
