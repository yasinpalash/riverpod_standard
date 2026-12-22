import 'package:flutter_test/flutter_test.dart';
import 'package:neos_finance/core/utils/formatters/money_formatter.dart';

void main() {
  test('BDT with lakh/crore grouping and 2 decimals (handoff examples)', () {
    expect(MoneyFormatter.bdtAmount(346200), 'BDT 3,46,200.00');
    expect(MoneyFormatter.bdtAmount(124560), 'BDT 1,24,560.00');
    expect(MoneyFormatter.bdtAmount(712400), 'BDT 7,12,400.00');
    expect(MoneyFormatter.bdtAmount(12750), 'BDT 12,750.00');
    expect(MoneyFormatter.bdtAmount(58900), 'BDT 58,900.00');
  });

  test('edges: small, crore, rounding, negative', () {
    expect(MoneyFormatter.bdtAmount(0), 'BDT 0.00');
    expect(MoneyFormatter.bdtAmount(999.999), 'BDT 1,000.00');
    expect(MoneyFormatter.bdtAmount(123456789.5), 'BDT 12,34,56,789.50');
    expect(MoneyFormatter.bdtAmount(-1200), '-BDT 1,200.00');
    expect(MoneyFormatter.lakh('1234567'), '12,34,567');
  });
}
