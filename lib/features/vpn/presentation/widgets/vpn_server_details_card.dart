import 'package:flutter/material.dart';

import '../../data/models/vpn_server_model.dart';

class VpnServerDetailsCard extends StatelessWidget {
  const VpnServerDetailsCard({super.key, required this.server});

  final VpnServer server;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'IP Address',
                style: TextStyle(fontSize: 12, color: Colors.white54),
              ),
              const SizedBox(height: 2),
              SelectableText(
                server.ip,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(color: Colors.white10, height: 1),
          const SizedBox(height: 8),
          _DetailRow(
            leftLabel: 'Location',
            leftValue: '${server.country} (${server.countryCode})',
            rightLabel: 'Protocol',
            rightValue: server.protocol.toUpperCase(),
          ),
          const SizedBox(height: 14),
          _DetailRow(
            leftLabel: 'Ping',
            leftValue: server.pingLabel,
            rightLabel: 'Speed',
            rightValue: server.speedLabel,
          ),

        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.leftLabel,
    required this.leftValue,
    required this.rightLabel,
    required this.rightValue,
  });

  final String leftLabel;
  final String leftValue;
  final String rightLabel;
  final String rightValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _Detail(label: leftLabel, value: leftValue),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _Detail(label: rightLabel, value: rightValue),
        ),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.white54),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.ping});

  final int? ping;

  @override
  Widget build(BuildContext context) {
    final responsive = ping != null && ping! < 300;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: (responsive ? Colors.greenAccent : Colors.orangeAccent)
            .withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: responsive ? Colors.greenAccent : Colors.orangeAccent,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            responsive ? 'Online' : 'Unknown',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: responsive ? Colors.greenAccent : Colors.orangeAccent,
            ),
          ),
        ],
      ),
    );
  }
}
