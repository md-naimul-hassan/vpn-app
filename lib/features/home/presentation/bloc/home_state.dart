import 'package:equatable/equatable.dart';
import 'package:openvpn_flutter/openvpn_flutter.dart';
import 'package:vpn/features/vpn_list/data/models/vpn_server_model.dart';

class HomeState extends Equatable {
  const HomeState({
    this.selectedServer,
    this.stage = VPNStage.disconnected,
    this.status,
    this.acceptedPublicRelayRisk = false,
    this.userMessage,
    this.requiresRiskConfirmation = false,
  });

  final VpnServer? selectedServer;
  final VPNStage stage;
  final VpnStatus? status;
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

  HomeState copyWith({
    VpnServer? selectedServer,
    bool clearSelectedServer = false,
    VPNStage? stage,
    VpnStatus? status,
    bool clearStatus = false,
    bool? acceptedPublicRelayRisk,
    String? userMessage,
    bool clearUserMessage = false,
    bool? requiresRiskConfirmation,
  }) {
    return HomeState(
      selectedServer: clearSelectedServer
          ? null
          : selectedServer ?? this.selectedServer,
      stage: stage ?? this.stage,
      status: clearStatus ? null : status ?? this.status,
      acceptedPublicRelayRisk:
          acceptedPublicRelayRisk ?? this.acceptedPublicRelayRisk,
      userMessage: clearUserMessage ? null : userMessage ?? this.userMessage,
      requiresRiskConfirmation:
          requiresRiskConfirmation ?? this.requiresRiskConfirmation,
    );
  }

  @override
  List<Object?> get props => [
    selectedServer,
    stage,
    status,
    acceptedPublicRelayRisk,
    userMessage,
    requiresRiskConfirmation,
  ];
}
