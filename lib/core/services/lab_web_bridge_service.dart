import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/formula_text_parser.dart';
import 'package:perfumery_lab/core/services/lab_backup_service.dart';
import 'package:perfumery_lab/features/aging/data/aging_repository.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import 'package:perfumery_lab/features/ready_oils/data/ready_oils_repository.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';

/// Immutable snapshot of the local Wi-Fi Lab Web Bridge server status.
class LabWebBridgeState {
  final bool isRunning;
  final int? port;
  final List<String> urls;
  final String? pin;
  final int connectedClients;
  final String? error;

  const LabWebBridgeState({
    this.isRunning = false,
    this.port,
    this.urls = const [],
    this.pin,
    this.connectedClients = 0,
    this.error,
  });

  LabWebBridgeState copyWith({
    bool? isRunning,
    int? port,
    bool clearPort = false,
    List<String>? urls,
    String? pin,
    bool clearPin = false,
    int? connectedClients,
    String? error,
    bool clearError = false,
  }) {
    return LabWebBridgeState(
      isRunning: isRunning ?? this.isRunning,
      port: clearPort ? null : (port ?? this.port),
      urls: urls ?? this.urls,
      pin: clearPin ? null : (pin ?? this.pin),
      connectedClients: connectedClients ?? this.connectedClients,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LabWebBridgeState &&
        other.isRunning == isRunning &&
        other.port == port &&
        listEquals(other.urls, urls) &&
        other.pin == pin &&
        other.connectedClients == connectedClients &&
        other.error == error;
  }

  @override
  int get hashCode => Object.hash(
        isRunning,
        port,
        Object.hashAll(urls),
        pin,
        connectedClients,
        error,
      );
}

class _WsClient {
  final void Function(String message) send;
  final Future<void> Function() close;
  StreamSubscription<dynamic>? subscription;

  _WsClient({required this.send, required this.close});
}

/// Local Wi-Fi HTTP + WebSocket bridge serving the offline Lab Companion SPA
/// and synchronizing Drift tables and pricing preferences in real time.
class LabWebBridgeService {
  static const int maxFailedPinAttempts = 5;
  static const Duration lockoutDuration = Duration(seconds: 30);
  static const Duration syncDebounceDuration = Duration(milliseconds: 50);

  static const ValueSerializer _apiSerializer =
      ValueSerializer.defaults(serializeDateTimeValuesAsString: true);

  static const Map<String, String> _corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Authorization, Content-Type',
  };

  static const Map<String, String> _noCacheHeaders = {
    'Cache-Control': 'no-store, no-cache, must-revalidate',
    'Pragma': 'no-cache',
  };

  final AppDatabase db;
  final MaterialsRepository materialsRepository;
  final FormulasRepository formulasRepository;
  final ReadyOilsRepository readyOilsRepository;
  final AgingRepository agingRepository;
  final LabBackupService backupService;
  final PricingDefaults Function() readPricingDefaults;
  final Future<void> Function(PricingDefaults) writePricingDefaults;
  final Future<String> Function()? appVersionLoader;

  final Random _random = Random.secure();
  final ValueNotifier<LabWebBridgeState> _stateNotifier =
      ValueNotifier<LabWebBridgeState>(const LabWebBridgeState());
  final StreamController<LabWebBridgeState> _stateStreamController =
      StreamController<LabWebBridgeState>.broadcast();

  final Set<String> _activeTokens = <String>{};
  final Set<_WsClient> _wsClients = <_WsClient>{};
  final List<StreamSubscription<dynamic>> _dbSubscriptions =
      <StreamSubscription<dynamic>>[];
  final Set<String> _pendingSyncReasons = <String>{};

  HttpServer? _server;
  Timer? _syncDebounceTimer;
  Future<String> Function() _htmlLoader = _defaultHtmlLoader;
  DateTime Function() _clock = DateTime.now;
  int _failedPinAttempts = 0;
  DateTime? _lockedUntil;
  bool _disposed = false;

  LabWebBridgeService({
    required this.db,
    required this.materialsRepository,
    required this.formulasRepository,
    required this.readyOilsRepository,
    required this.agingRepository,
    required this.backupService,
    PricingDefaults Function()? readPricingDefaults,
    Future<void> Function(PricingDefaults)? writePricingDefaults,
    this.appVersionLoader,
  })  : readPricingDefaults =
            readPricingDefaults ?? (() => const PricingDefaults()),
        writePricingDefaults =
            writePricingDefaults ?? ((_) async {});

  /// Current immutable server state.
  LabWebBridgeState get state => _stateNotifier.value;

  /// Listenable state for UI widgets and Riverpod bridges.
  ValueListenable<LabWebBridgeState> get stateListenable => _stateNotifier;

  /// Broadcast stream of server state transitions.
  Stream<LabWebBridgeState> get stateStream => _stateStreamController.stream;

  /// Registers a listener for [state] changes.
  void addListener(VoidCallback listener) => _stateNotifier.addListener(listener);

  /// Removes a previously registered [listener].
  void removeListener(VoidCallback listener) =>
      _stateNotifier.removeListener(listener);

  static Future<String> _defaultHtmlLoader() =>
      rootBundle.loadString('assets/web/lab_bridge.html');

  void _emitState(LabWebBridgeState next) {
    if (_disposed) return;
    _stateNotifier.value = next;
    if (!_stateStreamController.isClosed) {
      _stateStreamController.add(next);
    }
  }

  /// Starts the local HTTP + WebSocket bridge server.
  Future<void> start({
    InternetAddress? bindAddress,
    int preferredPort = 8484,
    Future<String> Function()? htmlLoader,
    DateTime Function()? clock,
  }) async {
    if (_disposed) {
      throw StateError('Cannot start a disposed LabWebBridgeService');
    }

    await stop();

    _htmlLoader = htmlLoader ?? _defaultHtmlLoader;
    _clock = clock ?? DateTime.now;
    _failedPinAttempts = 0;
    _lockedUntil = null;
    _activeTokens.clear();

    final address = bindAddress ?? InternetAddress.anyIPv4;
    final pin = _random.nextInt(10000).toString().padLeft(4, '0');
    final handler = _buildPipelineHandler();

    HttpServer server;
    try {
      try {
        server = await shelf_io.serve(handler, address, preferredPort);
      } on SocketException {
        if (preferredPort == 0) rethrow;
        server = await shelf_io.serve(handler, address, 0);
      }
    } catch (error) {
      _emitState(
        LabWebBridgeState(
          isRunning: false,
          error: error.toString(),
        ),
      );
      rethrow;
    }

    _server = server;
    try {
      await _subscribeDbStreams();
    } catch (error) {
      await stop();
      _emitState(
        LabWebBridgeState(
          isRunning: false,
          error: error.toString(),
        ),
      );
      rethrow;
    }

    final urls = await _discoverUrls(address, server.port);
    _emitState(
      LabWebBridgeState(
        isRunning: true,
        port: server.port,
        urls: urls,
        pin: pin,
        connectedClients: 0,
      ),
    );
  }

  /// Stops the server, closes active WebSocket clients, and cancels DB watches.
  Future<void> stop() async {
    _syncDebounceTimer?.cancel();
    _syncDebounceTimer = null;
    _pendingSyncReasons.clear();

    final subs = List<StreamSubscription<dynamic>>.of(_dbSubscriptions);
    _dbSubscriptions.clear();
    for (final sub in subs) {
      await sub.cancel();
    }

    final clients = List<_WsClient>.of(_wsClients);
    _wsClients.clear();
    for (final client in clients) {
      await client.subscription?.cancel();
      try {
        await client.close();
      } catch (_) {}
    }

    _activeTokens.clear();
    _failedPinAttempts = 0;
    _lockedUntil = null;

    final server = _server;
    _server = null;
    if (server != null) {
      await server.close(force: true);
    }

    if (!_disposed && state != const LabWebBridgeState()) {
      _emitState(const LabWebBridgeState());
    }
  }

  /// Stops the server and releases internal state notifiers permanently.
  Future<void> dispose() async {
    await stop();
    if (_disposed) return;
    _disposed = true;
    _stateNotifier.dispose();
    await _stateStreamController.close();
  }

  /// Schedules a debounced WebSocket `sync` push for [reason].
  void notifySync(String reason) {
    if (!state.isRunning || _disposed) return;
    _pendingSyncReasons.add(reason);
    _syncDebounceTimer?.cancel();
    _syncDebounceTimer = Timer(syncDebounceDuration, _flushSyncBroadcast);
  }

  void _flushSyncBroadcast() {
    if (!state.isRunning || _pendingSyncReasons.isEmpty) {
      _pendingSyncReasons.clear();
      return;
    }

    final reasons = _pendingSyncReasons.toList(growable: false);
    _pendingSyncReasons.clear();
    final primaryReason = reasons.length == 1 ? reasons.first : reasons.join(',');
    final payload = jsonEncode({
      'type': 'sync',
      'reason': primaryReason,
      'reasons': reasons,
    });

    for (final client in List<_WsClient>.of(_wsClients)) {
      try {
        client.send(payload);
      } catch (_) {
        _removeWsClient(client);
      }
    }
  }

  Future<void> _subscribeDbStreams() async {
    final watchedTables = <(String reason, Stream<Object?> stream)>[
      ('materials', db.select(db.materials).watch()),
      ('formulas', db.select(db.formulas).watch()),
      ('formulaItems', db.select(db.formulaItems).watch()),
      ('readyOils', db.select(db.readyOils).watch()),
      ('agingBatches', db.select(db.agingBatches).watch()),
      ('agingEvaluations', db.select(db.agingEvaluations).watch()),
    ];

    final initialEmissions = <Future<void>>[];
    for (final (reason, stream) in watchedTables) {
      final firstSeen = Completer<void>();
      final sub = stream.listen(
        (_) {
          if (!firstSeen.isCompleted) {
            firstSeen.complete();
            return; // Ignore Drift's immediate initial query emission.
          }
          notifySync(reason);
        },
        onError: (_) {
          if (!firstSeen.isCompleted) firstSeen.complete();
        },
        onDone: () {
          if (!firstSeen.isCompleted) firstSeen.complete();
        },
      );
      _dbSubscriptions.add(sub);
      initialEmissions.add(firstSeen.future);
    }

    await Future.wait(initialEmissions);
  }

  Handler _buildPipelineHandler() {
    final router = _buildRouter();
    final middleware = createMiddleware(
      requestHandler: (Request request) {
        if (request.method == 'OPTIONS') {
          return Response(204, headers: {..._corsHeaders, ..._noCacheHeaders});
        }
        final path = request.url.path;
        if (path == 'api/auth' && request.method == 'POST') {
          return null;
        }
        if ((path.startsWith('api/') || path == 'ws') &&
            !_isAuthorized(request)) {
          return _jsonResponse(
            401,
            {'error': 'Unauthorized'},
            extraHeaders: {..._corsHeaders, ..._noCacheHeaders},
          );
        }
        return null;
      },
      responseHandler: (Response response) {
        return response.change(
          headers: {..._corsHeaders, ..._noCacheHeaders},
        );
      },
      errorHandler: (Object error, StackTrace stackTrace) {
        return _jsonResponse(
          500,
          {'error': 'Internal server error'},
          extraHeaders: {..._corsHeaders, ..._noCacheHeaders},
        );
      },
    );

    return const Pipeline().addMiddleware(middleware).addHandler(router.call);
  }

  Router _buildRouter() {
    final router = Router();
    router.get('/', _handleIndex);
    router.post('/api/auth', _handleAuth);
    router.get('/api/snapshot', _requireAuth(_handleSnapshot));
    router.get('/ws', _requireAuth(_handleWebSocket()));

    // Materials
    router.post('/api/materials', _requireAuth(_handleCreateMaterial));
    router.put('/api/materials/<id>', _requireAuthWithId(_handleUpdateMaterial));
    router.delete(
      '/api/materials/<id>',
      _requireAuthWithId(_handleDeleteMaterial),
    );

    // Formulas & Items
    router.post('/api/formulas', _requireAuth(_handleCreateFormula));
    router.put('/api/formulas/<id>', _requireAuthWithId(_handleUpdateFormula));
    router.delete(
      '/api/formulas/<id>',
      _requireAuthWithId(_handleDeleteFormula),
    );
    router.post(
      '/api/formulas/<id>/items',
      _requireAuthWithId(_handleAddFormulaItem),
    );
    router.post(
      '/api/formulas/<id>/smart-paste',
      _requireAuthWithId(_handleSmartPaste),
    );
    router.delete(
      '/api/formula-items/<itemId>',
      _requireAuthWithId(_handleDeleteFormulaItem),
    );

    // Ready Oils
    router.post('/api/ready-oils', _requireAuth(_handleCreateReadyOil));
    router.put(
      '/api/ready-oils/<id>',
      _requireAuthWithId(_handleUpdateReadyOil),
    );
    router.delete(
      '/api/ready-oils/<id>',
      _requireAuthWithId(_handleDeleteReadyOil),
    );

    // Aging Batches & Evaluations
    router.post('/api/aging-batches', _requireAuth(_handleCreateAgingBatch));
    router.post(
      '/api/aging-batches/<id>/evaluations',
      _requireAuthWithId(_handleCreateAgingEvaluation),
    );
    router.post(
      '/api/aging-batches/<id>/complete',
      _requireAuthWithId(_handleCompleteAgingBatch),
    );
    router.delete(
      '/api/aging-batches/<id>',
      _requireAuthWithId(_handleDeleteAgingBatch),
    );

    // Pricing Defaults
    router.put('/api/pricing-defaults', _requireAuth(_handleUpdatePricing));

    // Backups & Restore
    router.get('/api/backup/json', _requireAuth(_handleBackupJson));
    router.get('/api/backup/zip', _requireAuth(_handleBackupZip));
    router.post('/api/backup/restore', _requireAuth(_handleBackupRestore));

    return router;
  }

  Handler _requireAuth(Handler inner) {
    return (Request request) {
      if (!_isAuthorized(request)) {
        return _jsonResponse(401, {'error': 'Unauthorized'});
      }
      return inner(request);
    };
  }

  Future<Response> Function(Request, String) _requireAuthWithId(
    Future<Response> Function(Request, String) inner,
  ) {
    return (Request request, String id) async {
      if (!_isAuthorized(request)) {
        return _jsonResponse(401, {'error': 'Unauthorized'});
      }
      return inner(request, id);
    };
  }

  Future<Response> _handleIndex(Request request) async {
    final html = await _htmlLoader();
    return Response.ok(
      html,
      headers: const {'Content-Type': 'text/html; charset=utf-8'},
    );
  }

  Future<Response> _handleAuth(Request request) async {
    final now = _clock();
    final lockedUntil = _lockedUntil;
    if (lockedUntil != null) {
      if (now.isBefore(lockedUntil)) {
        final retrySeconds =
            (lockedUntil.difference(now).inMilliseconds / 1000)
                .ceil()
                .clamp(1, lockoutDuration.inSeconds);
        return _jsonResponse(
          429,
          {
            'error': 'Too many failed PIN attempts. Try again later.',
            'retryAfterSeconds': retrySeconds,
          },
          extraHeaders: {'Retry-After': retrySeconds.toString()},
        );
      }
      _lockedUntil = null;
      _failedPinAttempts = 0;
    }

    final payload = await _readJsonBody(request);
    if (payload == null) {
      return _jsonResponse(400, {'error': 'Invalid JSON payload'});
    }

    final rawPin = payload['pin'];
    if (rawPin is! String || rawPin.trim().isEmpty) {
      return _jsonResponse(400, {'error': 'PIN is required'});
    }

    final activePin = state.pin;
    if (activePin == null || !_constantTimeEquals(rawPin.trim(), activePin)) {
      _failedPinAttempts += 1;
      if (_failedPinAttempts >= maxFailedPinAttempts) {
        _lockedUntil = now.add(lockoutDuration);
      }
      return _jsonResponse(401, {'error': 'Invalid PIN'});
    }

    _failedPinAttempts = 0;
    _lockedUntil = null;
    final token = _generateToken();
    _activeTokens.add(token);
    return _jsonResponse(200, {'token': token});
  }

  Future<Response> _handleSnapshot(Request request) async {
    final snapshot = await _buildSnapshotPayload();
    return _jsonResponse(200, snapshot);
  }

  Future<Response> _handleCreateMaterial(Request request) async {
    final body = await _readJsonBody(request);
    if (body == null) {
      return _jsonResponse(400, {'error': 'Invalid JSON payload'});
    }
    final name = _readNonEmptyString(body['name']);
    if (name == null) {
      return _jsonResponse(400, {'error': 'Material name is required'});
    }

    final id = _readNonEmptyString(body['id']) ?? _newId();
    final now = _clock();
    final categories = _encodeStringList(body['categories']) ??
        (body['category'] is String && (body['category'] as String).trim().isNotEmpty
            ? jsonEncode([(body['category'] as String).trim()])
            : null);
    final hazards = _encodeStringList(body['hazardPictograms']);

    await materialsRepository.createOrUpdateMaterial(
      MaterialsCompanion.insert(
        id: id,
        name: name,
        casNumber: _optString(body['casNumber']),
        botanicalName: _optString(body['botanicalName']),
        iupacName: _optString(body['iupacName']),
        description: _optString(body['description']),
        pyramidNote: _optRequiredString(body['pyramidNote']),
        categoriesJson: categories != null ? Value(categories) : const Value.absent(),
        hazardPictogramsJson:
            hazards != null ? Value(hazards) : const Value.absent(),
        density: _optNullableDouble(body['density']),
        dilutionPercent:
            _optDouble(body['dilutionPercent']) ?? const Value.absent(),
        defaultSolvent: _optString(body['defaultSolvent']),
        intensity: _optInt(body['intensity']) ?? const Value.absent(),
        odorLife: _optString(body['odorLife']),
        tgscUrl: _optString(body['tgscUrl']),
        stockGrams: _optDouble(body['stockGrams']) ?? const Value.absent(),
        costPerGram: _optDouble(body['costPerGram']) ?? const Value.absent(),
        idealMaxPercent: _optNullableDouble(body['idealMaxPercent']),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    final saved = await (db.select(db.materials)..where((t) => t.id.equals(id)))
        .getSingle();
    return _jsonResponse(201, saved.toJson(serializer: _apiSerializer));
  }

  Future<Response> _handleUpdateMaterial(Request request, String id) async {
    final existing = await (db.select(db.materials)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) {
      return _jsonResponse(404, {'error': 'Material not found'});
    }
    final body = await _readJsonBody(request);
    if (body == null) {
      return _jsonResponse(400, {'error': 'Invalid JSON payload'});
    }
    final name = body.containsKey('name') ? _readNonEmptyString(body['name']) : existing.name;
    if (name == null) {
      return _jsonResponse(400, {'error': 'Material name cannot be empty'});
    }
    final categories = _encodeStringList(body['categories']) ??
        (body['category'] is String && (body['category'] as String).trim().isNotEmpty
            ? jsonEncode([(body['category'] as String).trim()])
            : existing.categoriesJson);
    final hazards = _encodeStringList(body['hazardPictograms']) ??
        existing.hazardPictogramsJson;

    await materialsRepository.createOrUpdateMaterial(
      MaterialsCompanion(
        id: Value(id),
        name: Value(name),
        casNumber: body.containsKey('casNumber')
            ? _optString(body['casNumber'], allowNull: true)
            : Value(existing.casNumber),
        botanicalName: body.containsKey('botanicalName')
            ? _optString(body['botanicalName'], allowNull: true)
            : Value(existing.botanicalName),
        iupacName: body.containsKey('iupacName')
            ? _optString(body['iupacName'], allowNull: true)
            : Value(existing.iupacName),
        description: body.containsKey('description')
            ? _optString(body['description'], allowNull: true)
            : Value(existing.description),
        pyramidNote: Value(_readNonEmptyString(body['pyramidNote']) ?? existing.pyramidNote),
        categoriesJson: Value(categories),
        hazardPictogramsJson: Value(hazards),
        density: body.containsKey('density')
            ? Value(_readDouble(body['density']))
            : Value(existing.density),
        dilutionPercent:
            Value(_readDouble(body['dilutionPercent']) ?? existing.dilutionPercent),
        defaultSolvent: body.containsKey('defaultSolvent')
            ? _optString(body['defaultSolvent'], allowNull: true)
            : Value(existing.defaultSolvent),
        intensity: Value(_readInt(body['intensity']) ?? existing.intensity),
        odorLife: body.containsKey('odorLife')
            ? _optString(body['odorLife'], allowNull: true)
            : Value(existing.odorLife),
        tgscUrl: body.containsKey('tgscUrl')
            ? _optString(body['tgscUrl'], allowNull: true)
            : Value(existing.tgscUrl),
        stockGrams: Value(_readDouble(body['stockGrams']) ?? existing.stockGrams),
        costPerGram: Value(_readDouble(body['costPerGram']) ?? existing.costPerGram),
        idealMaxPercent: body.containsKey('idealMaxPercent')
            ? Value(_readDouble(body['idealMaxPercent']))
            : Value(existing.idealMaxPercent),
        createdAt: Value(existing.createdAt),
        updatedAt: Value(_clock()),
      ),
    );
    final updated = await (db.select(db.materials)..where((t) => t.id.equals(id)))
        .getSingle();
    return _jsonResponse(200, updated.toJson(serializer: _apiSerializer));
  }

  Future<Response> _handleDeleteMaterial(Request request, String id) async {
    final deleted = await materialsRepository.deleteMaterial(id);
    if (deleted == 0) {
      return _jsonResponse(404, {'error': 'Material not found'});
    }
    return _jsonResponse(200, {'deleted': true, 'id': id});
  }

  Future<Response> _handleCreateFormula(Request request) async {
    final body = await _readJsonBody(request);
    if (body == null) {
      return _jsonResponse(400, {'error': 'Invalid JSON payload'});
    }
    final name = _readNonEmptyString(body['name']);
    if (name == null) {
      return _jsonResponse(400, {'error': 'Formula name is required'});
    }

    final id = _readNonEmptyString(body['id']) ?? _newId();
    final now = _clock();
    final targetConc = _readDouble(
      body['targetConcentrationPercent'] ?? body['targetConcentration'],
    );
    final description = body['description'] ?? body['notes'];

    await formulasRepository.createFormula(
      FormulasCompanion.insert(
        id: id,
        name: name,
        version: _optRequiredString(body['version']),
        description: _optString(description),
        targetConcentrationPercent:
            targetConc != null ? Value(targetConc) : const Value.absent(),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    final saved = await (db.select(db.formulas)..where((t) => t.id.equals(id)))
        .getSingle();
    return _jsonResponse(201, saved.toJson(serializer: _apiSerializer));
  }

  Future<Response> _handleUpdateFormula(Request request, String id) async {
    final existing = await (db.select(db.formulas)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) {
      return _jsonResponse(404, {'error': 'Formula not found'});
    }
    final body = await _readJsonBody(request);
    if (body == null) {
      return _jsonResponse(400, {'error': 'Invalid JSON payload'});
    }
    final name = body.containsKey('name') ? _readNonEmptyString(body['name']) : existing.name;
    if (name == null) {
      return _jsonResponse(400, {'error': 'Formula name cannot be empty'});
    }
    final targetConc = _readDouble(
      body['targetConcentrationPercent'] ?? body['targetConcentration'],
    );
    final hasDesc = body.containsKey('description') || body.containsKey('notes');
    final descVal = body['description'] ?? body['notes'];

    await formulasRepository.updateFormula(
      FormulasCompanion(
        id: Value(id),
        name: Value(name),
        version: Value(_readNonEmptyString(body['version']) ?? existing.version),
        description: hasDesc
            ? _optString(descVal, allowNull: true)
            : Value(existing.description),
        targetConcentrationPercent: Value(
          targetConc ?? existing.targetConcentrationPercent,
        ),
        updatedAt: Value(_clock()),
      ),
    );
    final updated = await (db.select(db.formulas)..where((t) => t.id.equals(id)))
        .getSingle();
    return _jsonResponse(200, updated.toJson(serializer: _apiSerializer));
  }

  Future<Response> _handleDeleteFormula(Request request, String id) async {
    final deleted = await formulasRepository.deleteFormula(id);
    if (deleted == 0) {
      return _jsonResponse(404, {'error': 'Formula not found'});
    }
    return _jsonResponse(200, {'deleted': true, 'id': id});
  }

  Future<Response> _handleAddFormulaItem(Request request, String id) async {
    final formula = await (db.select(db.formulas)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (formula == null) {
      return _jsonResponse(404, {'error': 'Formula not found'});
    }
    final body = await _readJsonBody(request);
    if (body == null) {
      return _jsonResponse(400, {'error': 'Invalid JSON payload'});
    }
    final materialId = _readNonEmptyString(body['materialId']);
    final ppt = _readDouble(body['partsPerThousand']);
    if (materialId == null || ppt == null || ppt <= 0) {
      return _jsonResponse(
        400,
        {'error': 'materialId and positive partsPerThousand are required'},
      );
    }
    final mat = await (db.select(db.materials)
          ..where((t) => t.id.equals(materialId)))
        .getSingleOrNull();
    if (mat == null) {
      return _jsonResponse(404, {'error': 'Material not found'});
    }

    final itemId = _readNonEmptyString(body['id']) ?? _newId();
    final dilution = _readDouble(body['specifiedDilutionPercent']) ?? 100.0;

    await formulasRepository.addOrUpdateItem(
      FormulaItemsCompanion.insert(
        id: itemId,
        formulaId: id,
        materialId: materialId,
        partsPerThousand: ppt,
        specifiedDilutionPercent: Value(dilution),
        notes: _optString(body['notes']),
      ),
    );
    final saved = await (db.select(db.formulaItems)
          ..where((t) => t.id.equals(itemId)))
        .getSingle();
    return _jsonResponse(201, saved.toJson(serializer: _apiSerializer));
  }

  Future<Response> _handleSmartPaste(Request request, String id) async {
    final formula = await (db.select(db.formulas)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (formula == null) {
      return _jsonResponse(404, {'error': 'Formula not found'});
    }
    final body = await _readJsonBody(request);
    if (body == null) {
      return _jsonResponse(400, {'error': 'Invalid JSON payload'});
    }
    final text = _readNonEmptyString(body['text']);
    if (text == null) {
      return _jsonResponse(400, {'error': 'text is required'});
    }

    final catalog = await db.select(db.materials).get();
    final parsed = FormulaTextParser.parseLines(text, catalog);
    final matched = parsed.where((p) => p.matchedMaterial != null).toList();
    final unmatched = parsed
        .where((p) => p.matchedMaterial == null)
        .map((p) => p.rawName)
        .toList(growable: false);

    if (matched.isNotEmpty) {
      await formulasRepository.addFormulaItemsBatch(
        id,
        matched
            .map(
              (p) => (
                materialId: p.matchedMaterial!.id,
                ppt: p.amount,
                dilutionPercent: p.dilutionPercent,
                notes: null,
              ),
            )
            .toList(growable: false),
      );
    }

    return _jsonResponse(200, {
      'addedCount': matched.length,
      'unmatchedNames': unmatched,
    });
  }

  Future<Response> _handleDeleteFormulaItem(
    Request request,
    String itemId,
  ) async {
    final existing = await (db.select(db.formulaItems)
          ..where((t) => t.id.equals(itemId)))
        .getSingleOrNull();
    if (existing == null) {
      return _jsonResponse(404, {'error': 'Formula item not found'});
    }
    await formulasRepository.deleteItem(itemId);
    return _jsonResponse(200, {'deleted': true, 'id': itemId});
  }

  Future<Response> _handleCreateReadyOil(Request request) async {
    final body = await _readJsonBody(request);
    if (body == null) {
      return _jsonResponse(400, {'error': 'Invalid JSON payload'});
    }
    final name = _readNonEmptyString(body['name']);
    if (name == null) {
      return _jsonResponse(400, {'error': 'Ready oil name is required'});
    }
    final id = _readNonEmptyString(body['id']) ?? _newId();
    final now = _clock();

    await readyOilsRepository.createOrUpdateReadyOil(
      ReadyOilsCompanion.insert(
        id: id,
        name: name,
        supplier: _optString(body['supplier']),
        lotNumber: _optString(body['lotNumber']),
        stockGrams: _optDouble(body['stockGrams']) ?? const Value.absent(),
        costPerGram: _optDouble(body['costPerGram']) ?? const Value.absent(),
        recommendedDosagePercent:
            _optNullableDouble(body['recommendedDosagePercent']),
        ifraMaxPercent: _optNullableDouble(body['ifraMaxPercent']),
        flashPoint: _optNullableDouble(body['flashPoint']),
        notes: _optString(body['notes']),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    final saved = await (db.select(db.readyOils)..where((t) => t.id.equals(id)))
        .getSingle();
    return _jsonResponse(201, saved.toJson(serializer: _apiSerializer));
  }

  Future<Response> _handleUpdateReadyOil(Request request, String id) async {
    final existing = await (db.select(db.readyOils)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) {
      return _jsonResponse(404, {'error': 'Ready oil not found'});
    }
    final body = await _readJsonBody(request);
    if (body == null) {
      return _jsonResponse(400, {'error': 'Invalid JSON payload'});
    }
    final name = body.containsKey('name') ? _readNonEmptyString(body['name']) : existing.name;
    if (name == null) {
      return _jsonResponse(400, {'error': 'Ready oil name cannot be empty'});
    }

    await readyOilsRepository.createOrUpdateReadyOil(
      ReadyOilsCompanion(
        id: Value(id),
        name: Value(name),
        supplier: body.containsKey('supplier')
            ? _optString(body['supplier'], allowNull: true)
            : Value(existing.supplier),
        lotNumber: body.containsKey('lotNumber')
            ? _optString(body['lotNumber'], allowNull: true)
            : Value(existing.lotNumber),
        stockGrams: Value(_readDouble(body['stockGrams']) ?? existing.stockGrams),
        costPerGram: Value(_readDouble(body['costPerGram']) ?? existing.costPerGram),
        recommendedDosagePercent: body.containsKey('recommendedDosagePercent')
            ? Value(_readDouble(body['recommendedDosagePercent']))
            : Value(existing.recommendedDosagePercent),
        ifraMaxPercent: body.containsKey('ifraMaxPercent')
            ? Value(_readDouble(body['ifraMaxPercent']))
            : Value(existing.ifraMaxPercent),
        flashPoint: body.containsKey('flashPoint')
            ? Value(_readDouble(body['flashPoint']))
            : Value(existing.flashPoint),
        notes: body.containsKey('notes')
            ? _optString(body['notes'], allowNull: true)
            : Value(existing.notes),
        createdAt: Value(existing.createdAt),
        updatedAt: Value(_clock()),
      ),
    );
    final updated = await (db.select(db.readyOils)..where((t) => t.id.equals(id)))
        .getSingle();
    return _jsonResponse(200, updated.toJson(serializer: _apiSerializer));
  }

  Future<Response> _handleDeleteReadyOil(Request request, String id) async {
    final deleted = await readyOilsRepository.deleteReadyOil(id);
    if (deleted == 0) {
      return _jsonResponse(404, {'error': 'Ready oil not found'});
    }
    return _jsonResponse(200, {'deleted': true, 'id': id});
  }

  Future<Response> _handleCreateAgingBatch(Request request) async {
    final body = await _readJsonBody(request);
    if (body == null) {
      return _jsonResponse(400, {'error': 'Invalid JSON payload'});
    }
    final name = _readNonEmptyString(body['name'] ?? body['batchName']);
    if (name == null) {
      return _jsonResponse(400, {'error': 'Batch name is required'});
    }
    final id = _readNonEmptyString(body['id']) ?? _newId();
    final now = _clock();
    final batchNumber = _readNonEmptyString(body['batchNumber']) ??
        'B-${now.year}-${id.substring(0, 4).toUpperCase()}';
    final totalWeight =
        _readDouble(body['totalWeightGrams'] ?? body['batchWeightGrams']) ??
            50.0;
    final targetDays =
        _readInt(body['targetAgingDays'] ?? body['targetDays']) ?? 30;

    await agingRepository.updateAgingBatch(
      AgingBatchesCompanion.insert(
        id: id,
        batchNumber: batchNumber,
        name: name,
        sourceType: _readNonEmptyString(body['sourceType']) ?? 'formula',
        sourceId: _readNonEmptyString(body['sourceId']) ?? 'web',
        stage: _readNonEmptyString(body['stage']) ?? 'maceration',
        totalWeightGrams: totalWeight,
        concentrationPercent:
            _readDouble(body['concentrationPercent']) ?? 20.0,
        alcoholType: _optString(body['alcoholType']),
        waterPercent: _optDouble(body['waterPercent']) ?? const Value.absent(),
        startDate: _parseDate(body['startDate']) ?? now,
        targetAgingDays: Value(targetDays),
        status: Value(_readNonEmptyString(body['status']) ?? 'active'),
        createdAt: Value(now),
      ),
    );
    final saved = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals(id)))
        .getSingle();
    return _jsonResponse(201, saved.toJson(serializer: _apiSerializer));
  }

  Future<Response> _handleCreateAgingEvaluation(
    Request request,
    String id,
  ) async {
    final batch = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (batch == null) {
      return _jsonResponse(404, {'error': 'Aging batch not found'});
    }
    final body = await _readJsonBody(request);
    if (body == null) {
      return _jsonResponse(400, {'error': 'Invalid JSON payload'});
    }
    final evalId = _readNonEmptyString(body['id']) ?? _newId();
    final now = _clock();
    final dayNumber = _readInt(body['dayNumber']) ??
        (now.difference(batch.startDate).inDays.clamp(0, 9999));
    final softness = (_readInt(body['alcoholSoftness'] ?? body['rating']) ?? 3)
        .clamp(1, 5);
    final harmony = (_readInt(body['harmonyScore'] ?? body['rating']) ?? 3)
        .clamp(1, 5);

    await agingRepository.logEvaluation(
      AgingEvaluationsCompanion.insert(
        id: evalId,
        batchId: id,
        evaluationDate: _parseDate(body['evaluationDate']) ?? now,
        dayNumber: dayNumber,
        clarity: _readNonEmptyString(body['clarity']) ?? 'crystal_clear',
        colorDescription:
            _readNonEmptyString(body['colorDescription']) ?? 'Pale Straw',
        alcoholSoftness: softness,
        harmonyScore: harmony,
        perfumerNotes: _optString(body['perfumerNotes'] ?? body['notes']),
        isChillFiltered: Value(body['isChillFiltered'] == true),
      ),
    );
    final saved = await (db.select(db.agingEvaluations)
          ..where((t) => t.id.equals(evalId)))
        .getSingle();
    return _jsonResponse(201, saved.toJson(serializer: _apiSerializer));
  }

  Future<Response> _handleCompleteAgingBatch(Request request, String id) async {
    final existing = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) {
      return _jsonResponse(404, {'error': 'Aging batch not found'});
    }
    await agingRepository.completeAgingBatch(id);
    final batch = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals(id)))
        .getSingle();
    return _jsonResponse(200, batch.toJson(serializer: _apiSerializer));
  }

  Future<Response> _handleDeleteAgingBatch(Request request, String id) async {
    final deleted = await agingRepository.deleteAgingBatch(id);
    if (deleted == 0) {
      return _jsonResponse(404, {'error': 'Aging batch not found'});
    }
    return _jsonResponse(200, {'deleted': true, 'id': id});
  }

  Future<Response> _handleUpdatePricing(Request request) async {
    final body = await _readJsonBody(request);
    if (body == null) {
      return _jsonResponse(400, {'error': 'Invalid JSON payload'});
    }
    final merged = <String, dynamic>{
      ...readPricingDefaults().toJson(),
      ...body,
    };
    final updated = PricingDefaults.fromJson(merged).sanitized();
    await writePricingDefaults(updated);
    notifySync('pricingDefaults');
    return _jsonResponse(200, updated.toJson());
  }

  Future<Response> _handleBackupJson(Request request) async {
    final jsonString = await backupService.buildBackupJsonString();
    return Response.ok(
      jsonString,
      headers: const {
        'Content-Type': 'application/json; charset=utf-8',
        'Content-Disposition': 'attachment; filename="perfumery_backup.json"',
      },
    );
  }

  Future<Response> _handleBackupZip(Request request) async {
    final bytes = await backupService.buildBackupZipBytes();
    return Response.ok(
      bytes,
      headers: const {
        'Content-Type': 'application/zip',
        'Content-Disposition': 'attachment; filename="perfumery_backup.zip"',
      },
    );
  }

  Future<Response> _handleBackupRestore(Request request) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in request.read()) {
      builder.add(chunk);
    }
    final bytes = builder.takeBytes();
    if (bytes.isEmpty) {
      return _jsonResponse(400, {'error': 'Empty backup payload'});
    }
    try {
      final map = LabBackupService.decodeBackupBytes(bytes);
      final count = await backupService.importBackupMap(map);
      return _jsonResponse(200, {'restoredCount': count});
    } on FormatException catch (e) {
      return _jsonResponse(400, {'error': e.message});
    } catch (_) {
      return _jsonResponse(400, {'error': 'Invalid backup file'});
    }
  }

  String _newId() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20, 32)}';
  }

  String? _readNonEmptyString(Object? raw) {
    if (raw is! String) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Value<String> _optRequiredString(Object? raw) {
    final trimmed = _readNonEmptyString(raw);
    return trimmed == null ? const Value.absent() : Value(trimmed);
  }

  Value<String?> _optString(Object? raw, {bool allowNull = false}) {
    if (raw == null) return allowNull ? const Value(null) : const Value.absent();
    if (raw is! String) return const Value.absent();
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return allowNull ? const Value(null) : const Value.absent();
    }
    return Value(trimmed);
  }

  double? _readDouble(Object? raw) {
    if (raw is num && raw.isFinite) return raw.toDouble();
    if (raw is String) return double.tryParse(raw.trim());
    return null;
  }

  Value<double>? _optDouble(Object? raw) {
    final v = _readDouble(raw);
    return v != null ? Value(v) : null;
  }

  Value<double?> _optNullableDouble(Object? raw) {
    final v = _readDouble(raw);
    return v != null ? Value(v) : const Value.absent();
  }

  int? _readInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num && raw.isFinite) return raw.round();
    if (raw is String) return int.tryParse(raw.trim());
    return null;
  }

  Value<int>? _optInt(Object? raw) {
    final v = _readInt(raw);
    return v != null ? Value(v) : null;
  }

  String? _encodeStringList(Object? raw) {
    if (raw is! List) return null;
    return jsonEncode(raw.map((e) => e.toString()).toList(growable: false));
  }

  DateTime? _parseDate(Object? raw) {
    if (raw is! String) return null;
    return DateTime.tryParse(raw.trim());
  }

  Handler _handleWebSocket() {
    return webSocketHandler(
      (channel, _) {
        if (!state.isRunning || _disposed) {
          channel.sink.close(1000, 'Server stopped');
          return;
        }

        late final _WsClient client;
        client = _WsClient(
          send: (msg) => channel.sink.add(msg),
          close: () => channel.sink.close(1000, 'Server stopped'),
        );

        _wsClients.add(client);
        _emitState(state.copyWith(connectedClients: _wsClients.length));

        client.subscription = channel.stream.listen(
          (message) {
            if (message == 'ping') {
              try {
                client.send(jsonEncode({'type': 'pong'}));
              } catch (_) {}
              return;
            }
            if (message is String && message.startsWith('{')) {
              try {
                final decoded = jsonDecode(message);
                if (decoded is Map && decoded['type'] == 'ping') {
                  client.send(jsonEncode({'type': 'pong'}));
                }
              } catch (_) {}
            }
          },
          onDone: () => _removeWsClient(client),
          onError: (_) => _removeWsClient(client),
          cancelOnError: true,
        );
      },
      pingInterval: const Duration(seconds: 20),
    );
  }

  void _removeWsClient(_WsClient client) {
    final removed = _wsClients.remove(client);
    unawaited(client.subscription?.cancel() ?? Future<void>.value());
    if (removed && state.isRunning && !_disposed) {
      _emitState(state.copyWith(connectedClients: _wsClients.length));
    }
  }

  Future<Map<String, dynamic>> _buildSnapshotPayload() async {
    final data = await db.transaction(() async {
      final materials = await (db.select(db.materials)
            ..orderBy([
              (t) => OrderingTerm(expression: t.name, mode: OrderingMode.asc),
            ]))
          .get();
      final formulas = await (db.select(db.formulas)
            ..orderBy([
              (t) =>
                  OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
            ]))
          .get();
      final formulaItems = await db.select(db.formulaItems).get();
      final readyOils = await (db.select(db.readyOils)
            ..orderBy([
              (t) => OrderingTerm(expression: t.name, mode: OrderingMode.asc),
            ]))
          .get();
      final agingBatches = await (db.select(db.agingBatches)
            ..orderBy([
              (t) =>
                  OrderingTerm(expression: t.startDate, mode: OrderingMode.desc),
            ]))
          .get();
      final agingEvaluations = await (db.select(db.agingEvaluations)
            ..orderBy([
              (t) => OrderingTerm(
                    expression: t.evaluationDate,
                    mode: OrderingMode.desc,
                  ),
            ]))
          .get();

      return (
        materials: materials,
        formulas: formulas,
        formulaItems: formulaItems,
        readyOils: readyOils,
        agingBatches: agingBatches,
        agingEvaluations: agingEvaluations,
      );
    });

    final itemsByFormula = <String, List<Map<String, dynamic>>>{};
    for (final item in data.formulaItems) {
      itemsByFormula
          .putIfAbsent(item.formulaId, () => <Map<String, dynamic>>[])
          .add(item.toJson(serializer: _apiSerializer));
    }

    final appVersion = await _resolveAppVersion();

    return {
      'materials': data.materials
          .map((m) => m.toJson(serializer: _apiSerializer))
          .toList(growable: false),
      'formulas': data.formulas
          .map(
            (f) => <String, dynamic>{
              ...f.toJson(serializer: _apiSerializer),
              'items': itemsByFormula[f.id] ?? const <Map<String, dynamic>>[],
            },
          )
          .toList(growable: false),
      'readyOils': data.readyOils
          .map((o) => o.toJson(serializer: _apiSerializer))
          .toList(growable: false),
      'agingBatches': data.agingBatches
          .map((b) => b.toJson(serializer: _apiSerializer))
          .toList(growable: false),
      'agingEvaluations': data.agingEvaluations
          .map((e) => e.toJson(serializer: _apiSerializer))
          .toList(growable: false),
      'pricingDefaults': readPricingDefaults().toJson(),
      'appVersion': appVersion,
      'serverTime': _clock().toUtc().toIso8601String(),
    };
  }

  Future<String> _resolveAppVersion() async {
    final loader = appVersionLoader;
    if (loader != null) {
      return loader();
    }
    try {
      final info = await PackageInfo.fromPlatform();
      if (info.version.isNotEmpty) {
        return info.buildNumber.isNotEmpty
            ? '${info.version}+${info.buildNumber}'
            : info.version;
      }
    } catch (_) {
      // Headless unit tests without platform channels fall back cleanly.
    }
    return '1.0.3+4';
  }

  Future<Map<String, dynamic>?> _readJsonBody(Request request) async {
    try {
      final raw = await request.readAsString();
      if (raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return null;
    } catch (_) {
      return null;
    }
  }

  Response _jsonResponse(
    int statusCode,
    Object body, {
    Map<String, String>? extraHeaders,
  }) {
    return Response(
      statusCode,
      body: jsonEncode(body),
      headers: {
        'Content-Type': 'application/json; charset=utf-8',
        ...?extraHeaders,
      },
    );
  }

  String _generateToken() {
    final bytes = List<int>.generate(32, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  String? _extractToken(Request request) {
    final authHeader = request.headers['authorization'];
    if (authHeader != null) {
      final trimmed = authHeader.trim();
      if (trimmed.length > 7 &&
          trimmed.substring(0, 7).toLowerCase() == 'bearer ') {
        final token = trimmed.substring(7).trim();
        if (token.isNotEmpty) return token;
      }
    }
    final queryToken = request.url.queryParameters['token']?.trim();
    if (queryToken != null && queryToken.isNotEmpty) {
      return queryToken;
    }
    return null;
  }

  bool _isAuthorized(Request request) {
    final token = _extractToken(request);
    if (token == null || _activeTokens.isEmpty) return false;
    var matched = false;
    for (final candidate in _activeTokens) {
      if (_constantTimeEquals(token, candidate)) {
        matched = true;
      }
    }
    return matched;
  }

  bool _constantTimeEquals(String a, String b) {
    final aBytes = utf8.encode(a);
    final bBytes = utf8.encode(b);
    if (aBytes.length != bBytes.length) return false;
    var diff = 0;
    for (var i = 0; i < aBytes.length; i++) {
      diff |= aBytes[i] ^ bBytes[i];
    }
    return diff == 0;
  }

  Future<List<String>> _discoverUrls(
    InternetAddress boundAddress,
    int port,
  ) async {
    if (boundAddress.isLoopback || boundAddress != InternetAddress.anyIPv4) {
      return ['http://${boundAddress.address}:$port'];
    }

    final lanAddresses = <String>{};
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
        includeLoopback: false,
      );
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          if (!addr.isLoopback) {
            lanAddresses.add(addr.address);
          }
        }
      }
    } catch (_) {
      // Ignore interface enumeration failures and fall back to loopback.
    }

    if (lanAddresses.isEmpty) {
      return ['http://127.0.0.1:$port'];
    }

    final sorted = lanAddresses.toList()
      ..sort((a, b) => _lanPriority(a).compareTo(_lanPriority(b)));
    return sorted.map((ip) => 'http://$ip:$port').toList(growable: false);
  }

  int _lanPriority(String ip) {
    if (ip.startsWith('192.168.')) return 0;
    if (ip.startsWith('10.')) return 1;
    if (ip.startsWith('172.')) return 2;
    return 3;
  }
}

/// Riverpod controller managing the local [LabWebBridgeService] lifecycle.
class LabWebBridgeNotifier extends Notifier<LabWebBridgeState> {
  LabWebBridgeService? _service;
  StreamSubscription<LabWebBridgeState>? _sub;

  @override
  LabWebBridgeState build() {
    final service = LabWebBridgeService(
      db: ref.read(databaseProvider),
      materialsRepository: ref.read(materialsRepositoryProvider),
      formulasRepository: ref.read(formulasRepositoryProvider),
      readyOilsRepository: ref.read(readyOilsRepositoryProvider),
      agingRepository: ref.read(agingRepositoryProvider),
      backupService: ref.read(labBackupServiceProvider),
      readPricingDefaults: () =>
          ref.read(appPreferencesProvider).pricingDefaults,
      writePricingDefaults: (next) =>
          ref.read(appPreferencesProvider.notifier).setPricingDefaults(next),
    );
    _service = service;
    _sub = service.stateStream.listen((next) {
      state = next;
    });
    ref.onDispose(() {
      unawaited(_sub?.cancel() ?? Future<void>.value());
      unawaited(service.dispose());
    });
    return service.state;
  }

  /// Starts the local Wi-Fi Lab Bridge server on the default LAN port.
  Future<void> start() async {
    await _service?.start();
  }

  /// Stops the local Wi-Fi Lab Bridge server and closes active clients.
  Future<void> stop() async {
    await _service?.stop();
  }
}

final labWebBridgeProvider =
    NotifierProvider<LabWebBridgeNotifier, LabWebBridgeState>(
  LabWebBridgeNotifier.new,
);
