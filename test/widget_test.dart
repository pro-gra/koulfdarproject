import 'package:flutter_test/flutter_test.dart';
import 'package:koulfdarproject/core/utils/localized_text.dart';

void main() {
  test('localized text resolves all supported languages', () {
    const value = LocalizedText('Homemade', 'Fait maison', 'ديال الدار');
    expect(value.en, 'Homemade');
    expect(value.fr, 'Fait maison');
    expect(value.ar, 'ديال الدار');
  });
}
