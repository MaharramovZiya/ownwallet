import 'package:flutter/material.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/theme/app_theme_extension.dart';

/// Signature OwnWallet container with 20px rounded corners, subtle border,
/// and soft diffused shadow.
class OwnWalletCard extends StatelessWidget {
  const OwnWalletCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.color,
    this.elevated = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final bool elevated;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ownTheme = context.ownTheme;
    final radius = BorderRadius.circular(AppConstants.cardRadius);

    final container = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? theme.colorScheme.surface,
        borderRadius: radius,
        border: Border.all(color: ownTheme.surfaceBorderColor, width: 1),
        boxShadow: elevated
            ? ownTheme.elevatedCardShadow
            : ownTheme.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );

    return container;
  }
}
