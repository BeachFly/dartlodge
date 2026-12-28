import 'package:dart_lodge/core/feedback/contact_email.dart';
import 'package:dart_lodge/core/feedback/contact_us.dart';
import 'package:dart_lodge/l10n/gen/app_localizations.dart';
import 'package:dart_lodge/l10n/supported_locales.dart';
import 'package:material_ui/material_ui.dart' as material_ui
    show GlobalMaterialLocalizations;
import 'package:flutter/material.dart' as flutter_material;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('contactMailtoUri', () {
    test('targets the project address with a versioned subject', () {
      final uri = contactMailtoUri(version: '1.2.3');
      expect(uri.scheme, 'mailto');
      expect(uri.path, kDartLodgeContactEmail);
      expect(uri.toString(),
          'mailto:dartlodge@gmail.com?subject=Double%20Bull%20feedback%20(v1.2.3)');
    });

    test('omits the version when it is unknown', () {
      expect(contactMailtoUri().toString(),
          'mailto:dartlodge@gmail.com?subject=Double%20Bull%20feedback');
    });
  });

  group('openContactEmail', () {
    String? clipboard;

    setUp(() {
      clipboard = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String?;
        }
        return null;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    Future<void> tapWith(WidgetTester tester, UriLauncher launcher) async {
      await tester.pumpWidget(flutter_material.MaterialApp(
        locale: const flutter_material.Locale('en'),
        localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        ...material_ui.GlobalMaterialLocalizations.delegates,
      ],
        supportedLocales: kSupportedLocales,
        home: flutter_material.Scaffold(
          body: flutter_material.Builder(
            builder: (context) => flutter_material.TextButton(
              onPressed: () =>
                  openContactEmail(context, version: '1.0.0', launcher: launcher),
              child: const flutter_material.Text('go'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
    }

    testWidgets('opens the mail app and copies nothing on success',
        (tester) async {
      Uri? launched;
      await tapWith(tester, (uri) async {
        launched = uri;
        return true;
      });
      expect(launched, contactMailtoUri(version: '1.0.0'));
      expect(clipboard, isNull);
      expect(find.text('No e-mail app found. Address copied.'), findsNothing);
    });

    testWidgets('falls back to copying the address when no mail app opens',
        (tester) async {
      await tapWith(tester, (_) async => false);
      expect(clipboard, kDartLodgeContactEmail);
      expect(find.text('No e-mail app found. Address copied.'), findsOneWidget);
    });

    testWidgets('falls back to copying the address when launching throws',
        (tester) async {
      await tapWith(tester, (_) async => throw PlatformException(code: 'x'));
      expect(clipboard, kDartLodgeContactEmail);
      expect(find.text('No e-mail app found. Address copied.'), findsOneWidget);
    });
  });
}
