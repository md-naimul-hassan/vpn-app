import 'package:equatable/equatable.dart';

class VpnServer extends Equatable {
  const VpnServer({
    required this.hostName,
    required this.ip,
    required this.score,
    required this.ping,
    required this.speed,
    required this.country,
    required this.countryCode,
    required this.sessions,
    required this.openVpnConfig,
    required this.protocol,
    required this.port,
  });

  final String hostName;
  final String ip;
  final int score;
  final int? ping;
  final int speed;
  final String country;
  final String countryCode;
  final int sessions;
  final String openVpnConfig;
  final String protocol;
  final int? port;

  String get pingLabel => ping == null ? '—' : '$ping ms';

  String get speedLabel {
    final megabits = speed / 1000000;
    return '${megabits.toStringAsFixed(megabits >= 10 ? 0 : 1)} Mbps';
  }

  @override
  List<Object?> get props => [hostName, ip, port, protocol, countryCode];
}
