import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vpn/features/home/presentation/bloc/home_bloc.dart';
import 'package:vpn/features/home/presentation/screen/home_screen.dart';
import 'package:vpn/features/vpn_list/presentation/bloc/vpn_list_bloc.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF071A2D);
    const cyan = Color(0xFF45E0C1);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => VpnListBloc()),
        BlocProvider(create: (_) => HomeBloc()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'OpenShield VPN',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: navy,
          colorScheme: ColorScheme.fromSeed(
            seedColor: cyan,
            brightness: Brightness.dark,
            surface: const Color(0xFF10283E),
          ),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
