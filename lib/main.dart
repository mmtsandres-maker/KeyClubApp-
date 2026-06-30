import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'services/notification_service.dart';
import 'state/app_state.dart';
import 'theme/key_club_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const KeyClubApp());
}

class KeyClubApp extends StatelessWidget {
  const KeyClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'Key Club',
        debugShowCheckedModeBanner: false,
        theme: KeyClubTheme.theme,
        home: const HomeScreen(),
      ),
    );
  }
}
