import 'package:flutter/material.dart';
import '../../../../core/theme/app_text_styles.dart';

class SavedPlacesScreen extends StatelessWidget {
  const SavedPlacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Saved Places", style: AppTextStyles.displayMedium.copyWith(fontSize: 20)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite_border, size: 60, color: Colors.white24),
            const SizedBox(height: 16),
            Text("No saved places yet", style: AppTextStyles.bodyLarge),
          ],
        ),
      ),
    );
  }
}
