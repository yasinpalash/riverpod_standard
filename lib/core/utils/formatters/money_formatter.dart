/// Money as the handoff shows it: `BDT 3,46,200.00`: the currency code (Nunito
/// has no ৳ glyph), South-Asian lakh/crore grouping, always 2 decimals.
class MoneyFormatter {
  MoneyFormatter._();

  static const String bdt = 'BDT';

  /// `1234567.5` → `BDT 12,34,567.50`; negatives → `-BDT 1,200.00`.
  static String bdtAmount(num amount, {String currency = bdt}) {
    final negative = amount < 0;
    final fixed = amount.abs().toStringAsFixed(2);
    final dot = fixed.indexOf('.');
    final grouped = lakh(fixed.substring(0, dot));
    return '${negative ? '-' : ''}$currency $grouped${fixed.substring(dot)}';
  }

  /// Groups whole digits as 12,34,56,789 (last three, then twos).
  static String lakh(String digits) {
    if (digits.length <= 3) return digits;
    final head = digits.substring(0, digits.length - 3);
    final tail = digits.substring(digits.length - 3);
    final parts = <String>[];
    for (var end = head.length; end > 0; end -= 2) {
      parts.insert(0, head.substring(end - 2 < 0 ? 0 : end - 2, end));
    }
    return '${parts.join(',')},$tail';
  }
}
