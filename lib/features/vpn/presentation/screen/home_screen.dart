import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/bloc.dart';
import '../bloc/events.dart';
import '../bloc/state.dart';
import '../widgets/vpn_metric_card.dart';
import '../widgets/vpn_server_details_card.dart';
import 'vpn_list_screen.dart';

class VpnHomePage extends StatelessWidget {
  const VpnHomePage({super.key});

  Future<void> _confirmPublicRelayRisk(BuildContext context) async {
    if (!context.mounted) return;
    final bloc = context.read<VpnBloc>();
    bloc.add(const VpnRiskAccepted());
  }

  Future<void> _openServerList(BuildContext context) async {
    final bloc = context.read<VpnBloc>();
    final state = bloc.state;

    if (state.loadingServers) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('VPN servers are still loading…')),
      );
      return;
    }

    if (state.servers.isEmpty) {
      bloc.add(const VpnServersRequested());
      await bloc.stream.firstWhere((state) => !state.loadingServers);
      if (!context.mounted) return;
      final refreshed = bloc.state;
      if (refreshed.servers.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              refreshed.loadError ?? 'No VPN servers are available.',
            ),
          ),
        );
        return;
      }
    }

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

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;

    return BlocConsumer<VpnBloc, VpnState>(
      listenWhen: (previous, current) =>
          previous.userMessage != current.userMessage ||
          previous.requiresRiskConfirmation != current.requiresRiskConfirmation,
      listener: (context, state) {
        if (state.requiresRiskConfirmation) {
          _confirmPublicRelayRisk(context);
          return;
        }
        final message = state.userMessage;
        if (message != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
          context.read<VpnBloc>().add(const VpnUserMessageCleared());
        }
      },
      builder: (context, state) {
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
                      style: TextStyle(fontSize: 11, color: Colors.white54),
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
                  isLabelVisible: state.servers.isNotEmpty,
                  label: Text('${state.servers.length}'),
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
                child: Semantics(
                  button: true,
                  label: state.isConnected ? 'Disconnect VPN' : 'Connect VPN',
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap:
                          state.selectedServer == null || state.loadingServers
                          ? null
                          : () => context.read<VpnBloc>().add(
                              const VpnConnectionToggled(),
                            ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 190,
                        height: 190,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: (state.isConnected ? accent : Colors.white)
                              .withValues(
                                alpha: state.isConnected ? 0.13 : 0.05,
                              ),
                          border: Border.all(
                            color: state.isConnected ? accent : Colors.white24,
                            width: 2,
                          ),
                          boxShadow: state.isConnected
                              ? [
                                  BoxShadow(
                                    color: accent.withValues(alpha: 0.18),
                                    blurRadius: 36,
                                    spreadRadius: 8,
                                  ),
                                ]
                              : null,
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: state.isConnected
                              ? Column(
                                  key: const ValueKey('connected'),
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.lock_rounded,
                                      size: 24,
                                      color: accent,
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      state.status?.duration ?? '00:00:00',
                                      style: const TextStyle(
                                        fontSize: 25,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Icon(
                                      Icons.stop_circle_rounded,
                                      size: 38,
                                      color: Colors.redAccent,
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'Tap to disconnect',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.white60,
                                      ),
                                    ),
                                  ],
                                )
                              : state.isBusy
                              ? const Column(
                                  key: ValueKey('connecting'),
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 42,
                                      height: 42,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3,
                                      ),
                                    ),
                                    SizedBox(height: 14),
                                    Text(
                                      'Connecting…',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Tap to cancel',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.white60,
                                      ),
                                    ),
                                  ],
                                )
                              : const Column(
                                  key: ValueKey('disconnected'),
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.power_settings_new_rounded,
                                      size: 70,
                                      color: Colors.white70,
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      'Tap to connect',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                state.stageLabel,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),

              Text(
                state.isConnected
                    ? 'Enjoy Your Secure VPN Connection'
                    : state.selectedServer == null
                    ? 'Choose a relay and connect'
                    : '${state.selectedServer!.country} • '
                          '${state.selectedServer!.pingLabel}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white60),
              ),

              if (state.isConnected) ...[
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: VpnMetricCard(
                        icon: Icons.download_rounded,
                        label: 'Downloaded',
                        value: _formatBytes(state.status?.byteIn),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: VpnMetricCard(
                        icon: Icons.upload_rounded,
                        label: 'Uploaded',
                        value: _formatBytes(state.status?.byteOut),
                      ),
                    ),
                  ],
                ),
              ],
              if (state.loadError != null) ...[
                const SizedBox(height: 18),
                Text(
                  state.loadError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.orangeAccent),
                ),
              ],
              if (state.selectedServer != null) ...[
                const SizedBox(height: 24),
                VpnServerDetailsCard(server: state.selectedServer!),
              ],

              const SizedBox(height: 20),
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 18, color: Colors.amberAccent),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Public volunteer relays are for demonstration and '
                      'academic use. Availability and privacy are not guaranteed.',
                      style: TextStyle(color: Colors.white54, height: 1.4),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
