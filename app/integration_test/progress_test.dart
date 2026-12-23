import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:robofix/wiring/phone_storage.dart';

/// The phone's real storage.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a text is kept, replaced and removed', (tester) async {
    const key = 'robofix.test';
    final storage = PhoneStorage();
    addTearDown(() => storage.remove(key));
    expect(await storage.read(key), isNull);
    await storage.write(key, '{"الاسم": "بولت"}');
    expect(await PhoneStorage().read(key), '{"الاسم": "بولت"}');
    await storage.write(key, 'two');
    expect(await PhoneStorage().read(key), 'two');
    await storage.remove(key);
    expect(await PhoneStorage().read(key), isNull);
  });
}
