class HistoryItem {
  final String expression;
  final String result;

  HistoryItem(this.expression, this.result);

  Map<String, dynamic> toJson() => {'expression': expression, 'result': result};

  factory HistoryItem.fromJson(Map<String, dynamic> json) =>
      HistoryItem(json['expression'], json['result']);
}
