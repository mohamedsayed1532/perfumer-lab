import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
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
