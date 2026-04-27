import 'package:flutter/material.dart';

/// Gateway screen: A simple continue page to pick a role.
class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({Key? key}) : super(key: key);

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  bool _isContinued = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: _isContinued ? const Text('Select Your Role') : null,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: _isContinued ? Alignment.topRight : Alignment.topLeft,
            end: _isContinued ? Alignment.bottomLeft : Alignment.bottomRight,
            colors: _isContinued
                ? [const Color(0xFF0E0E0E), const Color(0xFF00455C)] // Celestial Cyan tint
                : [const Color(0xFF0E0E0E), const Color(0xFF430062)], // Celestial Purple tint
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [

                if (!_isContinued) ...[
                  // ── Initial State (Login) ────────────────────────────────────
                  const Text(
                    'Please continue to select your role.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                    onPressed: () {
                      setState(() {
                        _isContinued = true;
                      });
                    },
                    child: const Text('Continue'),
                  ),
                ] else ...[
                  // ── Continued — show role buttons ─────────────────────
                  const Text(
                    'Select your role',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                    onPressed: () => Navigator.pushNamed(context, '/admin'),
                    child: const Text('I am an Admin'),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                    onPressed: () => Navigator.pushNamed(context, '/volunteer'),
                    child: const Text('I am a Volunteer'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
