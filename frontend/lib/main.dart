import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'viewmodels/cancha_viewmodel.dart';
import 'viewmodels/reserva_viewmodel.dart';
import 'views/splash_screen.dart';
import 'views/canchas_screen.dart';

void main() {
  runApp(const CanchasApp());
}

class CanchasApp extends StatelessWidget {
  const CanchasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CanchaViewModel()),
        ChangeNotifierProvider(create: (_) => ReservaViewModel()),
      ],
      child: MaterialApp(
        title: 'Canchas Deportivas',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2E7D32),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          textTheme: GoogleFonts.poppinsTextTheme(),
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const SplashScreen(),
          '/canchas': (_) => const CanchasScreen(),
        },
      ),
    );
  }
}
