import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'services/firestore_service.dart';
import 'services/public_posts_service.dart';
import 'services/incidents_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const NoticeboardApp());
}

class NoticeboardApp extends StatelessWidget {
  const NoticeboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FirestoreService()),
        ChangeNotifierProvider(create: (_) => PublicPostsService()),
        ChangeNotifierProvider(create: (_) => IncidentsService()),
      ],
      child: MaterialApp(
        title: 'प्रोटेस्ट समन्वय',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          brightness: Brightness.dark, // Dark mode default for battery saving
        ),
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}