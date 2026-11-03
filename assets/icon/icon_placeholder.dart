import 'package:flutter/material.dart';

/// Run this with: flutter run -d macos --dart-define=GENERATE_ICON=true
/// This will display the icon design on screen for screenshot/capture
void main() {
  const app = MaterialApp(
    home: IconPreview(),
  );
  runApp(app);
}

class IconPreview extends StatelessWidget {
  const IconPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const IconDesign(),
            const SizedBox(height: 48),
            const Text(
              'Take a screenshot of this icon design',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 16),
            const Text(
              'Crop to 1024x1024 and save as icon.png',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class IconDesign extends StatelessWidget {
  const IconDesign({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 512,
      height: 512,
      decoration: BoxDecoration(
        color: const Color(0xFF0C3328),
        borderRadius: BorderRadius.circular(115),
        border: Border.all(color: const Color(0xFFC6A035), width: 8),
      ),
      child: const Icon(
        Icons.mosque,
        size: 256,
        color: Color(0xFFC6A035),
      ),
    );
  }
}
