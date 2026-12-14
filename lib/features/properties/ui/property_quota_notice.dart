import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:niscala/core/widgets/form_widgets.dart';
import 'package:niscala/features/subscription/data/subscription_repository.dart';

/// Shows the API's property count and allowance before an Owner adds a
/// property. A rejection from the save endpoint takes priority over the
/// advisory count.
class PropertyQuotaNotice extends ConsumerWidget {
  const PropertyQuotaNotice({
    super.key,
    this.limitRejected = false,
    this.navigationEnabled = true,
  });

  final bool limitRejected;
  final bool navigationEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscription = ref.watch(subscriptionProvider).asData?.value;
    final plans = ref.watch(subscriptionPlansProvider).asData?.value;
    final plan = plans
        ?.where((plan) => plan.code == subscription?.planCode)
        .firstOrNull;
    if (!limitRejected && (subscription == null || plan == null)) {
      return const SizedBox.shrink();
    }

    final count = subscription?.propertyCount;
    final limit = plan?.maxProperties;
    final atLimit = count != null && limit != null && count >= limit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!limitRejected)
          Text(
            limit == null
                ? 'Properti terpakai: $count (tidak terbatas)'
                : 'Properti terpakai: $count dari $limit',
          ),
        if (atLimit && !limitRejected)
          const Text('Batas properti paket Anda sudah tercapai.'),
        if (limitRejected || atLimit)
          TextButton(
            onPressed: navigationEnabled
                ? () => context.push<void>('/akun/langganan')
                : null,
            child: const Text('Lihat Langganan'),
          ),
        formGap,
      ],
    );
  }
}
