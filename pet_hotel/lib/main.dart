import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/pet_hotel_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'services/database_service.dart';
import 'widgets/brand.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PetHotelProvider(DatabaseService())..load(),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..load()),
      ],
      child: const PetHotelApp(),
    ),
  );
}

class PetHotelApp extends StatelessWidget {
  const PetHotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeProvider>().mode;
    return MaterialApp(
      title: 'Pawcation',
      debugShowCheckedModeBanner: false,
      theme: buildPawcationTheme(Brightness.light),
      darkTheme: buildPawcationTheme(Brightness.dark),
      themeMode: mode,
      home: const HomeScreen(),
    );
  }
}
