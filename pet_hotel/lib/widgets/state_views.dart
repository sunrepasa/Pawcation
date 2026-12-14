import 'package:flutter/material.dart';

import 'brand.dart';
import 'neumorphic.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({
    super.key,
    this.message = 'Memuat data...',
    this.showLogo = false,
  });

  final String message;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    final p = context.neu;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showLogo) ...[
            const BrandLogo(size: 200),
            const SizedBox(height: 24),
          ],
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(18),
            decoration: neuRaised(p, circle: true, depth: 5),
            child: const CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(height: 18),
          Text(message, style: TextStyle(color: p.textMuted)),
        ],
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final p = context.neu;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeuInset(
              radius: 60,
              depth: 6,
              child: SizedBox(
                width: 120,
                height: 120,
                child: Icon(icon, size: 52, color: p.textMuted),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.textMuted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.neu;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeuInset(
              radius: 60,
              depth: 6,
              child: SizedBox(
                width: 120,
                height: 120,
                child: Icon(Icons.error_outline, size: 52, color: p.danger),
              ),
            ),
            const SizedBox(height: 22),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            NeuButton(
              label: 'Coba lagi',
              icon: Icons.refresh,
              primary: true,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
