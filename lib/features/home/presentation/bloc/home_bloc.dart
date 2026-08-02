import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:openvpn_flutter/openvpn_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vpn/features/vpn_list/data/models/vpn_server_model.dart';
import './home_event.dart';
import './home_state.dart';
export './home_event.dart';
export './home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeConnectionToggled>(_onConnectionToggled);
    on<HomeServerSelected>(_onServerSelected);
    on<HomeConnectToServer>(_onConnectToServer);
    on<HomeRiskAccepted>(_onRiskAccepted);
    on<HomeRiskDeclined>(_onRiskDeclined);
    on<HomeUserMessageCleared>(_onUserMessageCleared);
    on<HomeStageChanged>(_onStageChanged);
    on<HomeStatusChanged>(_onStatusChanged);
    on<HomeConnectionTimedOut>(_onConnectionTimedOut);

    // Timer.periodic(const Duration(seconds: 1), (timer) {
    //   print('Status: ${state.stage}');
    // });

    _engine = OpenVPN(
      onVpnStatusChanged: (status) {
        if (!isClosed) add(HomeStatusChanged(status));
      },
      onVpnStageChanged: (stage, _) {
        if (!isClosed) add(HomeStageChanged(stage));
      },
    );
    add(const HomeStarted());
  }

  late final OpenVPN _engine;

  static const Duration _connectionTimeout = Duration(minutes: 1);

  Timer? _connectionTimer;
  VpnServer? _pendingServer;

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    if (!Platform.isAndroid) return;

    await _engine.initialize(
      localizedDescription: 'OpenShield VPN',
      lastStage: (stage) => add(HomeStageChanged(stage)),
      lastStatus: (status) => add(HomeStatusChanged(status)),
    );
  }

  Future<void> _onConnectionToggled(
    HomeConnectionToggled event,
    Emitter<HomeState> emit,
  ) async {
    if (state.isConnected || state.isBusy) {
      _disconnect(emit);
      return;
    }
    final server = state.selectedServer;
    if (server != null) await _requestOrConnect(server, emit);
  }

  void _onServerSelected(HomeServerSelected event, Emitter<HomeState> emit) {
    emit(state.copyWith(selectedServer: event.server));
  }

  Future<void> _onConnectToServer(
    HomeConnectToServer event,
    Emitter<HomeState> emit,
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
        stage: VPNStage.connecting,
        clearUserMessage: true,
      ),
    );
    await _requestOrConnect(event.server, emit);
  }

  Future<void> _requestOrConnect(
    VpnServer server,
    Emitter<HomeState> emit,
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
    await _startConnection(server, emit);
  }

  Future<void> _onRiskAccepted(
    HomeRiskAccepted event,
    Emitter<HomeState> emit,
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
      await _startConnection(server, emit);
    }
  }

  void _onRiskDeclined(HomeRiskDeclined event, Emitter<HomeState> emit) {
    _pendingServer = null;
    emit(
      state.copyWith(requiresRiskConfirmation: false, clearUserMessage: true),
    );
  }

  void _onUserMessageCleared(
    HomeUserMessageCleared event,
    Emitter<HomeState> emit,
  ) {
    emit(state.copyWith(clearUserMessage: true));
  }

  void _onStageChanged(HomeStageChanged event, Emitter<HomeState> emit) {
    if (event.stage == VPNStage.connected ||
        event.stage == VPNStage.error ||
        event.stage == VPNStage.denied) {
      _connectionTimer?.cancel();
      _connectionTimer = null;
    }
    emit(state.copyWith(stage: event.stage));
  }

  void _onStatusChanged(HomeStatusChanged event, Emitter<HomeState> emit) {
    emit(state.copyWith(status: event.status));
  }

  Future<void> _startConnection(
    VpnServer server,
    Emitter<HomeState> emit,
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
      _watchForConnectionTimeout();
      await _engine.connect(
        server.openVpnConfig,
        '${server.country} public relay',
        username: 'vpn',
        password: 'vpn',
        certIsRequired: true,
      );
    } on Object catch (error) {
      _connectionTimer?.cancel();
      _connectionTimer = null;
      emit(
        state.copyWith(
          stage: VPNStage.disconnected,
          clearStatus: true,
          userMessage: 'Could not start VPN: $error',
        ),
      );
    }
  }

  void _disconnect(Emitter<HomeState> emit) {
    _connectionTimer?.cancel();
    _connectionTimer = null;
    _engine.disconnect();
    emit(
      state.copyWith(
        stage: VPNStage.disconnected,
        clearStatus: true,
        clearUserMessage: true,
      ),
    );
  }

  void _watchForConnectionTimeout() {
    _connectionTimer?.cancel();
    _connectionTimer = Timer(_connectionTimeout, () {
      if (!isClosed && !state.isConnected && state.isBusy) {
        add(const HomeConnectionTimedOut());
      }
    });
  }

  Future<void> _onConnectionTimedOut(
    HomeConnectionTimedOut event,
    Emitter<HomeState> emit,
  ) async {
    if (state.isConnected || !state.isBusy) return;

    _connectionTimer?.cancel();
    _connectionTimer = null;
    _engine.disconnect();

    emit(
      state.copyWith(
        stage: VPNStage.disconnected,
        clearStatus: true,
        userMessage:
            'Could not connect within 1 minute. '
            'Try another server or tap the circle to retry.',
      ),
    );
  }

  @override
  Future<void> close() {
    _connectionTimer?.cancel();
    return super.close();
  }
}
