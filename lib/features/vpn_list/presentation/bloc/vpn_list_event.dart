import 'package:equatable/equatable.dart';

import '../../data/models/vpn_server_model.dart';

sealed class VpnListEvent extends Equatable {
  const VpnListEvent();

  @override
  List<Object?> get props => const [];
}

final class VpnListStarted extends VpnListEvent {
  const VpnListStarted();
}

final class VpnListServersRequested extends VpnListEvent {
  const VpnListServersRequested();
}

final class VpnListServerSelected extends VpnListEvent {
  const VpnListServerSelected(this.server);

  final VpnServer server;

  @override
  List<Object?> get props => [server];
}
