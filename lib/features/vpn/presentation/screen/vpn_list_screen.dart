import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/bloc.dart';
import '../bloc/events.dart';
import '../bloc/state.dart';
import '../../data/models/vpn_server_model.dart';

class VpnListScreen extends StatefulWidget {
  const VpnListScreen({super.key});

  @override
  State<VpnListScreen> createState() => _VpnListScreenState();
}

class _VpnListScreenState extends State<VpnListScreen> {
  String _query = '';

  List<VpnServer> _filteredServers(List<VpnServer> servers) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return servers;
    return servers
        .where(
          (server) =>
              server.country.toLowerCase().contains(query) ||
              server.countryCode.toLowerCase().contains(query) ||
              server.ip.contains(query),
        )
        .toList(growable: false);
  }

  String _flag(String countryCode) {
    if (countryCode.length != 2) return '🌐';
    return countryCode.toUpperCase().codeUnits.map((character) {
      return String.fromCharCode(character + 127397);
    }).join();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VpnBloc, VpnState>(
      builder: (context, state) {
        final servers = _filteredServers(state.servers);
        return Scaffold(
          appBar: AppBar(title: const Text('VPN locations'), centerTitle: true),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search country or IP',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  children: [
                    Text(
                      '${servers.length} available relays',
                      style: const TextStyle(color: Colors.white60),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.bolt_rounded,
                      size: 17,
                      color: Colors.greenAccent,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Fastest first',
                      style: TextStyle(color: Colors.white60),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: servers.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final server = servers[index];
                    final selected = server == state.selectedServer;
                    return Material(
                      color: selected
                          ? Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.12)
                          : Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(17),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(17),
                        onTap: () {
                          context.read<VpnBloc>().add(
                            VpnServerSelected(server),
                          );
                          Navigator.pop(context);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  _flag(server.countryCode),
                                  style: const TextStyle(fontSize: 25),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      server.country,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '${server.protocol.toUpperCase()} • '
                                      '${server.ip}:${server.port ?? '—'}',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.white54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    server.pingLabel,
                                    style: TextStyle(
                                      color:
                                          server.ping != null &&
                                              server.ping! < 100
                                          ? Colors.greenAccent
                                          : Colors.white70,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    server.speedLabel,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.white54,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                selected
                                    ? Icons.check_circle_rounded
                                    : Icons.chevron_right_rounded,
                                color: selected
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.white38,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
