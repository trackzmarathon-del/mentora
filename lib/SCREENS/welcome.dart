import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tracks/SCREENS/signup.dart';

class MindoraApp extends StatelessWidget {
  const MindoraApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Register routes
      routes: {
        '/': (_) => const MindoraHomePage(),
        '/signup': (_) => const SignUpScreen(),  
      },
      initialRoute: '/',
      themeMode: ThemeMode.light,
      theme: ThemeData(
        fontFamily: 'Inter',
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF6ee7b7),
          onPrimary: Color(0xFF064e3b),
          background: Color(0xFFf0fdf4),
          onBackground: Color(0xFF064e3b),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF064e3b),
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            color: Color(0xFF064e3b),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6ee7b7),
            foregroundColor: const Color(0xFF064e3b),
            padding:
                const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: const Color(0xFFf0fdf4),
          selectedItemColor: const Color(0xFF34d399),
          unselectedItemColor: const Color(0xFF166534),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          unselectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.normal),
          type: BottomNavigationBarType.fixed,
        ),
      ),
      darkTheme: ThemeData(
        fontFamily: 'Inter',
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF34d399),
          onPrimary: Color(0xFFd1fae5),
          background: Color(0xFF052e16),
          onBackground: Color(0xFFd1fae5),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFFd1fae5),
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            color: Color(0xFFd1fae5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF34d399),
            foregroundColor: const Color(0xFFd1fae5),
            padding:
                const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: const Color(0xFF052e16),
          selectedItemColor: const Color(0xFF6ee7b7),
          unselectedItemColor: const Color(0xFFa7f3d0),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          unselectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.normal),
          type: BottomNavigationBarType.fixed,
        ),
      ),
    );
  }
}

class MindoraHomePage extends StatelessWidget {
  const MindoraHomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final greenOnLight =
        Theme.of(context).colorScheme.primary; // your pastel green

    return Scaffold(
      body: Stack(children: [
        // Background image
        Positioned.fill(
          child: Image.network(
            'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?ixlib=rb-4.0.3…',
            fit: BoxFit.cover,
          ),
        ),

        // Semi-transparent overlay
        Positioned.fill(
          child: Container(
            color:
                Theme.of(context).brightness == Brightness.light
                    ? Colors.white.withOpacity(0.85)
                    : Colors.black.withOpacity(0.85),
          ),
        ),

        // Content
        SafeArea(
          child: Column(children: [
            // App title
            const SizedBox(height: 24),
            Text(
              'Mindora',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
            ),

            Expanded(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: greenOnLight.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.insights,
                        size: 48,
                        color: Theme.of(context)
                            .colorScheme
                            .onBackground,
                      ),
                    ),

                    const SizedBox(height: 24),
                    Text(
                      'Welcome to Mindora',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontSize: 32),
                    ),

                    const SizedBox(height: 8),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'Unlock your mind\'s potential with our guided exercises and personalized insights.',
                        style:
                            Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 48),

                    // GET STARTED
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 24),
                      child: ElevatedButton(
                        onPressed: () {
                          // Navigate to SignUp
                          Navigator.pushNamed(context, '/signup');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary,
                          foregroundColor: Theme.of(context)
                              .colorScheme
                              .onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          minimumSize:
                              const Size(double.infinity, 56),
                          elevation: 4,
                        ),
                        child: const Text(
                          'Get Started',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ]),
            ),
          ]),
        ),
      ]),
    );
  }
}