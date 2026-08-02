import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;

import '../models/vpn_server_model.dart';

class VpnGateException implements Exception {
  const VpnGateException(this.message);

  final String message;

  @override
  String toString() => message;
}

class VpnGateDataSource {
  VpnGateDataSource({http.Client? client}) : _client = client ?? http.Client();

  static final Uri _serverListUri = Uri.parse(
    'https://www.vpngate.net/api/iphone/',
  );

  final http.Client _client;

  Future<List<VpnServer>> fetchServers() async {
    try {
      final response = await _client
          .get(_serverListUri)
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw VpnGateException(
          'VPN Gate returned HTTP ${response.statusCode}.',
        );
      }

      final rows = csv.decode(utf8.decode(response.bodyBytes));

      final servers = <VpnServer>[];
      for (final row in rows) {
        if (row.length < 15) continue;

        final hostName = row[0].toString().trim();
        if (hostName.isEmpty || hostName.startsWith('#')) continue;

        try {
          final config = utf8.decode(base64.decode(row[14].toString().trim()));
          final remote = RegExp(
            r'^remote\s+\S+\s+(\d+)',
            caseSensitive: false,
            multiLine: true,
          ).firstMatch(config);
          final protocol = RegExp(
            r'^proto\s+(\S+)',
            caseSensitive: false,
            multiLine: true,
          ).firstMatch(config);
          servers.add(
            VpnServer(
              hostName: hostName,
              ip: row[1].toString().trim(),
              score: int.tryParse(row[2].toString()) ?? 0,
              ping: int.tryParse(row[3].toString()),
              speed: int.tryParse(row[4].toString()) ?? 0,
              country: row[5].toString().trim(),
              countryCode: row[6].toString().trim().toUpperCase(),
              sessions: int.tryParse(row[7].toString()) ?? 0,
              openVpnConfig: _sanitizeConfig(config),
              protocol: protocol?.group(1)?.toLowerCase() ?? 'tcp',
              port: int.tryParse(remote?.group(1) ?? ''),
            ),
          );
        } on FormatException {
          // Public relays can disappear or publish malformed configurations.
        }
      }

      servers.sort((a, b) {
        final reliability = _reliabilityRank(b).compareTo(_reliabilityRank(a));
        if (reliability != 0) return reliability;
        final pingComparison = (a.ping ?? 999999).compareTo(b.ping ?? 999999);
        return pingComparison != 0
            ? pingComparison
            : b.score.compareTo(a.score);
      });

      if (servers.isEmpty) {
        throw const VpnGateException(
          'No usable public VPN servers are available right now.',
        );
      }
      return _prioritizeReachableServers(
        servers.take(40).toList(growable: false),
      );
    } on VpnGateException {
      rethrow;
    } on Exception {
      throw const VpnGateException(
        'Could not load public VPN servers. Check your connection and retry.',
      );
    }
  }

  static int _reliabilityRank(VpnServer server) {
    var rank = 0;
    if (server.ip.startsWith('219.100.37.')) rank += 5;
    if (server.port == 443) rank += 3;
    if (server.protocol.startsWith('tcp')) rank += 1;
    return rank;
  }

  static Future<List<VpnServer>> _prioritizeReachableServers(
    List<VpnServer> servers,
  ) async {
    final probedServers = servers
        .where((server) => server.protocol.startsWith('tcp'))
        .take(20)
        .toList(growable: false);
    final results = await Future.wait(probedServers.map(_isReachable));
    final reachable = <VpnServer>[
      for (var index = 0; index < probedServers.length; index++)
        if (results[index]) probedServers[index],
    ];
    if (reachable.isEmpty) return servers;

    final reachableSet = reachable.toSet();
    return [
      ...reachable,
      ...servers.where((server) => !reachableSet.contains(server)),
    ];
  }

  static Future<bool> _isReachable(VpnServer server) async {
    final port = server.port;
    if (port == null) return false;

    Socket? socket;
    try {
      socket = await Socket.connect(
        server.ip,
        port,
        timeout: const Duration(seconds: 3),
      );
      return true;
    } on Exception {
      return false;
    } finally {
      socket?.destroy();
    }
  }

  static String _sanitizeConfig(String config) {
    const blockedDirectives = {
      'daemon',
      'down',
      'ipchange',
      'log',
      'log-append',
      'management',
      'plugin',
      'route-up',
      'script-security',
      'up',
      'writepid',
    };

    final sanitized = config
        .split('\n')
        .where((line) {
          final trimmed = line.trimLeft();
          if (trimmed.isEmpty ||
              trimmed.startsWith('#') ||
              trimmed.startsWith(';')) {
            return true;
          }
          final directive = trimmed.split(RegExp(r'\s+')).first.toLowerCase();
          return !blockedDirectives.contains(directive);
        })
        .join('\n');

    return _ensureModernCipherOptions(sanitized);
  }

  static String _ensureModernCipherOptions(String config) {
    final lines = config.split('\n');
    final cipherLine = lines.cast<String?>().firstWhere(
      (line) => line!.trimLeft().toLowerCase().startsWith('cipher '),
      orElse: () => null,
    );
    if (cipherLine == null) return config;

    final cipher = cipherLine.trim().split(RegExp(r'\s+')).skip(1).join(' ');
    final lowerConfig = config.toLowerCase();
    if (!lowerConfig.contains(RegExp(r'^data-ciphers\s', multiLine: true))) {
      lines.add('data-ciphers $cipher');
    }
    if (!lowerConfig.contains(
      RegExp(r'^data-ciphers-fallback\s', multiLine: true),
    )) {
      lines.add('data-ciphers-fallback $cipher');
    }
    return lines.join('\n');
  }

  void dispose() => _client.close();
}
