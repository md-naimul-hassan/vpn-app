import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vpn/features/vpn_list/presentation/bloc/vpn_list_bloc.dart';
import 'package:vpn/features/vpn_list/presentation/screen/vpn_list_screen.dart';

import '../bloc/home_bloc.dart';
import '../widgets/vpn_connect_button.dart';
import '../widgets/vpn_metric_card.dart';
import '../widgets/vpn_server_details_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _openServerList(BuildContext context) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const VpnListScreen()),
    );

  }

  String _formatBytes(String? raw) {
    final bytes = int.tryParse(raw ?? '') ?? 0;
    if (bytes >= 1000000000) {
      return '${(bytes / 1000000000).toStringAsFixed(1)} GB';
    }
    if (bytes >= 1000000) {
      return '${(bytes / 1000000).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1000) return '${(bytes / 1000).toStringAsFixed(1)} KB';
    return '$bytes B';
  }

  String _subtitle(HomeState home, VpnListState list) {
    if (home.isConnected) return 'Enjoy Your Secure VPN Connection';
    final server = home.selectedServer ?? list.selectedServer;
    if (server == null) return 'Choose a relay and connect';
    return '${server.country} • ${server.pingLabel}';
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;

    return MultiBlocListener(
      listeners: [
        BlocListener<HomeBloc, HomeState>(
          listenWhen: (previous, current) =>
              previous.userMessage != current.userMessage ||
              previous.requiresRiskConfirmation !=
                  current.requiresRiskConfirmation,
          listener: (context, state) {
            if (state.requiresRiskConfirmation) {
              context.read<HomeBloc>().add(const HomeRiskAccepted());
              return;
            }
            final message = state.userMessage;
            if (message != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(message)));
              context.read<HomeBloc>().add(const HomeUserMessageCleared());
            }
          },
        ),
        BlocListener<VpnListBloc, VpnListState>(
          listenWhen: (previous, current) =>
              previous.selectedServer != current.selectedServer,
          listener: (context, listState) {
            final server = listState.selectedServer;
            if (server == null) return;
            final home = context.read<HomeBloc>();
            if (home.state.isConnected || home.state.isBusy) return;
            home.add(HomeServerSelected(server));
          },
        ),
      ],
      child: BlocBuilder<VpnListBloc, VpnListState>(
        builder: (context, listState) {
          return BlocBuilder<HomeBloc, HomeState>(
            builder: (context, homeState) {
              final selectedServer =
                  homeState.selectedServer ?? listState.selectedServer;

              return Scaffold(
                appBar: AppBar(
                  titleSpacing: 20,
                  title: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shield_rounded, color: accent),
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'OpenShield',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'VPN Gate demo',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      onPressed: () => _openServerList(context),
                      tooltip: 'VPN servers',
                      icon: Badge(
                        isLabelVisible: listState.servers.isNotEmpty,
                        label: Text('${listState.servers.length}'),
                        child: const Icon(Icons.dns_rounded),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                ),
                body: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
                  children: [
                    const SizedBox(height: 24),
                    Center(
                      child: VpnConnectButton(
                        state: homeState,
                        enabled: !listState.loading,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      homeState.stageLabel,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _subtitle(homeState, listState),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white60),
                    ),
                    if (homeState.isConnected) ...[
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: VpnMetricCard(
                              icon: Icons.download_rounded,
                              label: 'Downloaded',
                              value: _formatBytes(homeState.status?.byteIn),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: VpnMetricCard(
                              icon: Icons.upload_rounded,
                              label: 'Uploaded',
                              value: _formatBytes(homeState.status?.byteOut),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (listState.loadError != null) ...[
                      const SizedBox(height: 18),
                      Text(
                        listState.loadError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.orangeAccent),
                      ),
                    ],
                    if (selectedServer != null) ...[
                      const SizedBox(height: 24),
                      VpnServerDetailsCard(server: selectedServer),
                    ],
                    const SizedBox(height: 20),
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: Colors.amberAccent,
                        ),
                        SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'Public volunteer relays are for demonstration and '
                            'academic use. Availability and privacy are not guaranteed.',
                            style: TextStyle(
                              color: Colors.white54,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
