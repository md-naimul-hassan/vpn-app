import 'package:equatable/equatable.dart';

import '../../data/models/vpn_server_model.dart';

class VpnListState extends Equatable {
  const VpnListState({
    this.servers = const [],
    this.selectedServer,
    this.loading = false,
    this.loadError,
  });

  final List<VpnServer> servers;
  final VpnServer? selectedServer;
  final bool loading;
  final String? loadError;

  VpnListState copyWith({
    List<VpnServer>? servers,
    VpnServer? selectedServer,
    bool clearSelectedServer = false,
    bool? loading,
    String? loadError,
    bool clearLoadError = false,
  }) {
    return VpnListState(
      servers: servers ?? this.servers,
      selectedServer: clearSelectedServer
          ? null
          : selectedServer ?? this.selectedServer,
      loading: loading ?? this.loading,
      loadError: clearLoadError ? null : loadError ?? this.loadError,
    );
  }

  @override
  List<Object?> get props => [servers, selectedServer, loading, loadError];
}
