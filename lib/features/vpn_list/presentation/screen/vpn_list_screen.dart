import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vpn/features/home/presentation/bloc/home_bloc.dart';
import 'package:vpn/features/vpn_list/data/models/vpn_server_model.dart';

import '../bloc/vpn_list_bloc.dart';
import '../widgets/vpn_server_tile.dart';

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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VpnListBloc, VpnListState>(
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
                    isDense: true,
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
                      '${servers.length} available VPN',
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
                      'Fastest',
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
                    return VpnServerTile(
                      server: server,
                      selected: server == state.selectedServer,
                      onTap: () {
                        context.read<VpnListBloc>().add(
                          VpnListServerSelected(server),
                        );
                        context.read<HomeBloc>().add(
                          HomeConnectToServer(server),
                        );
                        Navigator.pop(context);
                      },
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
