import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn/features/vpn/presentation/bloc/bloc.dart';
import 'package:vpn/features/vpn/presentation/bloc/state.dart';
import 'package:vpn/features/vpn/presentation/screen/home_screen.dart';

void main() {
  testWidgets('renders the VPN home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => VpnBloc(),
        child: MaterialApp(
          theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
          home: const VpnHomePage(),
        ),
      ),
    );

    // Allow cubit init + non-Android error path to settle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('OpenShield'), findsOneWidget);
    expect(find.text('Not connected'), findsOneWidget);
    expect(find.byIcon(Icons.dns_rounded), findsOneWidget);
  });

  test('VpnState exposes connection helpers', () {
    const idle = VpnState();
    expect(idle.isConnected, isFalse);
    expect(idle.stageLabel, 'Not connected');
  });
}
