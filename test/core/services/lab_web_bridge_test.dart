import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/lab_backup_service.dart';
import 'package:perfumery_lab/core/services/lab_web_bridge_service.dart';
import 'package:perfumery_lab/features/aging/data/aging_repository.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import 'package:perfumery_lab/features/ready_oils/data/ready_oils_repository.dart';

Future<({int statusCode, HttpHeaders headers, String body})> _sendHttp(
  String method,
  Uri uri, {
  Map<String, String>? headers,
  String? body,
}) async {
  final client = HttpClient();
  try {
    final req = await client.openUrl(method, uri);
    headers?.forEach(req.headers.set);
    if (body != null) {
      req.headers.contentType = ContentType.json;
      req.write(body);
    }
    final res = await req.close();
    final text = await utf8.decodeStream(res);
    return (statusCode: res.statusCode, headers: res.headers, body: text);
  } finally {
    client.close(force: true);
  }
}

Future<({int statusCode, HttpHeaders headers, Uint8List bytes})> _sendHttpBytes(
  String method,
  Uri uri, {
  Map<String, String>? headers,
  List<int>? bodyBytes,
}) async {
  final client = HttpClient();
  try {
    final req = await client.openUrl(method, uri);
    headers?.forEach(req.headers.set);
    if (bodyBytes != null) {
      req.add(bodyBytes);
    }
    final res = await req.close();
    final chunks = <int>[];
    await for (final chunk in res) {
      chunks.addAll(chunk);
    }
    return (
      statusCode: res.statusCode,
      headers: res.headers,
      bytes: Uint8List.fromList(chunks),
    );
  } finally {
    client.close(force: true);
  }
}

Future<String> _authenticateBridge(LabWebBridgeService bridge) async {
  final authRes = await _sendHttp(
    'POST',
    Uri.parse('${bridge.state.urls.first}/api/auth'),
    body: jsonEncode({'pin': bridge.state.pin}),
  );
  expect(authRes.statusCode, 200);
  return (jsonDecode(authRes.body) as Map<String, dynamic>)['token'] as String;
}

void main() {
  late AppDatabase db;
  late MaterialsRepository materialsRepo;
  late FormulasRepository formulasRepo;
  late ReadyOilsRepository readyOilsRepo;
  late AgingRepository agingRepo;
  late LabBackupService backupService;
  late PricingDefaults currentPricing;
  late DateTime fakeNow;
  late LabWebBridgeService bridge;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    materialsRepo = MaterialsRepository(db);
    formulasRepo = FormulasRepository(db);
    readyOilsRepo = ReadyOilsRepository(db);
    agingRepo = AgingRepository(db);
    backupService = LabBackupService(db);
    currentPricing = const PricingDefaults(
      currencyCode: 'EGP',
      alcoholCostPerLiter: 120.0,
    );
    fakeNow = DateTime.utc(2026, 12, 8, 12, 0, 0);
    bridge = LabWebBridgeService(
      db: db,
      materialsRepository: materialsRepo,
      formulasRepository: formulasRepo,
      readyOilsRepository: readyOilsRepo,
      agingRepository: agingRepo,
      backupService: backupService,
      readPricingDefaults: () => currentPricing,
      writePricingDefaults: (next) async {
        currentPricing = next;
      },
    );
  });

  tearDown(() async {
    await bridge.dispose();
    await db.close();
  });

  test('LabBackupService.buildBackupJsonString and buildBackupZipBytes share payload and decode cleanly', () async {
    await materialsRepo.createOrUpdateMaterial(
      MaterialsCompanion.insert(id: 'm1', name: 'Bergamot FCF'),
    );
    await formulasRepo.createFormula(
      FormulasCompanion.insert(id: 'f1', name: 'Citrus Accord'),
    );
    await formulasRepo.addOrUpdateItem(
      FormulaItemsCompanion.insert(
        id: 'fi1',
        formulaId: 'f1',
        materialId: 'm1',
        partsPerThousand: 250.0,
      ),
    );
    await readyOilsRepo.createOrUpdateReadyOil(
      ReadyOilsCompanion.insert(id: 'ro1', name: 'Amber FO'),
    );
    await agingRepo.updateAgingBatch(
      AgingBatchesCompanion.insert(
        id: 'b1',
        batchNumber: 'B-001',
        name: 'Citrus Test',
        sourceType: 'formula',
        sourceId: 'f1',
        stage: 'maceration',
        totalWeightGrams: 50.0,
        concentrationPercent: 20.0,
        startDate: fakeNow,
      ),
    );
    await agingRepo.logEvaluation(
      AgingEvaluationsCompanion.insert(
        id: 'e1',
        batchId: 'b1',
        evaluationDate: fakeNow,
        dayNumber: 7,
        clarity: 'crystal_clear',
        colorDescription: 'Pale Gold',
        alcoholSoftness: 4,
        harmonyScore: 5,
      ),
    );

    final jsonString = await backupService.buildBackupJsonString();
    final parsed = jsonDecode(jsonString) as Map<String, dynamic>;
    expect(parsed['version'], 1);
    expect((parsed['materials'] as List), hasLength(1));
    expect((parsed['formulas'] as List), hasLength(1));
    expect((parsed['formulaItems'] as List), hasLength(1));
    expect((parsed['readyOils'] as List), hasLength(1));
    expect((parsed['agingBatches'] as List), hasLength(1));
    expect((parsed['agingEvaluations'] as List), hasLength(1));

    final zipBytes = await backupService.buildBackupZipBytes();
    final decodedFromZip = LabBackupService.decodeBackupBytes(zipBytes);
    expect(decodedFromZip['version'], 1);
    expect((decodedFromZip['materials'] as List).first['name'], 'Bergamot FCF');
  });

  test('GET / serves HTML with CORS and no-cache headers', () async {
    await bridge.start(
      bindAddress: InternetAddress.loopbackIPv4,
      preferredPort: 0,
      htmlLoader: () async => '<!doctype html><html><body>Custom Shell</body></html>',
      clock: () => fakeNow,
    );

    final base = Uri.parse(bridge.state.urls.first);
    final res = await _sendHttp('GET', base.replace(path: '/'));
    expect(res.statusCode, 200);
    expect(res.headers.contentType?.mimeType, 'text/html');
    expect(res.headers.value('access-control-allow-origin'), '*');
    expect(res.headers.value('cache-control'), contains('no-store'));
    expect(res.body, contains('Custom Shell'));
  });

  test('POST /api/auth enforces 5-attempt / 30s lockout with injected clock and unlocks on valid PIN', () async {
    await bridge.start(
      bindAddress: InternetAddress.loopbackIPv4,
      preferredPort: 0,
      htmlLoader: () async => '<html></html>',
      clock: () => fakeNow,
    );

    final validPin = bridge.state.pin!;
    expect(validPin, matches(RegExp(r'^\d{4}$')));
    final wrongPin = validPin == '0000' ? '9999' : '0000';
    final authUri = Uri.parse('${bridge.state.urls.first}/api/auth');

    final badJsonRes = await _sendHttp('POST', authUri, body: '{bad');
    expect(badJsonRes.statusCode, 400);

    for (var i = 0; i < 5; i++) {
      final res = await _sendHttp(
        'POST',
        authUri,
        body: jsonEncode({'pin': wrongPin}),
      );
      expect(res.statusCode, 401, reason: 'Attempt ${i + 1} should return 401');
    }

    // 6th attempt even with valid PIN is locked out for 30s.
    final lockedRes = await _sendHttp(
      'POST',
      authUri,
      body: jsonEncode({'pin': validPin}),
    );
    expect(lockedRes.statusCode, 429);

    // Advance injected clock +31s -> lockout expires, valid PIN returns 200 + token.
    fakeNow = fakeNow.add(const Duration(seconds: 31));
    final okRes = await _sendHttp(
      'POST',
      authUri,
      body: jsonEncode({'pin': validPin}),
    );
    expect(okRes.statusCode, 200);
    final body = jsonDecode(okRes.body) as Map<String, dynamic>;
    expect(body['token'], isA<String>());
    expect((body['token'] as String).isNotEmpty, isTrue);
  });

  test('unauthenticated /api/snapshot and /ws return 401', () async {
    await bridge.start(
      bindAddress: InternetAddress.loopbackIPv4,
      preferredPort: 0,
      htmlLoader: () async => '<html></html>',
      clock: () => fakeNow,
    );

    final baseUrl = bridge.state.urls.first;
    final snapNoAuth = await _sendHttp('GET', Uri.parse('$baseUrl/api/snapshot'));
    expect(snapNoAuth.statusCode, 401);

    final snapBadBearer = await _sendHttp(
      'GET',
      Uri.parse('$baseUrl/api/snapshot'),
      headers: {'Authorization': 'Bearer invalid-token'},
    );
    expect(snapBadBearer.statusCode, 401);

    final wsHttpNoAuth = await _sendHttp('GET', Uri.parse('$baseUrl/ws'));
    expect(wsHttpNoAuth.statusCode, 401);

    await expectLater(
      WebSocket.connect('ws://127.0.0.1:${bridge.state.port}/ws'),
      throwsA(isA<WebSocketException>()),
    );
  });

  test('authenticated GET /api/snapshot returns all entities including active and completed aging batches and pricingDefaults', () async {
    await materialsRepo.createOrUpdateMaterial(
      MaterialsCompanion.insert(id: 'm1', name: 'Iso E Super', stockGrams: const Value(100.0)),
    );
    await formulasRepo.createFormula(
      FormulasCompanion.insert(id: 'f1', name: 'Woody Base'),
    );
    await formulasRepo.addOrUpdateItem(
      FormulaItemsCompanion.insert(
        id: 'fi1',
        formulaId: 'f1',
        materialId: 'm1',
        partsPerThousand: 500.0,
      ),
    );
    await readyOilsRepo.createOrUpdateReadyOil(
      ReadyOilsCompanion.insert(id: 'ro1', name: 'Oud Blend'),
    );
    await agingRepo.updateAgingBatch(
      AgingBatchesCompanion.insert(
        id: 'b_active',
        batchNumber: 'B-1',
        name: 'Active Batch',
        sourceType: 'formula',
        sourceId: 'f1',
        stage: 'maceration',
        totalWeightGrams: 50.0,
        concentrationPercent: 20.0,
        startDate: fakeNow,
      ),
    );
    await agingRepo.updateAgingBatch(
      AgingBatchesCompanion.insert(
        id: 'b_done',
        batchNumber: 'B-2',
        name: 'Completed Batch',
        sourceType: 'ready_oil',
        sourceId: 'ro1',
        stage: 'maceration',
        totalWeightGrams: 30.0,
        concentrationPercent: 15.0,
        startDate: fakeNow,
        status: const Value('completed'),
      ),
    );
    await agingRepo.logEvaluation(
      AgingEvaluationsCompanion.insert(
        id: 'ev1',
        batchId: 'b_active',
        evaluationDate: fakeNow,
        dayNumber: 5,
        clarity: 'crystal_clear',
        colorDescription: 'Clear',
        alcoholSoftness: 3,
        harmonyScore: 4,
      ),
    );

    await bridge.start(
      bindAddress: InternetAddress.loopbackIPv4,
      preferredPort: 0,
      htmlLoader: () async => '<html></html>',
      clock: () => fakeNow,
    );

    final baseUrl = bridge.state.urls.first;
    final authRes = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/auth'),
      body: jsonEncode({'pin': bridge.state.pin}),
    );
    final token = (jsonDecode(authRes.body) as Map<String, dynamic>)['token'] as String;

    final snapRes = await _sendHttp(
      'GET',
      Uri.parse('$baseUrl/api/snapshot'),
      headers: {'Authorization': 'Bearer $token'},
    );
    expect(snapRes.statusCode, 200);
    final snapshot = jsonDecode(snapRes.body) as Map<String, dynamic>;

    expect((snapshot['materials'] as List), hasLength(1));
    expect((snapshot['materials'] as List).first['name'], 'Iso E Super');

    final formulas = snapshot['formulas'] as List;
    expect(formulas, hasLength(1));
    expect((formulas.first['items'] as List), hasLength(1));
    expect((formulas.first['items'] as List).first['materialId'], 'm1');

    expect((snapshot['readyOils'] as List), hasLength(1));
    expect((snapshot['agingBatches'] as List), hasLength(2));
    expect((snapshot['agingEvaluations'] as List), hasLength(1));

    final pricing = snapshot['pricingDefaults'] as Map<String, dynamic>;
    expect(pricing['currencyCode'], 'EGP');
    expect(pricing['alcoholCostPerLiter'], 120.0);
  });

  test('WebSocket /ws?token=... ignores initial Drift emission, tracks connectedClients, and pushes sync on DB insert & preference change', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final wiredBridge = LabWebBridgeService(
      db: db,
      materialsRepository: materialsRepo,
      formulasRepository: formulasRepo,
      readyOilsRepository: readyOilsRepo,
      agingRepository: agingRepo,
      backupService: backupService,
      readPricingDefaults: () => container.read(appPreferencesProvider).pricingDefaults,
      writePricingDefaults: (next) =>
          container.read(appPreferencesProvider.notifier).setPricingDefaults(next),
    );
    addTearDown(wiredBridge.dispose);

    final subPrefs = container.listen(
      appPreferencesProvider.select((p) => p.pricingDefaults),
      (prev, next) {
        if (prev != next) wiredBridge.notifySync('pricingDefaults');
      },
    );
    addTearDown(subPrefs.close);

    await wiredBridge.start(
      bindAddress: InternetAddress.loopbackIPv4,
      preferredPort: 0,
      htmlLoader: () async => '<html></html>',
      clock: () => fakeNow,
    );

    final baseUrl = wiredBridge.state.urls.first;
    final authRes = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/auth'),
      body: jsonEncode({'pin': wiredBridge.state.pin}),
    );
    final token = (jsonDecode(authRes.body) as Map<String, dynamic>)['token'] as String;

    final ws = await WebSocket.connect(
      'ws://127.0.0.1:${wiredBridge.state.port}/ws?token=$token',
    );
    addTearDown(() async {
      await ws.close();
    });

    final frames = <Map<String, dynamic>>[];
    final wsSub = ws.listen((raw) {
      if (raw is String) {
        frames.add(jsonDecode(raw) as Map<String, dynamic>);
      }
    });
    addTearDown(wsSub.cancel);

    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(wiredBridge.state.connectedClients, 1);
    expect(frames, isEmpty, reason: 'Initial Drift watch emissions must not spam sync');

    await materialsRepo.createOrUpdateMaterial(
      MaterialsCompanion.insert(id: 'm_ws', name: 'Ambroxan'),
    );

    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(frames, isNotEmpty);
    expect(frames.last['type'], 'sync');
    expect(frames.last['reason'], 'materials');

    await container.read(appPreferencesProvider.notifier).setPricingDefaults(
          const PricingDefaults(currencyCode: 'SAR', alcoholCostPerLiter: 95.0),
        );
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(frames.last['type'], 'sync');
    expect(frames.last['reason'], 'pricingDefaults');

    await ws.close();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(wiredBridge.state.connectedClients, 0);
  });

  test('busy preferred port falls back to ephemeral port cleanly and stop() tears down server and sockets', () async {
    final busySocket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(busySocket.close);

    final observedStates = <LabWebBridgeState>[];
    final stateSub = bridge.stateStream.listen(observedStates.add);
    addTearDown(stateSub.cancel);

    await bridge.start(
      bindAddress: InternetAddress.loopbackIPv4,
      preferredPort: busySocket.port,
      htmlLoader: () async => '<html></html>',
      clock: () => fakeNow,
    );

    expect(bridge.state.isRunning, isTrue);
    expect(bridge.state.port, isNotNull);
    expect(bridge.state.port, isNot(busySocket.port));
    expect(bridge.state.port, greaterThan(0));
    expect(bridge.state.error, isNull);
    expect(bridge.state.urls, ['http://127.0.0.1:${bridge.state.port}']);
    await Future<void>.delayed(Duration.zero);
    expect(observedStates.last.isRunning, isTrue);

    final oldPort = bridge.state.port!;
    await bridge.stop();

    expect(bridge.state.isRunning, isFalse);
    expect(bridge.state.port, isNull);
    expect(bridge.state.pin, isNull);
    expect(bridge.state.urls, isEmpty);
    expect(bridge.state.connectedClients, 0);

    await expectLater(
      _sendHttp('GET', Uri.parse('http://127.0.0.1:$oldPort/')),
      throwsA(isA<SocketException>()),
    );
  });

  test('default htmlLoader serves bundled assets/web/lab_bridge.html and supports query token + WS ping/pong + debounce', () async {
    final prevHttpOverrides = HttpOverrides.current;
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = prevHttpOverrides;
    addTearDown(() => HttpOverrides.global = prevHttpOverrides);

    var listenerCount = 0;
    void onStateChange() {
      listenerCount += 1;
    }

    bridge.addListener(onStateChange);
    addTearDown(() => bridge.removeListener(onStateChange));

    await bridge.start(
      bindAddress: InternetAddress.loopbackIPv4,
      preferredPort: 0,
      clock: () => fakeNow,
    );
    expect(listenerCount, greaterThanOrEqualTo(1));

    final baseUrl = bridge.state.urls.first;
    final indexRes = await _sendHttp('GET', Uri.parse('$baseUrl/'));
    expect(indexRes.statusCode, 200);
    expect(indexRes.body, contains('Perfumer Lab Bridge'));

    final authRes = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/auth'),
      body: jsonEncode({'pin': bridge.state.pin}),
    );
    final token = (jsonDecode(authRes.body) as Map<String, dynamic>)['token'] as String;

    // Query parameter ?token=... is accepted on /api/snapshot.
    final snapRes = await _sendHttp(
      'GET',
      Uri.parse('$baseUrl/api/snapshot?token=$token'),
    );
    expect(snapRes.statusCode, 200);

    final ws = await WebSocket.connect(
      'ws://127.0.0.1:${bridge.state.port}/ws?token=$token',
    );
    addTearDown(() async {
      await ws.close();
    });

    final frames = <Map<String, dynamic>>[];
    final wsSub = ws.listen((raw) {
      if (raw is String) {
        frames.add(jsonDecode(raw) as Map<String, dynamic>);
      }
    });
    addTearDown(wsSub.cancel);

    ws.add('ping');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(frames.any((f) => f['type'] == 'pong'), isTrue);
    frames.clear();

    // Multiple table writes within debounce window coalesce into one sync frame.
    await materialsRepo.createOrUpdateMaterial(
      MaterialsCompanion.insert(id: 'm_deb', name: 'Cedramber'),
    );
    await formulasRepo.createFormula(
      FormulasCompanion.insert(id: 'f_deb', name: 'Wood Accord'),
    );
    await Future<void>.delayed(const Duration(milliseconds: 150));

    final syncFrames = frames.where((f) => f['type'] == 'sync').toList();
    expect(syncFrames, hasLength(1));
    expect(syncFrames.first['reasons'], containsAll(['materials', 'formulas']));
  });

  test('InternetAddress.anyIPv4 binds cleanly and produces valid http URLs', () async {
    await bridge.start(
      bindAddress: InternetAddress.anyIPv4,
      preferredPort: 0,
      htmlLoader: () async => '<html></html>',
      clock: () => fakeNow,
    );

    expect(bridge.state.isRunning, isTrue);
    expect(bridge.state.port, greaterThan(0));
    expect(bridge.state.urls, isNotEmpty);
    for (final url in bridge.state.urls) {
      expect(url, startsWith('http://'));
      expect(url, endsWith(':${bridge.state.port}'));
    }
  });

  test('materials REST CRUD validates inputs, returns 404 on missing ID, and mutates DB', () async {
    await bridge.start(
      bindAddress: InternetAddress.loopbackIPv4,
      preferredPort: 0,
      htmlLoader: () async => '<html></html>',
      clock: () => fakeNow,
    );
    final baseUrl = bridge.state.urls.first;
    final token = await _authenticateBridge(bridge);
    final auth = {'Authorization': 'Bearer $token'};

    final badCreate = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/materials'),
      headers: auth,
      body: jsonEncode({'category': 'Citrus'}),
    );
    expect(badCreate.statusCode, 400);

    final createRes = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/materials'),
      headers: auth,
      body: jsonEncode({
        'name': 'Bergamot Calabrian',
        'category': 'Citrus',
        'pyramidNote': 'Top',
        'costPerGram': 1.25,
        'stockGrams': 50.0,
        'dilutionPercent': 100.0,
      }),
    );
    expect(createRes.statusCode, 201);
    final created = jsonDecode(createRes.body) as Map<String, dynamic>;
    final matId = created['id'] as String;
    expect(created['name'], 'Bergamot Calabrian');

    final updateRes = await _sendHttp(
      'PUT',
      Uri.parse('$baseUrl/api/materials/$matId'),
      headers: auth,
      body: jsonEncode({'stockGrams': 75.5, 'costPerGram': 1.5}),
    );
    expect(updateRes.statusCode, 200);
    final updated = jsonDecode(updateRes.body) as Map<String, dynamic>;
    expect(updated['stockGrams'], 75.5);
    expect(updated['costPerGram'], 1.5);

    final missingUpdate = await _sendHttp(
      'PUT',
      Uri.parse('$baseUrl/api/materials/non-existent'),
      headers: auth,
      body: jsonEncode({'stockGrams': 10}),
    );
    expect(missingUpdate.statusCode, 404);

    final deleteRes = await _sendHttp(
      'DELETE',
      Uri.parse('$baseUrl/api/materials/$matId'),
      headers: auth,
    );
    expect(deleteRes.statusCode, 200);
    expect(
      await (db.select(db.materials)..where((t) => t.id.equals(matId)))
          .getSingleOrNull(),
      isNull,
    );

    final missingDelete = await _sendHttp(
      'DELETE',
      Uri.parse('$baseUrl/api/materials/$matId'),
      headers: auth,
    );
    expect(missingDelete.statusCode, 404);
  });

  test('formulas REST CRUD, items, and smart-paste work end-to-end', () async {
    await materialsRepo.createOrUpdateMaterial(
      MaterialsCompanion.insert(id: 'm_berg', name: 'Bergamot'),
    );
    await bridge.start(
      bindAddress: InternetAddress.loopbackIPv4,
      preferredPort: 0,
      htmlLoader: () async => '<html></html>',
      clock: () => fakeNow,
    );
    final baseUrl = bridge.state.urls.first;
    final token = await _authenticateBridge(bridge);
    final auth = {'Authorization': 'Bearer $token'};

    final createRes = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/formulas'),
      headers: auth,
      body: jsonEncode({
        'name': 'Citrus Cologne',
        'notes': 'Fresh trial',
        'targetConcentration': 15.0,
      }),
    );
    expect(createRes.statusCode, 201);
    final formulaId =
        (jsonDecode(createRes.body) as Map<String, dynamic>)['id'] as String;

    final updateRes = await _sendHttp(
      'PUT',
      Uri.parse('$baseUrl/api/formulas/$formulaId'),
      headers: auth,
      body: jsonEncode({'name': 'Citrus Cologne v2', 'targetConcentration': 18.0}),
    );
    expect(updateRes.statusCode, 200);
    expect((jsonDecode(updateRes.body) as Map<String, dynamic>)['name'], 'Citrus Cologne v2');

    final addItemRes = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/formulas/$formulaId/items'),
      headers: auth,
      body: jsonEncode({
        'materialId': 'm_berg',
        'partsPerThousand': 250.0,
        'specifiedDilutionPercent': 100.0,
      }),
    );
    expect(addItemRes.statusCode, 201);
    final itemId =
        (jsonDecode(addItemRes.body) as Map<String, dynamic>)['id'] as String;

    final smartPasteRes = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/formulas/$formulaId/smart-paste'),
      headers: auth,
      body: jsonEncode({'text': 'Bergamot 10%: 40'}),
    );
    expect(smartPasteRes.statusCode, 200);
    final pasteBody = jsonDecode(smartPasteRes.body) as Map<String, dynamic>;
    expect(pasteBody['addedCount'], 1);

    final delItemRes = await _sendHttp(
      'DELETE',
      Uri.parse('$baseUrl/api/formula-items/$itemId'),
      headers: auth,
    );
    expect(delItemRes.statusCode, 200);

    final missingItemDel = await _sendHttp(
      'DELETE',
      Uri.parse('$baseUrl/api/formula-items/missing-item'),
      headers: auth,
    );
    expect(missingItemDel.statusCode, 404);

    final delFormulaRes = await _sendHttp(
      'DELETE',
      Uri.parse('$baseUrl/api/formulas/$formulaId'),
      headers: auth,
    );
    expect(delFormulaRes.statusCode, 200);

    final missingFormulaRes = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/formulas/missing/items'),
      headers: auth,
      body: jsonEncode({'materialId': 'm_berg', 'partsPerThousand': 10}),
    );
    expect(missingFormulaRes.statusCode, 404);
  });

  test('ready oils, aging batches, evaluations, and pricing defaults REST endpoints work', () async {
    await bridge.start(
      bindAddress: InternetAddress.loopbackIPv4,
      preferredPort: 0,
      htmlLoader: () async => '<html></html>',
      clock: () => fakeNow,
    );
    final baseUrl = bridge.state.urls.first;
    final token = await _authenticateBridge(bridge);
    final auth = {'Authorization': 'Bearer $token'};

    // Ready Oils
    final roCreate = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/ready-oils'),
      headers: auth,
      body: jsonEncode({'name': 'Aventus Type', 'costPerGram': 0.9, 'stockGrams': 120.0}),
    );
    expect(roCreate.statusCode, 201);
    final roId = (jsonDecode(roCreate.body) as Map<String, dynamic>)['id'] as String;

    final roUpdate = await _sendHttp(
      'PUT',
      Uri.parse('$baseUrl/api/ready-oils/$roId'),
      headers: auth,
      body: jsonEncode({'stockGrams': 95.0}),
    );
    expect(roUpdate.statusCode, 200);
    expect((jsonDecode(roUpdate.body) as Map<String, dynamic>)['stockGrams'], 95.0);

    final roDelete = await _sendHttp(
      'DELETE',
      Uri.parse('$baseUrl/api/ready-oils/$roId'),
      headers: auth,
    );
    expect(roDelete.statusCode, 200);

    // Aging Batches
    final batchCreate = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/aging-batches'),
      headers: auth,
      body: jsonEncode({'batchName': 'Oud Trial 1', 'targetDays': 21, 'batchWeightGrams': 50.0}),
    );
    expect(batchCreate.statusCode, 201);
    final batchId = (jsonDecode(batchCreate.body) as Map<String, dynamic>)['id'] as String;

    final evalCreate = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/aging-batches/$batchId/evaluations'),
      headers: auth,
      body: jsonEncode({'dayNumber': 7, 'notes': 'Rounding nicely', 'rating': 4}),
    );
    expect(evalCreate.statusCode, 201);

    final completeRes = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/aging-batches/$batchId/complete'),
      headers: auth,
    );
    expect(completeRes.statusCode, 200);
    expect((jsonDecode(completeRes.body) as Map<String, dynamic>)['status'], 'completed');

    final batchDelete = await _sendHttp(
      'DELETE',
      Uri.parse('$baseUrl/api/aging-batches/$batchId'),
      headers: auth,
    );
    expect(batchDelete.statusCode, 200);

    final missingEval = await _sendHttp(
      'POST',
      Uri.parse('$baseUrl/api/aging-batches/missing/evaluations'),
      headers: auth,
      body: jsonEncode({'dayNumber': 1, 'notes': 'test'}),
    );
    expect(missingEval.statusCode, 404);

    // Pricing Defaults
    final pricingRes = await _sendHttp(
      'PUT',
      Uri.parse('$baseUrl/api/pricing-defaults'),
      headers: auth,
      body: jsonEncode({
        'currencyCode': 'SAR',
        'alcoholCostPerLiter': 250.0,
        'defaultMultiplier': 3.2,
      }),
    );
    expect(pricingRes.statusCode, 200);
    expect(currentPricing.currencyCode, 'SAR');
    expect(currentPricing.alcoholCostPerLiter, 250.0);
    expect(currentPricing.defaultMultiplier, 3.2);
  });

  test('backup json/zip download and restore endpoints round-trip and reject corrupt payloads', () async {
    await materialsRepo.createOrUpdateMaterial(
      MaterialsCompanion.insert(id: 'm_bkp', name: 'Sandalwood', stockGrams: const Value(33.0)),
    );
    await bridge.start(
      bindAddress: InternetAddress.loopbackIPv4,
      preferredPort: 0,
      htmlLoader: () async => '<html></html>',
      clock: () => fakeNow,
    );
    final baseUrl = bridge.state.urls.first;
    final token = await _authenticateBridge(bridge);
    final auth = {'Authorization': 'Bearer $token'};

    final jsonRes = await _sendHttp('GET', Uri.parse('$baseUrl/api/backup/json'), headers: auth);
    expect(jsonRes.statusCode, 200);
    final jsonMap = jsonDecode(jsonRes.body) as Map<String, dynamic>;
    expect((jsonMap['materials'] as List).length, 1);

    final zipRes = await _sendHttpBytes('GET', Uri.parse('$baseUrl/api/backup/zip'), headers: auth);
    expect(zipRes.statusCode, 200);
    expect(zipRes.bytes.length, greaterThan(4));

    // Delete material, then restore from the downloaded ZIP.
    await materialsRepo.deleteMaterial('m_bkp');
    expect(
      await (db.select(db.materials)..where((t) => t.id.equals('m_bkp')))
          .getSingleOrNull(),
      isNull,
    );

    final restoreRes = await _sendHttpBytes(
      'POST',
      Uri.parse('$baseUrl/api/backup/restore'),
      headers: auth,
      bodyBytes: zipRes.bytes,
    );
    expect(restoreRes.statusCode, 200);
    final restoreBody = jsonDecode(utf8.decode(restoreRes.bytes)) as Map<String, dynamic>;
    expect(restoreBody['restoredCount'], greaterThanOrEqualTo(1));
    expect(
      (await (db.select(db.materials)..where((t) => t.id.equals('m_bkp')))
              .getSingleOrNull())
          ?.name,
      'Sandalwood',
    );

    final badRestore = await _sendHttpBytes(
      'POST',
      Uri.parse('$baseUrl/api/backup/restore'),
      headers: auth,
      bodyBytes: utf8.encode('not-valid-backup'),
    );
    expect(badRestore.statusCode, 400);
  });

  test('offline SPA asset serves 200 text/html with zero external CDN links and full 5-tab controls', () async {
    final prevHttpOverrides = HttpOverrides.current;
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = prevHttpOverrides;
    addTearDown(() => HttpOverrides.global = prevHttpOverrides);

    await bridge.start(
      bindAddress: InternetAddress.loopbackIPv4,
      preferredPort: 0,
      clock: () => fakeNow,
    );

    final res = await _sendHttp('GET', Uri.parse('${bridge.state.urls.first}/'));
    expect(res.statusCode, 200);
    expect(res.headers.contentType?.mimeType, 'text/html');

    final html = res.body;
    expect(
      RegExp(r'<(script|link)[^>]+(src|href)\s*=\s*["\x27]https?://', caseSensitive: false)
          .hasMatch(html),
      isFalse,
      reason: 'Offline SPA must have zero external CDN script or link tags',
    );
    expect(html, contains('/api/auth'));
    expect(html, contains('/api/snapshot'));
    expect(html, contains('/ws'));
    expect(html, contains('dir="auto"'));
    expect(html, contains('/api/materials'));
    expect(html, contains('/api/formulas'));
    expect(html, contains('smart-paste'));
    expect(html, contains('/api/ready-oils'));
    expect(html, contains('/api/aging-batches'));
    expect(html, contains('/api/pricing-defaults'));
    expect(html, contains('/api/backup/json'));
    expect(html, contains('/api/backup/zip'));
    expect(html, contains('/api/backup/restore'));
  });
}
