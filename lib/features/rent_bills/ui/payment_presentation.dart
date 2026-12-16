import 'package:flutter/material.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/section_card.dart';

/// A payment amount with stable digit widths and the app's darker teal ink.
TextStyle? paymentAmountStyle(BuildContext context, {bool featured = false}) =>
    Theme.of(context).textTheme.headlineSmall?.copyWith(
      color: NiscalaColors.primaryStrong,
      fontSize: featured ? 32 : null,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

/// A soft surface for the leading bill facts, distinct from supporting sections.
class PaymentFeatureCard extends StatelessWidget {
  const PaymentFeatureCard({super.key, this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) => CardTheme(
    data: Theme.of(context).cardTheme.copyWith(
      color: NiscalaColors.primarySoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NiscalaRadius.card),
      ),
    ),
    child: SectionCard(title: title, child: child),
  );
}
