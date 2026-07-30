import 'package:equatable/equatable.dart';
import 'package:openvpn_flutter/openvpn_flutter.dart';

import '../../data/models/vpn_server_model.dart';

class VpnState extends Equatable {
  const VpnState({
    this.servers = const [],
    this.selectedServer,
    this.stage = VPNStage.disconnected,
    this.status,
    this.loadingServers = false,
    this.loadError,
    this.acceptedPublicRelayRisk = false,
    this.userMessage,
    this.requiresRiskConfirmation = false,
  });

  final List<VpnServer> servers;
  final VpnServer? selectedServer;
  final VPNStage stage;
  final VpnStatus? status;
  final bool loadingServers;
  final String? loadError;
  final bool acceptedPublicRelayRisk;
  final String? userMessage;
  final bool requiresRiskConfirmation;

  bool get isConnected => stage == VPNStage.connected;

  bool get isBusy => const {
    VPNStage.prepare,
    VPNStage.authenticating,
    VPNStage.connecting,
    VPNStage.authentication,
    VPNStage.wait_connection,
    VPNStage.vpn_generate_config,
    VPNStage.get_config,
    VPNStage.tcp_connect,
    VPNStage.udp_connect,
    VPNStage.assign_ip,
    VPNStage.resolve,
    VPNStage.disconnecting,
  }.contains(stage);

  String get stageLabel => switch (stage) {
    VPNStage.connected => 'Connected',
    VPNStage.disconnected => 'Not connected',
    VPNStage.disconnecting => 'Disconnecting…',
    VPNStage.denied => 'Permission denied',
    VPNStage.error => 'Connection failed',
    _ => 'Connecting…',
  };

  VpnState copyWith({
    List<VpnServer>? servers,
    VpnServer? selectedServer,
    bool clearSelectedServer = false,
    VPNStage? stage,
    VpnStatus? status,
    bool clearStatus = false,
    bool? loadingServers,
    String? loadError,
    bool clearLoadError = false,
    bool? acceptedPublicRelayRisk,
    String? userMessage,
    bool clearUserMessage = false,
    bool? requiresRiskConfirmation,
  }) {
    return VpnState(
      servers: servers ?? this.servers,
      selectedServer: clearSelectedServer
          ? null
          : selectedServer ?? this.selectedServer,
      stage: stage ?? this.stage,
      status: clearStatus ? null : status ?? this.status,
      loadingServers: loadingServers ?? this.loadingServers,
      loadError: clearLoadError ? null : loadError ?? this.loadError,
      acceptedPublicRelayRisk:
          acceptedPublicRelayRisk ?? this.acceptedPublicRelayRisk,
      userMessage: clearUserMessage ? null : userMessage ?? this.userMessage,
      requiresRiskConfirmation:
          requiresRiskConfirmation ?? this.requiresRiskConfirmation,
    );
  }

  @override
  List<Object?> get props => [
    servers,
    selectedServer,
    stage,
    status,
    loadingServers,
    loadError,
    acceptedPublicRelayRisk,
    userMessage,
    requiresRiskConfirmation,
  ];
}
