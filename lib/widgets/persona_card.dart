import 'package:flutter/material.dart';
import '../models/persona.dart';

class PersonaCard extends StatefulWidget {
  final Persona persona;
  final VoidCallback onTap;

  const PersonaCard({
    super.key,
    required this.persona,
    required this.onTap,
  });

  @override
  State<PersonaCard> createState() => _PersonaCardState();
}

class _PersonaCardState extends State<PersonaCard> {
  bool isHovered = false;
  bool isPressed = false;

  List<Color> _getGradient(String id) {
    switch (id) {
      case 'health':
        return [Colors.redAccent, Colors.pinkAccent];
      case 'it':
        return [Colors.blueAccent, Colors.cyan];
      case 'marketing':
        return [Colors.orange, Colors.deepOrangeAccent];
      case 'social':
        return [Colors.purple, Colors.deepPurpleAccent];
      case 'education':
        return [Colors.green, Colors.teal];
      default:
        return [Colors.grey, Colors.blueGrey];
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = _getGradient(widget.persona.id);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => isPressed = true),
        onTapUp: (_) {
          setState(() => isPressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => isPressed = false),
        child: AnimatedScale(
          scale: isPressed ? 10 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color:
                  gradientColors.last.withOpacity(isHovered ? 0 : 0),
                  blurRadius: isHovered ? 16 : 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                // 🔹 Icon
                Text(
                  widget.persona.icon,
                  style: const TextStyle(fontSize: 36),
                ),

                const SizedBox(width: 14),

                // 🔹 Text content
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.persona.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.persona.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.9),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
