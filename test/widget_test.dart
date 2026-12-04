import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_sud_flutter/main.dart';
import 'package:hello_sud_flutter/game_page.dart';

void main() {
  testWidgets('game list and editable room ID are displayed', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MyApp()));
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.byType(ListTile), findsWidgets);
    await tester.enterText(find.byType(TextFormField), '10000');
    expect(find.text('10000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('game controls fit a narrow screen', (tester) async {
    tester.view.physicalSize = const Size(720, 1560);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final messenger = tester.binding.defaultBinaryMessenger;
    const sdkChannel = MethodChannel('sud_gi_plugin');
    messenger.setMockMethodCallHandler(sdkChannel, (call) async {
      if (call.method == 'getVersion') return '3.0.0.1317';
      if (call.method == 'getVersionAlias') return 'v3.0.0.1317-op';
      return {
        'retCode': -1,
        'retMsg': 'SDK is not initialized in layout tests',
      };
    });
    messenger.setMockMethodCallHandler(
      SystemChannels.platform_views,
      (_) async => null,
    );
    addTearDown(() {
      messenger.setMockMethodCallHandler(sdkChannel, null);
      messenger.setMockMethodCallHandler(SystemChannels.platform_views, null);
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: GamePage(userId: 'test-user', roomId: 'test-room', gameId: '1'),
      ),
    );
    await tester.pump();
    expect(find.text('Load Game'), findsOneWidget);
    expect(find.text('Destroy Game'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
  testWidgets('leaving during SDK initialization cancels the pending load', (
    tester,
  ) async {
    final initResult = Completer<Map<String, dynamic>>();
    final calls = _mockNativeSDK(tester, initialization: initResult.future);
    var loginRequests = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: _ControlledGamePage(
          login: () async {
            loginRequests++;
            return 'test-code';
          },
        ),
      ),
    );
    await tester.pump();
    expect(calls.where((call) => call.method == 'initSDK'), hasLength(1));

    await tester.pumpWidget(const SizedBox.shrink());
    initResult.complete({'retCode': 0, 'retMsg': 'success'});
    await tester.pump();

    expect(loginRequests, 0);
    expect(calls.where((call) => call.method == 'loadGame'), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('destroy and reload discard the previous pending login', (
    tester,
  ) async {
    final calls = _mockNativeSDK(tester);
    final logins = <Completer<String?>>[];
    await tester.pumpWidget(
      MaterialApp(
        home: _ControlledGamePage(
          login: () {
            final login = Completer<String?>();
            logins.add(login);
            return login.future;
          },
        ),
      ),
    );
    await tester.pump();
    expect(logins, hasLength(1));

    await tester.tap(find.text('Destroy Game'));
    await tester.pump();
    await tester.tap(find.text('Load Game'));
    await tester.pump();
    expect(logins, hasLength(2));
    logins[1].complete('current-code');
    await tester.pump();
    logins[0].complete('stale-code');
    await tester.pump();

    final loads = calls.where((call) => call.method == 'loadGame').toList();
    expect(loads, hasLength(1));
    expect(loads.single.arguments['code'], 'current-code');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('destroy discards an in-flight code refresh', (tester) async {
    final calls = _mockNativeSDK(tester);
    final initialLogin = Completer<String?>();
    final refresh = Completer<String?>();
    var loginRequests = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: _ControlledGamePage(
          login: () {
            loginRequests++;
            return loginRequests == 1 ? initialLogin.future : refresh.future;
          },
        ),
      ),
    );
    await tester.pump();
    initialLogin.complete('initial-code');
    await tester.pump();
    expect(calls.where((call) => call.method == 'loadGame'), hasLength(1));
    final state = tester.state<GamePageState>(find.byType(_ControlledGamePage));
    state.processOnExpireCode();
    expect(loginRequests, 2);

    await tester.tap(find.text('Destroy Game'));
    await tester.pump();
    refresh.complete('late-code');
    await tester.pump();

    expect(calls.where((call) => call.method == 'updateCode'), isEmpty);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
  testWidgets('immediate login waits for the first layout', (tester) async {
    final calls = _mockNativeSDK(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: _ControlledGamePage(login: () async => 'immediate-code'),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    final loads = calls.where((call) => call.method == 'loadGame').toList();
    expect(loads, hasLength(1));
    expect(loads.single.arguments['code'], 'immediate-code');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

List<MethodCall> _mockNativeSDK(
  WidgetTester tester, {
  Future<Map<String, dynamic>>? initialization,
}) {
  final calls = <MethodCall>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  const channel = MethodChannel('sud_gi_plugin');
  messenger.setMockMethodCallHandler(channel, (call) async {
    calls.add(call);
    if (call.method == 'getVersion') return '3.0.0.1317';
    if (call.method == 'getVersionAlias') return 'v3.0.0.1317-op';
    if (call.method == 'initSDK' && initialization != null) {
      return initialization;
    }
    return {'retCode': 0, 'retMsg': 'success'};
  });
  messenger.setMockMethodCallHandler(
    SystemChannels.platform_views,
    (_) async => null,
  );
  addTearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    messenger.setMockMethodCallHandler(SystemChannels.platform_views, null);
  });
  return calls;
}

class _ControlledGamePage extends GamePage {
  final Future<String?> Function() login;

  const _ControlledGamePage({required this.login})
    : super(userId: 'test-user', roomId: 'test-room', gameId: '1');

  @override
  State<StatefulWidget> createState() => _ControlledGamePageState();
}

class _ControlledGamePageState extends GamePageState {
  @override
  Future<String?> getCode() => (widget as _ControlledGamePage).login();
}
