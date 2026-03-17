import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(const DailyDeciderApp());
}

class DailyDeciderApp extends StatelessWidget {
  const DailyDeciderApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Custom Color Palette
    const Color primaryColor = Color(0xFF0A0630);
    const Color secondaryColor = Color(0xFF412ECE);
    const Color accentColor = Color(0xFFAC78FF);
    const Color backgroundColor = Color(0xFFF9EFE8);

    return MaterialApp(
      title: 'The Daily Decider',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: secondaryColor,
          tertiary: accentColor,
          surface: backgroundColor,
          onSurface: primaryColor,
        ),
        scaffoldBackgroundColor: backgroundColor,
        fontFamily: 'Inter',
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -1, color: primaryColor),
          headlineMedium: TextStyle(fontWeight: FontWeight.w700, color: primaryColor),
          bodyLarge: TextStyle(fontWeight: FontWeight.w400, color: primaryColor),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInQuad),
    );

    _controller.forward();

    // Transition to main app after 2.5 seconds
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const MainNavigationScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Daily Decider",
                style: theme.textTheme.displayLarge?.copyWith(
                  fontSize: 48,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "by ",
                    style: TextStyle(
                      color: theme.colorScheme.primary.withValues(alpha: 0.5),
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    "Sxope Labs",
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const ShouldIBuyThisTab(),
    const IsItRainingTab(),
    const DecisionCoinTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          selectedItemColor: theme.colorScheme.secondary,
          unselectedItemColor: const Color(0xFFA09FA3),
          showSelectedLabels: true,
          showUnselectedLabels: false,
          elevation: 0,
          backgroundColor: Colors.white,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.calculate_outlined), label: 'Calculator'),
            BottomNavigationBarItem(icon: Icon(Icons.cloud_outlined), label: 'Weather'),
            BottomNavigationBarItem(icon: Icon(Icons.monetization_on_outlined), label: 'Coin'),
          ],
        ),
      ),
    );
  }
}

class ShouldIBuyThisTab extends StatefulWidget {
  const ShouldIBuyThisTab({super.key});

  @override
  State<ShouldIBuyThisTab> createState() => _ShouldIBuyThisTabState();
}

class _ShouldIBuyThisTabState extends State<ShouldIBuyThisTab> {
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();
  double _hoursResult = 0.0;
  double _daysResult = 0.0;
  double _percentResult = 0.0;

  void _calculate() {
    double price = double.tryParse(_priceController.text) ?? 0;
    double monthlySalary = double.tryParse(_salaryController.text) ?? 0;
    
    if (monthlySalary > 0) {
      double hourlyWage = monthlySalary / 160;
      _hoursResult = price / hourlyWage;
      _daysResult = _hoursResult / 8;
      _percentResult = (price / monthlySalary) * 100;
    } else {
      _hoursResult = 0;
      _daysResult = 0;
      _percentResult = 0;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    double progress = (_hoursResult / 8).clamp(0.0, 1.0);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),
                Text("Should I\nBuy This?", style: theme.textTheme.displayLarge?.copyWith(fontSize: 40)),
                const SizedBox(height: 40),
                _buildTextField("Item Price", _priceController),
                const SizedBox(height: 20),
                _buildTextField("Monthly Salary", _salaryController),
                const SizedBox(height: 60),
                if (_hoursResult > 0) ...[
                  Text(
                    "This costs ${_hoursResult.toStringAsFixed(1)} hours of your life",
                    style: theme.textTheme.headlineMedium?.copyWith(fontSize: 24, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "That's ${_daysResult.toStringAsFixed(1)} work days or ${_percentResult.toStringAsFixed(1)}% of your monthly salary.",
                    style: const TextStyle(color: Color(0xFFA09FA3), fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 24),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 12,
                      backgroundColor: const Color(0xFFF9EFE8).withValues(alpha: 0.5),
                      valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.secondary),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    progress >= 1.0 
                        ? "Exceeds a full workday" 
                        : "${(progress * 100).toInt()}% of a workday", 
                    style: const TextStyle(color: Color(0xFFA09FA3), fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFA09FA3))),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          onChanged: (_) => _calculate(),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0A0630)),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}

class IsItRainingTab extends StatefulWidget {
  const IsItRainingTab({super.key});

  @override
  State<IsItRainingTab> createState() => _IsItRainingTabState();
}

class _IsItRainingTabState extends State<IsItRainingTab> {
  static const String apiKey = String.fromEnvironment('WEATHER_API_KEY');
  final TextEditingController _cityController = TextEditingController(text: "Lagos");
  bool? _isRaining;
  bool _isLoading = false;

  Future<void> _checkWeather() async {
    if (apiKey.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?q=${_cityController.text}&appid=$apiKey'));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final weatherId = data['weather'][0]['id'];
        setState(() {
          _isRaining = (weatherId >= 200 && weatherId < 600);
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _checkWeather();
  }

  @override
  Widget build(BuildContext context) {
    Color bgColor = _isRaining == null 
        ? const Color(0xFFF9EFE8) 
        : (_isRaining! ? const Color(0xFF0A0630) : const Color(0xFFFFD600));
    Color textColor = _isRaining == true ? Colors.white : const Color(0xFF0A0630);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: TextField(
                controller: _cityController,
                onSubmitted: (_) => _checkWeather(),
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: "Enter City",
                  hintStyle: TextStyle(color: textColor.withValues(alpha: 0.5)),
                  prefixIcon: Icon(Icons.search, color: textColor),
                  filled: true,
                  fillColor: textColor.withValues(alpha: 0.1),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: _isLoading 
                    ? CircularProgressIndicator(color: textColor)
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("IS IT RAINING?", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor, letterSpacing: 4)),
                          Text(
                            _isRaining == null ? "..." : (_isRaining! ? "YES" : "NO"),
                            style: TextStyle(fontSize: 120, fontWeight: FontWeight.w900, color: textColor),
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

class DecisionCoinTab extends StatefulWidget {
  const DecisionCoinTab({super.key});

  @override
  State<DecisionCoinTab> createState() => _DecisionCoinTabState();
}

class _IsItRainingTabState_Old {} // Cleanup placeholder

class _DecisionCoinTabState extends State<DecisionCoinTab> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  String _result = "TAP TO FLIP";
  bool _isHeads = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _animation = Tween<double>(begin: 0, end: 10 * math.pi).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOutQuart));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flipCoin() {
    if (_controller.isAnimating) return;
    
    HapticFeedback.mediumImpact();
    setState(() {
      _result = "FLIPPING...";
    });

    _controller.forward(from: 0).then((_) {
      HapticFeedback.heavyImpact();
      setState(() {
        _isHeads = math.Random().nextBool();
        _result = _isHeads ? "HEADS" : "TAILS";
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _flipCoin,
              child: AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Transform(
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(_animation.value),
                    alignment: Alignment.center,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary.withValues(alpha: 0.1),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _isHeads ? "H" : "T",
                          style: TextStyle(fontSize: 80, fontWeight: FontWeight.w900, color: theme.colorScheme.secondary),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 60),
            Text(_result, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2, color: theme.colorScheme.primary)),
          ],
        ),
      ),
    );
  }
}
