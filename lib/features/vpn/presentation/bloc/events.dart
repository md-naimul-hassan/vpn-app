import 'package:equatable/equatable.dart';
import 'package:openvpn_flutter/openvpn_flutter.dart';

import '../../data/models/vpn_server_model.dart';

sealed class VpnEvent extends Equatable {
  const VpnEvent();

  @override
  List<Object?> get props => const [];
}

final class VpnStarted extends VpnEvent {
  const VpnStarted();
}

final class VpnServersRequested extends VpnEvent {
  const VpnServersRequested();
}

final class VpnConnectionToggled extends VpnEvent {
  const VpnConnectionToggled();
}

final class VpnServerSelected extends VpnEvent {
  const VpnServerSelected(this.server);

  final VpnServer server;

  @override
  List<Object?> get props => [server];
}

final class VpnRiskAccepted extends VpnEvent {
  const VpnRiskAccepted();
}

final class VpnRiskDeclined extends VpnEvent {
  const VpnRiskDeclined();
}

final class VpnUserMessageCleared extends VpnEvent {
  const VpnUserMessageCleared();
}

final class VpnStageChanged extends VpnEvent {
  const VpnStageChanged(this.stage);

  final VPNStage stage;

  @override
  List<Object?> get props => [stage];
}

final class VpnStatusChanged extends VpnEvent {
  const VpnStatusChanged(this.status);

  final VpnStatus? status;

  @override
  List<Object?> get props => [status];
}

final class VpnConnectionTimedOut extends VpnEvent {
  const VpnConnectionTimedOut(this.server);

  final VpnServer server;

  @override
  List<Object?> get props => [server];
}
