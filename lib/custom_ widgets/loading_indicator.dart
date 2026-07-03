import 'package:flutter/material.dart';


import "package:college_alert_application/custom_ widgets/app_theme.dart";


class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.red),
    );
  }
}