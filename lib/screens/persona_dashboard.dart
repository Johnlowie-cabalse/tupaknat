import 'package:flutter/material.dart';
import '../models/persona.dart';
import '../widgets/persona_card.dart';
import 'chat_screen.dart';

class PersonaDashboard extends StatefulWidget {
  const PersonaDashboard({super.key});

  @override
  State<PersonaDashboard> createState() => _PersonaDashboardState();
}

class _PersonaDashboardState extends State<PersonaDashboard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  static const List<Persona> personas = [
    Persona(
      id: 'health',
      name: 'Health Care',
      description: 'Medical info & healthcare systems',
      icon: '🩺',
      systemPrompt:
      'You are a healthcare AI assistant. Provide general medical info only.',
    ),
    Persona(
      id: 'it',
      name: 'IT Industry',
      description: 'Tech, systems, and cybersecurity',
      icon: '💻',
      systemPrompt: 'You are an IT industry expert.',
    ),
    Persona(
      id: 'marketing',
      name: 'Marketing',
      description: 'Branding & growth strategies',
      icon: '📈',
      systemPrompt: 'You are a digital marketing expert.',
    ),
    Persona(
      id: 'social',
      name: 'Social Services',
      description: 'Community & social support',
      icon: '🤝',
      systemPrompt: 'You are a social services assistant.',
    ),
    Persona(
      id: 'education',
      name: 'Education & E-learning',
      description: 'Teaching & learning support',
      icon: '🎓',
      systemPrompt: 'You are an education assistant.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 6))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.lerp(
                      const Color(0xFF0F2027),
                      const Color(0xFF2C5364),
                      _controller.value)!,
                  const Color(0xFF203A43),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    "Multi AI Chat",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Expanded(
                    child: GridView.builder(
                      padding: EdgeInsets.all(0),
                      itemCount: personas.length,
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 500, // 👈 width = 100
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 2,
                        childAspectRatio: 1.0, // 👈 height = width = 100
                      ),
                      itemBuilder: (context, index) {
                        final persona = personas[index];

                        return TweenAnimationBuilder(
                          duration:
                          Duration(milliseconds: 500 + (index * 150 )),
                          tween: Tween(begin: 50.0, end: 0.0),
                          builder: (context, value, child) {
                            return Transform.translate(
                              offset: Offset(0, value),
                              child: Opacity(
                                opacity: 1 - (value / 50),
                                child: child,
                              ),
                            );
                          },
                          child: PersonaCard(
                            persona: persona,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ChatScreen(persona: persona),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}