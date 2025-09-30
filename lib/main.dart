import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'auth_screen.dart';
import 'home_screen.dart';

void main() {
  // Disable overflow errors globally
  FlutterError.onError = (FlutterErrorDetails details) {
    // Only log errors that are not overflow errors
    if (!details.toString().contains('RenderFlex overflowed') && 
        !details.toString().contains('overflowed by')) {
      FlutterError.dumpErrorToConsole(details);
    }
  };
  
  // In debug mode, disable the red screen for overflow errors
  if (kDebugMode) {
    ErrorWidget.builder = (FlutterErrorDetails details) {
      if (details.toString().contains('RenderFlex overflowed') ||
          details.toString().contains('overflowed by')) {
        return Container(); // Return empty container instead of red screen
      }
      return ErrorWidget(details.exception);
    };
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RemindMe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      builder: (context, widget) {
        // Additional overflow handling at widget level
        ErrorWidget.builder = (FlutterErrorDetails errorDetails) {
          if (errorDetails.toString().contains('RenderFlex overflowed') ||
              errorDetails.toString().contains('overflowed by')) {
            // Return an empty container instead of showing the error
            return const SizedBox.shrink();
          }
          // For other errors, show a simplified error widget in debug mode
          if (kDebugMode) {
            return Material(
              child: Container(
                padding: const EdgeInsets.all(8),
                color: Colors.red.withOpacity(0.1),
                child: const Text(
                  'Error occurred',
                  style: TextStyle(fontSize: 12, color: Colors.red),
                ),
              ),
            );
          }
          return ErrorWidget(errorDetails.exception);
        };
        return widget!;
      },
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> 
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _floatController;
  late Animation<Offset> _slideUpAnimation;
  late Animation<Offset> _slideDownAnimation;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _floatController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
    
    _slideUpAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _slideDownAnimation = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _floatAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _floatController,
      curve: Curves.easeInOut,
    ));
    
    _slideController.forward();
    _floatController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _slideController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  List<Widget> _buildFloatingBubbles() {
    return [
      // Bubble 1
      Positioned(
        top: 80,
        left: 64,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _floatAnimation.value * 20),
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white24, Colors.white10],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 40,
                      offset: const Offset(0, 20),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      
      // Bubble 2
      Positioned(
        top: MediaQuery.of(context).size.height * 0.25,
        right: 32,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, -_floatAnimation.value * 15),
              child: Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.purple.withOpacity(0.25), Colors.purple.withOpacity(0.1)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.2),
                      blurRadius: 50,
                      offset: const Offset(0, 25),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      
      // Bubble 3
      Positioned(
        bottom: MediaQuery.of(context).size.height * 0.33,
        left: 16,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _floatAnimation.value * 25),
              child: Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.blue.withOpacity(0.3), Colors.blue.withOpacity(0.1)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.18),
                      blurRadius: 45,
                      offset: const Offset(0, 22),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      
      // Bubble 4
      Positioned(
        bottom: 80,
        right: 48,
        child: AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, -_floatAnimation.value * 18),
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white.withOpacity(0.25), Colors.purple.withOpacity(0.15)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFC896FF).withOpacity(0.16),
                      blurRadius: 35,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ];
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xff3B82F6),
              Color(0xff8B5CF6),
              Color(0xff2563EB),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Floating Bubbles Background
            ..._buildFloatingBubbles(),
            
            // Main Content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SlideTransition(
                            position: _slideUpAnimation,
                            child: Text(
                              'Welcome Back!',
                              style: GoogleFonts.poppins(
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 1.2,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SlideTransition(
                            position: _slideUpAnimation,
                            child: Text(
                              'Never miss what matters most',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                color: Colors.white70,
                                fontWeight: FontWeight.w400,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SlideTransition(
                      position: _slideDownAnimation,
                      child: Column(
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const AuthScreen()),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xff3B82F6),
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              minimumSize: const Size(double.infinity, 56),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                              elevation: 8,
                              shadowColor: Colors.white.withOpacity(0.3),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.rocket_launch_rounded, size: 24),
                                const SizedBox(width: 12),
                                Text(
                                  'Get Started', 
                                  style: GoogleFonts.poppins(
                                    fontSize: 20, 
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
