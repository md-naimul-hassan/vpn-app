import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/home_bloc.dart';

/// Circular tap target that connects, cancels, or disconnects the VPN.
class VpnConnectButton extends StatelessWidget {
  const VpnConnectButton({
    super.key,
    required this.state,
    required this.enabled,
  });

  final HomeState state;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final canTap = enabled && state.selectedServer != null;

    return Semantics(
      button: true,
      label: state.isConnected ? 'Disconnect VPN' : 'Connect VPN',
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: canTap
              ? () => context.read<HomeBloc>().add(const HomeConnectionToggled())
              : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: (state.isConnected ? accent : Colors.white).withValues(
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
              child: _ConnectButtonContent(
                key: ValueKey(_contentKey(state)),
                state: state,
                accent: accent,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _contentKey(HomeState state) {
    if (state.isConnected) return 'connected';
    if (state.isBusy) return 'connecting';
    return 'disconnected';
  }
}

class _ConnectButtonContent extends StatelessWidget {
  const _ConnectButtonContent({
    super.key,
    required this.state,
    required this.accent,
  });

  final HomeState state;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (state.isConnected) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_rounded, size: 24, color: accent),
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
            style: TextStyle(fontSize: 11, color: Colors.white60),
          ),
        ],
      );
    }

    if (state.isBusy) {
      return const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 42,
            height: 42,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          SizedBox(height: 14),
          Text('Connecting…', style: TextStyle(fontWeight: FontWeight.w700)),
          SizedBox(height: 4),
          Text(
            'Tap to cancel',
            style: TextStyle(fontSize: 11, color: Colors.white60),
          ),
        ],
      );
    }

    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.power_settings_new_rounded, size: 70, color: Colors.white70),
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
    );
  }
}
