import 'package:flutter/material.dart';
import 'package:wisata_candi/screens/home_screen.dart';
import 'package:wisata_candi/screens/signin_screen.dart';
import 'package:wisata_candi/screens/signup_screen.dart';
import 'package:wisata_candi/screens/main_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wisata Candi',
      theme: ThemeData(
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.deepPurple[50],
          titleTextStyle: TextStyle(
            color: Colors.deepPurple,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)
            .copyWith(primary: Colors.deepPurple, surface: Colors.white),
        useMaterial3: true,
      ),

      home: MainScreen(),
      initialRoute: '/',
      routes: {
        '/homescreen': (context) => HomeScreen(),
        '/signin': (context) => SignInScreen(),
        '/signup': (context) => SignUpScreen(),
      },
      // home: MainScreen(),
      // home: HomeScreen(),
      // home: SearchScreen(),
      // home: SignInScreen(),
      // home: DetailScreen(candi: candiList[0]),
    );
  }
}
