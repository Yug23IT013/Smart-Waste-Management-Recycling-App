import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:smart_waste_app/screens/home_screen.dart';
import 'package:smart_waste_app/providers/waste_logging_provider.dart';
import 'package:smart_waste_app/services/waste_logging_service.dart';
import 'package:smart_waste_app/services/local_storage_service.dart';
import 'package:smart_waste_app/services/api_service.dart';
import 'package:smart_waste_app/services/connectivity_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final storageService = LocalStorageService();
  await storageService.initialize();
  
  final apiService = ApiService();
  final connectivityService = ConnectivityService();
  
  final wasteLoggingService = WasteLoggingService(
    storageService: storageService,
    apiService: apiService,
    connectivityService: connectivityService,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WasteLoggingProvider(wasteLoggingService),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Waste App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const HomeScreen(userId: 'test_user_1'),
    );
  }
}
