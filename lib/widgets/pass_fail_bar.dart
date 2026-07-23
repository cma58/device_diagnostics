import 'package:flutter/material.dart';

import '../theme.dart';

/// Twee grote knoppen (groen "Werkt/OK" | rood "Defect") + kleine grijze
/// "Overslaan". Min 56dp hoog voor vingeraanraking.
class PassFailBar extends StatelessWidget {
  final VoidCallback onPass;
  final VoidCallback onFail;
  final VoidCallback? onSkip;
  final String passLabel;
  final String failLabel;
  final bool enabled;

  const PassFailBar({
    super.key,
    required this.onPass,
    required this.onFail,
    this.onSkip,
    this.passLabel = 'Werkt / OK',
    this.failLabel = 'Defect',
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: _BigButton(
                label: passLabel,
                icon: Icons.check_circle,
                color: AppColors.green,
                onTap: enabled ? onPass : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BigButton(
                label: failLabel,
                icon: Icons.cancel,
                color: AppColors.red,
                onTap: enabled ? onFail : null,
              ),
            ),
          ],
        ),
        if (onSkip != null)
          TextButton(
            onPressed: onSkip,
            style: TextButton.styleFrom(foregroundColor: AppColors.grey),
            child: const Text('Overslaan (niet van toepassing)'),
          ),
      ],
    );
  }
}

class _BigButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _BigButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: color.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: Icon(icon, size: 26),
        label: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
