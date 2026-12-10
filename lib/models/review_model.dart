class Review {
  final String merchantId;
  final String productId;
  final String customerId;
  final double rating;
  final String review;
  final DateTime date;

  Review({
    required this.merchantId,
    required this.productId,
    required this.customerId,
    required this.rating,
    required this.review,
    required this.date
  });

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      merchantId: map['merchantId'],
      productId: map['productId'],
      customerId: map['customerId'],
      rating: map['rating'],
      review: map['review'],
      date: DateTime.parse(map['date']),
    );
  }
}