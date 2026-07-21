extension NumExtensions on num {
  String get toCurrencyString => '\$${toStringAsFixed(2)}';

  String get toCompactString {
    if (this >= 1000000) {
      return '${(this / 1000000).toStringAsFixed(1)}M';
    } else if (this >= 1000) {
      return '${(this / 1000).toStringAsFixed(1)}K';
    }
    return toString();
  }
}
