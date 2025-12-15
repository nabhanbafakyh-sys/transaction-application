import 'package:flutter/material.dart';
import 'package:flutter_application_1/bottom_bar.dart';
import 'package:flutter_application_1/model/user_model.dart';
import 'package:flutter_application_1/screens/login_page.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_application_1/model/transaction_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(TransactionmodelAdapter());
  Hive.registerAdapter(UserModelAdapter());
  await Hive.openBox<Transactionmodel>('transactionBox');
  await Hive.openBox<UserModel>('userbox');

  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool loggedIn = prefs.getBool("loggedIn") ?? false;

  runApp(MyApp(isLoggedIn: loggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: isLoggedIn ? const Bottompage() : const LoginPage(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const Bottompage(),
      },
    );
  }
}
