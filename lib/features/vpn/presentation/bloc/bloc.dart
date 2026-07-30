import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:openvpn_flutter/openvpn_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../data/datasources/vpn_gate_datasource.dart';
import '../../data/models/vpn_server_model.dart';
import 'events.dart';
import 'state.dart';

class VpnBloc extends Bloc<VpnEvent, VpnState> {
  VpnBloc({VpnGateDataSource? dataSource})
    : _dataSource = dataSource ?? VpnGateDataSource(),
      _ownsDataSource = dataSource == null,
      super(const VpnState(loadingServers: true)) {
    on<VpnStarted>(_onStarted);
    on<VpnServersRequested>(_onServersRequested);
    on<VpnConnectionToggled>(_onConnectionToggled);
    on<VpnServerSelected>(_onServerSelected);
    on<VpnRiskAccepted>(_onRiskAccepted);
    on<VpnRiskDeclined>(_onRiskDeclined);
    on<VpnUserMessageCleared>(_onUserMessageCleared);
    on<VpnStageChanged>(_onStageChanged);
    on<VpnStatusChanged>(_onStatusChanged);
    on<VpnConnectionTimedOut>(_onConnectionTimedOut);

    _engine = OpenVPN(
      onVpnStatusChanged: (status) {
        if (!isClosed) add(VpnStatusChanged(status));
      },
      onVpnStageChanged: (stage, _) {
        if (!isClosed) add(VpnStageChanged(stage));
      },
    );
    add(const VpnStarted());
  }

  late final OpenVPN _engine;
  final VpnGateDataSource _dataSource;
  final bool _ownsDataSource;

  Timer? _connectionTimer;
  int _connectionAttempt = 0;
  VpnServer? _pendingServer;

  Future<void> _onStarted(VpnStarted event, Emitter<VpnState> emit) async {
    if (!Platform.isAndroid) {
      emit(
        state.copyWith(
          loadingServers: false,
          loadError: 'An Android device is required for VPN connections.',
        ),
      );
      return;
    }

    await _engine.initialize(
      localizedDescription: 'OpenShield VPN',
      lastStage: (stage) => add(VpnStageChanged(stage)),
      lastStatus: (status) => add(VpnStatusChanged(status)),
    );
    add(const VpnServersRequested());
  }

  Future<void> _onServersRequested(
    VpnServersRequested event,
    Emitter<VpnState> emit,
  ) async {
    emit(
      state.copyWith(
        loadingServers: true,
        clearLoadError: true,
        clearUserMessage: true,
      ),
    );
    try {
      final servers = await _dataSource.fetchServers();
      emit(
        state.copyWith(
          servers: servers,
          selectedServer: servers.first,
          loadingServers: false,
          clearLoadError: true,
        ),
      );
    } on VpnGateException catch (error) {
      emit(
        state.copyWith(
          loadingServers: false,
          loadError: error.message,
          clearSelectedServer: state.selectedServer == null,
        ),
      );
    }
  }

  Future<void> _onConnectionToggled(
    VpnConnectionToggled event,
    Emitter<VpnState> emit,
  ) async {
    if (state.isConnected || state.isBusy) {
      _disconnect(emit);
      return;
    }
    final server = state.selectedServer;
    if (server != null) await _requestOrConnect(server, emit);
  }

  Future<void> _onServerSelected(
    VpnServerSelected event,
    Emitter<VpnState> emit,
  ) async {
    _connectionTimer?.cancel();
    _connectionTimer = null;
    if (state.isConnected || state.isBusy) {
      _engine.disconnect();
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    emit(
      state.copyWith(
        selectedServer: event.server,
        stage: VPNStage.disconnected,
        clearUserMessage: true,
      ),
    );
    await _requestOrConnect(event.server, emit);
  }

  Future<void> _requestOrConnect(
    VpnServer server,
    Emitter<VpnState> emit,
  ) async {
    if (!state.acceptedPublicRelayRisk) {
      _pendingServer = server;
      emit(
        state.copyWith(
          selectedServer: server,
          requiresRiskConfirmation: true,
          clearUserMessage: true,
        ),
      );
      return;
    }
    _connectionAttempt = 0;
    await _startConnection(server, emit);
  }

  Future<void> _onRiskAccepted(
    VpnRiskAccepted event,
    Emitter<VpnState> emit,
  ) async {
    emit(
      state.copyWith(
        acceptedPublicRelayRisk: true,
        requiresRiskConfirmation: false,
        clearUserMessage: true,
      ),
    );
    final server = _pendingServer ?? state.selectedServer;
    _pendingServer = null;
    if (server != null) {
      _connectionAttempt = 0;
      await _startConnection(server, emit);
    }
  }

  void _onRiskDeclined(VpnRiskDeclined event, Emitter<VpnState> emit) {
    _pendingServer = null;
    emit(
      state.copyWith(requiresRiskConfirmation: false, clearUserMessage: true),
    );
  }

  void _onUserMessageCleared(
    VpnUserMessageCleared event,
    Emitter<VpnState> emit,
  ) {
    emit(state.copyWith(clearUserMessage: true));
  }

  void _onStageChanged(VpnStageChanged event, Emitter<VpnState> emit) {
    if (event.stage == VPNStage.connected) {
      _connectionTimer?.cancel();
      _connectionTimer = null;
    }
    emit(state.copyWith(stage: event.stage));
  }

  void _onStatusChanged(VpnStatusChanged event, Emitter<VpnState> emit) {
    emit(state.copyWith(status: event.status));
  }

  Future<void> _startConnection(
    VpnServer server,
    Emitter<VpnState> emit,
  ) async {
    try {
      await Permission.notification.request();
      emit(
        state.copyWith(
          selectedServer: server,
          stage: VPNStage.connecting,
          clearUserMessage: true,
        ),
      );
      debugPrint(
        'Connecting to ${server.ip}:${server.port} (${server.protocol})',
      );
      await _engine.connect(
        server.openVpnConfig,
        '${server.country} public relay',
        username: 'vpn',
        password: 'vpn',
        certIsRequired: true,
      );
      _watchForConnectionTimeout(server);
    } on Object catch (error) {
      emit(
        state.copyWith(
          stage: VPNStage.error,
          userMessage: 'Could not start VPN: $error',
        ),
      );
    }
  }

  void _disconnect(Emitter<VpnState> emit) {
    _connectionTimer?.cancel();
    _connectionTimer = null;
    _engine.disconnect();
    emit(state.copyWith(stage: VPNStage.disconnecting, clearUserMessage: true));
  }

  void _watchForConnectionTimeout(VpnServer server) {
    _connectionTimer?.cancel();
    _connectionTimer = Timer(const Duration(seconds: 20), () {
      if (!isClosed && !state.isConnected) {
        add(VpnConnectionTimedOut(server));
      }
    });
  }

  Future<void> _onConnectionTimedOut(
    VpnConnectionTimedOut event,
    Emitter<VpnState> emit,
  ) async {
    if (state.isConnected) return;
    _engine.disconnect();

    final currentIndex = state.servers.indexOf(event.server);
    final nextIndex = currentIndex + 1;
    if (_connectionAttempt >= 2 || nextIndex >= state.servers.length) {
      emit(
        state.copyWith(
          stage: VPNStage.error,
          userMessage:
              'Public relays did not respond. Refresh and try again later.',
        ),
      );
      return;
    }

    _connectionAttempt++;
    final nextServer = state.servers[nextIndex];
    emit(
      state.copyWith(
        selectedServer: nextServer,
        userMessage:
            '${event.server.country} relay timed out. '
            'Trying ${nextServer.country}…',
      ),
    );
    await Future<void>.delayed(const Duration(seconds: 1));
    await _startConnection(nextServer, emit);
  }

  @override
  Future<void> close() {
    _connectionTimer?.cancel();
    if (_ownsDataSource) _dataSource.dispose();
    return super.close();
  }
}
