import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:smart_waste_app/screens/waste_logging/waste_logging_screen.dart';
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
      home: const MyHomePage(title: 'Smart Waste Management'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'Welcome to Smart Waste Management & Recycling App',
            ),
            const SizedBox(height: 20),            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const WasteLoggingScreen(userId: 'test_user_1')),
                );
              },
              child: const Text('Log Waste'),
            ),
          ],
        ),
      ),
    );
  }
}
