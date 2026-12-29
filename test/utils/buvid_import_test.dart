import 'package:PiliPlus/utils/buvid_import.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BuvidImport.parse', () {
    test('extracts Buvid from official diagnostic text', () {
      const text =
          'Manufacturer:Xiaomi\nBrand:Redmi\nModel:23127PN0CC\n'
          'VersionName:9.25.0\nMid:12345\nBuvid:XY6CBD464C1BC5767CE40A77F12B89222B6E7\n';
      expect(
        BuvidImport.parse(text),
        'XY6CBD464C1BC5767CE40A77F12B89222B6E7',
      );
    });

    test('accepts full-width colon and base64 chars', () {
      expect(
        BuvidImport.parse(
          'Buvid：C8F85993-0459-13C1-8074-4B11FBB82792-026122913-eIiOxGCXogZq2pOmeK/jBg==',
        ),
        'C8F85993-0459-13C1-8074-4B11FBB82792-026122913-eIiOxGCXogZq2pOmeK/jBg==',
      );
    });

    test('returns null when no Buvid line exists', () {
      expect(BuvidImport.parse('Manufacturer:Xiaomi\nMid:1\n'), isNull);
      expect(BuvidImport.parse(''), isNull);
      expect(BuvidImport.parse('local_buvid:XX123'), isNull);
    });
  });
}
