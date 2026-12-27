import 'package:flutter/material.dart';

/// حالتی که هنوز پاسخ سرور نرسیده است.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
