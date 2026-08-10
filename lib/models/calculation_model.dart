class CalculationModel {
  final String fromDate;
  final String toDate;
  final String timePeriod;
  final String interestRate;
  final double principal;
  final double interestEarned;
  final double totalAmount;
  final String englishWords;
  final String nepaliWords;
  final String dateType;

  CalculationModel({
    required this.fromDate,
    required this.toDate,
    required this.timePeriod,
    required this.interestRate,
    required this.principal,
    required this.interestEarned,
    required this.totalAmount,
    required this.englishWords,
    required this.nepaliWords,
    required this.dateType,
  });

  // Convert object to JSON
  Map<String, dynamic> toJson() {
    return {
      'fromDate': fromDate,
      'toDate': toDate,
      'timePeriod': timePeriod,
      'interestRate': interestRate,
      'principal': principal,
      'interestEarned': interestEarned,
      'totalAmount': totalAmount,
      'englishWords': englishWords,
      'nepaliWords': nepaliWords,
      'dateType': dateType,
    };
  }

  // Convert JSON to object
  factory CalculationModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return CalculationModel(
      fromDate: json['fromDate'] ?? '',
      toDate: json['toDate'] ?? '',
      timePeriod: json['timePeriod'] ?? '',
      interestRate: json['interestRate'] ?? '',
      principal:
          (json['principal'] ?? 0).toDouble(),
      interestEarned:
          (json['interestEarned'] ?? 0).toDouble(),
      totalAmount:
          (json['totalAmount'] ?? 0).toDouble(),
      englishWords:
          json['englishWords'] ?? '',
      nepaliWords:
          json['nepaliWords'] ?? '',
      dateType:
          json['dateType'] ?? 'BS',
    );
  }
}