class Donation {
  final int id;
  final String donorName;
  final bool isAnonymous;
  final String donationType; // MONEY, GOODS, SERVICE, FOOD
  final double amount;
  final double estimatedValue;
  final String description;
  final String paymentMethod; // CASH, TRANSFER, QRIS
  final int? portionCount;
  final int? activityId;
  final String status; // ACTIVE, CANCELLED
  final String donatedAt;
  final String createdAt;

  Donation({
    required this.id,
    required this.donorName,
    required this.isAnonymous,
    required this.donationType,
    required this.amount,
    required this.estimatedValue,
    required this.description,
    required this.paymentMethod,
    this.portionCount,
    this.activityId,
    required this.status,
    required this.donatedAt,
    required this.createdAt,
  });

  factory Donation.fromJson(Map<String, dynamic> json) {
    return Donation(
      id: json['id'] as int,
      donorName: json['donor_name'] as String? ?? '',
      isAnonymous: json['is_anonymous'] as bool? ?? false,
      donationType: json['donation_type'] as String,
      amount: double.tryParse(json['amount'].toString()) ?? 0,
      estimatedValue: double.tryParse(json['estimated_value'].toString()) ?? 0,
      description: json['description'] as String? ?? '',
      paymentMethod: json['payment_method'] as String? ?? '',
      portionCount: json['portion_count'] as int?,
      activityId: json['activity'] as int?,
      status: json['status'] as String,
      donatedAt: json['donated_at'] as String,
      createdAt: json['created_at'] as String,
    );
  }
}