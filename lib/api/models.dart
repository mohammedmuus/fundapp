class Fund {
  const Fund({
    required this.code,
    required this.name,
    required this.minInitialAmount,
  });

  factory Fund.fromJson(Map<String, dynamic> json) {
    return Fund(
      code: json['code'] as String,
      name: json['name'] as String,
      minInitialAmount: json['min_initial_amount'] as String,
    );
  }

  final String code;
  final String name;

  /// Money stays the exact decimal text from the API, never a double.
  final String minInitialAmount;
}

class Subscription {
  const Subscription({
    required this.id,
    required this.fundCode,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'] as int,
      fundCode: json['fund_code'] as String,
      amount: json['amount'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final int id;
  final String fundCode;
  final String amount;
  final String status;
  final DateTime createdAt;
}

class ResultPage<T> {
  const ResultPage(this.items, {required this.hasNext});

  factory ResultPage.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> item) parse,
  ) {
    final results = json['results'] as List<dynamic>;
    return ResultPage(
      results.map((item) => parse(item as Map<String, dynamic>)).toList(),
      hasNext: json['next'] != null,
    );
  }

  final List<T> items;
  final bool hasNext;
}
