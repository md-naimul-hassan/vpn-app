import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/vpn_gate_datasource.dart';
import 'vpn_list_event.dart';
import 'vpn_list_state.dart';

export 'vpn_list_event.dart';
export 'vpn_list_state.dart';

class VpnListBloc extends Bloc<VpnListEvent, VpnListState> {
  VpnListBloc({VpnGateDataSource? dataSource})
    : _dataSource = dataSource ?? VpnGateDataSource(),
      _ownsDataSource = dataSource == null,
      super(const VpnListState(loading: true)) {
    on<VpnListStarted>(_onStarted);
    on<VpnListServersRequested>(_onServersRequested);
    on<VpnListServerSelected>(_onServerSelected);
    add(const VpnListStarted());
  }

  final VpnGateDataSource _dataSource;
  final bool _ownsDataSource;

  Future<void> _onStarted(
    VpnListStarted event,
    Emitter<VpnListState> emit,
  ) async {
    if (!Platform.isAndroid) {
      emit(
        state.copyWith(
          loading: false,
          loadError: 'An Android device is required for VPN connections.',
        ),
      );
      return;
    }
    add(const VpnListServersRequested());
  }

  Future<void> _onServersRequested(
    VpnListServersRequested event,
    Emitter<VpnListState> emit,
  ) async {
    emit(state.copyWith(loading: true, clearLoadError: true));
    try {
      final servers = await _dataSource.fetchServers();
      emit(
        state.copyWith(
          servers: servers,
          selectedServer: servers.first,
          loading: false,
          clearLoadError: true,
        ),
      );
    } on VpnGateException catch (error) {
      emit(
        state.copyWith(
          loading: false,
          loadError: error.message,
          clearSelectedServer: state.selectedServer == null,
        ),
      );
    }
  }

  void _onServerSelected(
    VpnListServerSelected event,
    Emitter<VpnListState> emit,
  ) {
    emit(state.copyWith(selectedServer: event.server));
  }

  @override
  Future<void> close() {
    if (_ownsDataSource) _dataSource.dispose();
    return super.close();
  }
}
