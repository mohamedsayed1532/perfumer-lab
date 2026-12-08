import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/services/lab_web_bridge_service.dart';
import 'package:perfumery_lab/features/utilities/presentation/lab_web_bridge_screen.dart';
import 'package:perfumery_lab/l10n/app_localizations.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';

class _CupertinoUiTestDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoUiTestDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(locale);

  @override
  bool shouldReload(_CupertinoUiTestDelegate old) => false;
}

class _FakeLabWebBridgeNotifier extends LabWebBridgeNotifier {
  final LabWebBridgeState initialState;
  int startCalls = 0;
  int stopCalls = 0;

  _FakeLabWebBridgeNotifier([this.initialState = const LabWebBridgeState()]);

  @override
  LabWebBridgeState build() => initialState;

  @override
  Future<void> start() async {
    startCalls += 1;
    state = const LabWebBridgeState(
      isRunning: true,
      port: 8484,
      urls: ['http://192.168.1.42:8484'],
      pin: '4829',
      connectedClients: 2,
    );
  }

  @override
  Future<void> stop() async {
    stopCalls += 1;
    state = const LabWebBridgeState();
  }
}

Widget _wrapBridgeTest({
  required _FakeLabWebBridgeNotifier notifier,
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    overrides: [
      labWebBridgeProvider.overrideWith(() => notifier),
    ],
    child: CupertinoApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        _CupertinoUiTestDelegate(),
      ],
      home: const LabWebBridgeScreen(),
    ),
  );
}

void main() {
  testWidgets('stopped state shows Start Wi-Fi Bridge and transitions to QR + PIN when started (EN)', (tester) async {
    final notifier = _FakeLabWebBridgeNotifier();
    await tester.pumpWidget(_wrapBridgeTest(notifier: notifier));
    await tester.pumpAndSettle();

    expect(find.text('Start Wi-Fi Bridge'), findsOneWidget);
    expect(find.byType(PrettyQrView), findsNothing);

    await tester.tap(find.text('Start Wi-Fi Bridge'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(notifier.startCalls, 1);
    expect(find.text('http://192.168.1.42:8484'), findsOneWidget);
    expect(find.text('4829'), findsOneWidget);
    expect(find.byType(PrettyQrView), findsOneWidget);
    expect(find.text('Stop Bridge'), findsOneWidget);

    await tester.tap(find.text('Stop Bridge'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(notifier.stopCalls, 1);
    expect(find.text('Start Wi-Fi Bridge'), findsOneWidget);
  });

  testWidgets('renders Arabic RTL layout cleanly and cleans up on dispose', (tester) async {
    final notifier = _FakeLabWebBridgeNotifier(
      const LabWebBridgeState(
        isRunning: true,
        port: 8484,
        urls: ['http://192.168.1.55:8484'],
        pin: '1357',
        connectedClients: 1,
      ),
    );
    await tester.pumpWidget(
      _wrapBridgeTest(notifier: notifier, locale: const Locale('ar')),
    );
    await tester.pumpAndSettle();

    expect(find.text('جسر المختبر عبر Wi-Fi'), findsNWidgets(2));
    expect(find.text('http://192.168.1.55:8484'), findsOneWidget);
    expect(find.text('1357'), findsOneWidget);
    expect(find.text('إيقاف الجسر'), findsOneWidget);

    // Unmount screen cleanly without MissingPluginException from WakelockPlus.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
