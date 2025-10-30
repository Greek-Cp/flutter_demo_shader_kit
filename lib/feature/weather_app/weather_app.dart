import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter_shader_kit/flutter_shaders.dart';
void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Poppins',
      ),
      home: const WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({Key? key}) : super(key: key);

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen>
    with TickerProviderStateMixin {
  bool isRaining = true;
  late AnimationController _rainController;
  late AnimationController _cloudController;
  late AnimationController _lightningController;
  final List<RainDrop> _rainDrops = [];
  final List<Cloud> _clouds = [];
  bool _showLightning = false;
  double _lightningX = 0.5;
  double _lightningOpacity = 0.0;

  @override
  void initState() {
    super.initState();
    _rainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _cloudController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();

    _lightningController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _lightningController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _showLightning = false;
        });
      }
    });

    _initializeRain();
    _initializeClouds();
    _startLightningTimer();
  }

  void _startLightningTimer() {
    Future.delayed(Duration(seconds: math.Random().nextInt(4) + 2), () {
      if (mounted && isRaining) {
        _triggerLightning();
        _startLightningTimer();
      }
    });
  }

  void _triggerLightning() {
    setState(() {
      _showLightning = true;
      _lightningX = math.Random().nextDouble();
      _lightningOpacity = 0.6 + math.Random().nextDouble() * 0.4;
    });
    _lightningController.forward(from: 0);
  }

  void _initializeRain() {
    _rainDrops.clear();
    for (int i = 0; i < 100; i++) {
      _rainDrops.add(RainDrop());
    }
  }

  void _initializeClouds() {
    _clouds.clear();
    _clouds.add(Cloud(startX: 0.1, y: 0.15, size: 80, speed: 0.3));
    _clouds.add(Cloud(startX: 0.6, y: 0.25, size: 100, speed: 0.2));
    _clouds.add(Cloud(startX: 0.3, y: 0.35, size: 70, speed: 0.25));
  }

  @override
  void dispose() {
    _rainController.dispose();
    _cloudController.dispose();
    _lightningController.dispose();
    super.dispose();
  }

  void _toggleWeather() {
    setState(() {
      isRaining = !isRaining;
      if (isRaining) {
        _startLightningTimer();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          AnimatedContainer(
            duration: const Duration(milliseconds: 800),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isRaining
                    ? [
                        const Color(0xFF4A5568),
                        const Color(0xFF2D3748),
                        const Color(0xFF1A202C),
                      ]
                    : [
                        const Color(0xFF4299E1),
                        const Color(0xFF63B3ED),
                        const Color(0xFF90CDF4),
                      ],
              ),
            ),
          ),
  // Clouds
          CloudShader(
            child: Container(width: 30,height: 30,),
            colorPreset: isRaining ? CloudColorPreset.stormy : CloudColorPreset.standard,
            ),
          // Lightning effect
          if (isRaining && _showLightning)
            AnimatedBuilder(
              animation: _lightningController,
              builder: (context, child) {
                return CustomPaint(
                  painter: LightningPainter(
                    _lightningX,
                    _lightningOpacity * (1 - _lightningController.value),
                  ),
                  size: Size.infinite,
                );
              },
            ),
          // Weather information
          Stack(
            children: [
              Positioned.fill(
                              child: WeatherRainLayer(
                                useBackdrop: true,
                                enabled: isRaining,
                                rainAmount: 1.0,
                                maxBlur: 5,refraction: 120,
                                minBlur:0,
                                child: const SizedBox.expand(),
                              ),
                            ),
              Column(
                children: [
                  const SizedBox(height: 40),
                  // Location
                  Text(
                    'Surabaya',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 1.5,
                      shadows: [
                        Shadow(
                          blurRadius: 15,
                          color: Colors.white.withOpacity(0.85),
                          offset: Offset(0, 0),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Thursday, October 30',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 16,
                      shadows: [
                        Shadow(
                          blurRadius: 10,
                          color: Colors.white.withOpacity(0.6),
                          offset: Offset(0, 0),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 60),
              
                  // Temperature with glow
                  Text(
                    isRaining ? '18°' : '28°',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 100,
                      fontWeight: FontWeight.w200,
                      shadows: [
                        Shadow(
                          blurRadius: 40.0,
                          color: isRaining ? Colors.white .withOpacity(0.7) : Colors.yellow.withOpacity(0.7),
                          offset: const Offset(0, 0),
                        ),
                        Shadow(
                          blurRadius: 10.0,
                          color: Colors.white.withOpacity(0.9),
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                  ),

                  // Weather icon with glow
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: isRaining
                              ? Colors.white.withOpacity(0.6)
                              : Colors.yellow.withOpacity(0.8),
                          blurRadius: 35,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: IconButton(
                      onPressed: _toggleWeather,
                      icon: Icon(isRaining ? Icons.cloud : Icons.wb_sunny),
                      color: Colors.white,
                      iconSize: 80,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Weather description with glow
                  Text(
                    isRaining ? 'Rainy' : 'Sunny',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w300,
                      shadows: [
                        Shadow(
                          blurRadius: 20.0,
                          color: isRaining ? Colors.white.withOpacity(1.0) : Colors.yellow.withOpacity(0.7),
                          offset: const Offset(0, 0),
                        ),
                        Shadow(
                          blurRadius: 4.0,
                          color: Colors.white,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
              
                  const Spacer(),
              
                  // Weather details card
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Stack(
                      children: [
                        
                        Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          _buildWeatherDetail(
                                            Icons.water_drop,
                                            'Humidity',
                                            isRaining ? '85%' : '45%',
                                          ),
                                          _buildWeatherDetail(
                                            Icons.air,
                                            'Wind',
                                            isRaining ? '18 km/h' : '12 km/h',
                                          ),
                                          _buildWeatherDetail(
                                            Icons.visibility,
                                            'Visibility',
                                            isRaining ? '5 km' : '10 km',
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                      // Toggle button
                                    ],
                                  ),
                                ),
                              ),
                            ),
                         Positioned.fill(
                              child: WeatherRainLayer(
                                useBackdrop: true,
                                enabled: isRaining,
                                rainAmount: 0.5,
                                maxBlur: 0,refraction: 10,
                                minBlur: 0,
                                speed: 0.5,
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
              
            ],
          ),
        ],
      ),
      
    );
  }

  Widget _buildWeatherDetail(IconData icon, String label, String value) {
    return Column(
      children: [
        // Icon with Glow Effect
        Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.8),
                blurRadius: 16,
                spreadRadius: 2,
                offset: const Offset(0, 0),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white.withOpacity(0.9),
            size: 28,
          ),
        ),
        const SizedBox(height: 8),
        // Label with glow effect
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
            shadows: [
              Shadow(
                blurRadius: 8,
                color: Colors.white.withOpacity(0.6),
                offset: Offset(0, 0),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        // Value with glow effect
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            shadows: [
              Shadow(
                blurRadius: 12,
                color: Colors.white.withOpacity(0.7),
                offset: Offset(0, 0),
              ),
            ],
          ),
        ),
      ],
    );
  }

}

class RainDrop {
  double x;
  double y;
  double length;
  double speed;

  RainDrop()
      : x = math.Random().nextDouble(),
        y = math.Random().nextDouble(),
        length = math.Random().nextDouble() * 15 + 10,
        speed = math.Random().nextDouble() * 0.3 + 0.5;

  void update() {
    y += speed * 0.02;
    if (y > 1.0) {
      y = -0.1;
      x = math.Random().nextDouble();
    }
  }
}

class RainPainter extends CustomPainter {
  final List<RainDrop> rainDrops;
  final double animationValue;

  RainPainter(this.rainDrops, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (var drop in rainDrops) {
      drop.update();
      final startX = drop.x * size.width;
      final startY = drop.y * size.height;
      final endY = startY + drop.length;

      canvas.drawLine(
        Offset(startX, startY),
        Offset(startX, endY),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(RainPainter oldDelegate) => true;
}

class Cloud {
  final double startX;
  final double y;
  final double size;
  final double speed;

  Cloud({
    required this.startX,
    required this.y,
    required this.size,
    required this.speed,
  });

  double getX(double animationValue) {
    return (startX + animationValue * speed) % 1.2 - 0.2;
  }
}

class CloudPainter extends CustomPainter {
  final List<Cloud> clouds;
  final double animationValue;

  CloudPainter(this.clouds, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    for (var cloud in clouds) {
      final x = cloud.getX(animationValue) * size.width;
      final y = cloud.y * size.height;
      final cloudSize = cloud.size;

      // Draw cloud circles
      canvas.drawCircle(Offset(x, y), cloudSize * 0.5, paint);
      canvas.drawCircle(Offset(x + cloudSize * 0.5, y), cloudSize * 0.4, paint);
      canvas.drawCircle(Offset(x + cloudSize * 0.9, y + cloudSize * 0.1),
          cloudSize * 0.35, paint);
      canvas.drawCircle(
          Offset(x + cloudSize * 0.3, y + cloudSize * 0.2), cloudSize * 0.3, paint);
    }
  }

  @override
  bool shouldRepaint(CloudPainter oldDelegate) => true;
}

class LightningPainter extends CustomPainter {
  final double xPosition;
  final double opacity;

  LightningPainter(this.xPosition, this.opacity);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(opacity)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = Colors.white.withOpacity(opacity * 0.5)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    final startX = xPosition * size.width;
    final path = Path();
    
    // Main lightning bolt
    path.moveTo(startX, 0);
    path.lineTo(startX + 20, size.height * 0.15);
    path.lineTo(startX - 15, size.height * 0.3);
    path.lineTo(startX + 25, size.height * 0.45);
    path.lineTo(startX - 10, size.height * 0.6);
    path.lineTo(startX + 15, size.height * 0.75);
    
    // Branch 1
    final branch1 = Path();
    branch1.moveTo(startX + 20, size.height * 0.15);
    branch1.lineTo(startX + 40, size.height * 0.25);
    
    // Branch 2
    final branch2 = Path();
    branch2.moveTo(startX - 15, size.height * 0.3);
    branch2.lineTo(startX - 35, size.height * 0.4);

    // Draw glow effect
    canvas.drawPath(path, glowPaint);
    canvas.drawPath(branch1, glowPaint);
    canvas.drawPath(branch2, glowPaint);
    
    // Draw main lightning
    canvas.drawPath(path, paint);
    canvas.drawPath(branch1, paint);
    canvas.drawPath(branch2, paint);
    
    // Add flash effect to entire screen
    final flashPaint = Paint()
      ..color = Colors.white.withOpacity(opacity * 0.15);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), flashPaint);
  }

  @override
  bool shouldRepaint(LightningPainter oldDelegate) => 
      oldDelegate.xPosition != xPosition || oldDelegate.opacity != opacity;
}