import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/storage/database_helper.dart';
import 'core/session/session_manager.dart';
import 'core/data/seed_data.dart';
import 'ui/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database
  final db = DatabaseHelper.instance;
  await db.database;
  
  // Seed initial data (in production, this would be done via sync)
  await SeedData.seedInitialData();
  
  runApp(const MultilingualTutorApp());
}

class MultilingualTutorApp extends StatelessWidget {
  const MultilingualTutorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionManager()),
      ],
      child: MaterialApp(
        title: 'Multilingual Tutor',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          // Simple theme for low-end devices
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

