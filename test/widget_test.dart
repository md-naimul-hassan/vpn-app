import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn/features/home/presentation/bloc/home_bloc.dart';
import 'package:vpn/features/home/presentation/screen/home_screen.dart';
import 'package:vpn/features/vpn_list/presentation/bloc/vpn_list_bloc.dart';

void main() {
  testWidgets('renders the VPN home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => VpnListBloc()),
          BlocProvider(create: (_) => HomeBloc()),
        ],
        child: MaterialApp(
          theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
          home: const HomeScreen(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('OpenShield'), findsOneWidget);
    expect(find.text('Not connected'), findsOneWidget);
    expect(find.byIcon(Icons.dns_rounded), findsOneWidget);
  });

  test('HomeState exposes connection helpers', () {
    const idle = HomeState();
    expect(idle.isConnected, isFalse);
    expect(idle.stageLabel, 'Not connected');
  });
}
