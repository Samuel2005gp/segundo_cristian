import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SpringBallDemo(),
    );
  }
}

class SpringBallDemo extends StatefulWidget {
  @override
  State<SpringBallDemo> createState() => _SpringBallDemoState();
}

class _SpringBallDemoState extends State<SpringBallDemo>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<Offset> _animation;

  // Posición actual de la bola
  Offset _ballPosition = Offset.zero;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController.unbounded(vsync: this)
      ..addListener(() {
        setState(() {
          _ballPosition = _animation.value;
        });
      });
  }

  // Función que crea el efecto de resorte para volver al centro
  void _runSpringAnimation() {
    final spring = SpringDescription(
      mass: 1,
      stiffness: 180, // fuerza del resorte
      damping: 6,     // que tan suave/fuerte amortigua
    );

    final simulation = SpringSimulation(
      spring,
      0,                // posición inicial (se anima hacia 0)
      1,                // objetivo (centro)
      -_ballPosition.distance, // velocidad inicial
    );

    _animation = Tween(begin: _ballPosition, end: Offset.zero)
        .animate(_controller);

    _controller.animateWith(simulation);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              _ballPosition += details.delta;
            });
          },
          onPanEnd: (_) {
            _runSpringAnimation();
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Transform.translate(
                offset: _ballPosition,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(
                    color: Colors.deepPurpleAccent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple,
                        blurRadius: 25,
                        spreadRadius: 5,
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
