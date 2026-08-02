import 'package:equatable/equatable.dart';
import 'package:openvpn_flutter/openvpn_flutter.dart';
import 'package:vpn/features/vpn_list/data/models/vpn_server_model.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => const [];
}

final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

final class HomeConnectionToggled extends HomeEvent {
  const HomeConnectionToggled();
}

/// Updates the active relay without starting a connection.
final class HomeServerSelected extends HomeEvent {
  const HomeServerSelected(this.server);

  final VpnServer server;

  @override
  List<Object?> get props => [server];
}

final class HomeConnectToServer extends HomeEvent {
  const HomeConnectToServer(this.server);

  final VpnServer server;

  @override
  List<Object?> get props => [server];
}

final class HomeRiskAccepted extends HomeEvent {
  const HomeRiskAccepted();
}

final class HomeRiskDeclined extends HomeEvent {
  const HomeRiskDeclined();
}

final class HomeUserMessageCleared extends HomeEvent {
  const HomeUserMessageCleared();
}

final class HomeStageChanged extends HomeEvent {
  const HomeStageChanged(this.stage);

  final VPNStage stage;

  @override
  List<Object?> get props => [stage];
}

final class HomeStatusChanged extends HomeEvent {
  const HomeStatusChanged(this.status);

  final VpnStatus? status;

  @override
  List<Object?> get props => [status];
}

final class HomeConnectionTimedOut extends HomeEvent {
  const HomeConnectionTimedOut();
}
