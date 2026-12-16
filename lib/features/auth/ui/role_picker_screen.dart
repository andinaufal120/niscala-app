import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:niscala/core/tokens.dart';

enum SignInRole {
  owner('Pemilik Kost', 'assets/onboarding/owner.png'),
  manager('Pengelola Kost', 'assets/onboarding/manager.png'),
  tenant('Penyewa', 'assets/onboarding/tenant.png');

  const SignInRole(this.label, this.illustration);

  final String label;
  final String illustration;
}

class RolePickerScreen extends StatelessWidget {
  const RolePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            NiscalaSpacing.xxl,
            48,
            NiscalaSpacing.xxl,
            NiscalaSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Masuk sebagai siapa?',
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: NiscalaSpacing.m),
              Text(
                'Pilih peran Anda di Niscala.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: NiscalaSpacing.xl),
              for (final role in SignInRole.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: NiscalaSpacing.m),
                  child: _RoleCard(role: role),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.role});

  final SignInRole role;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: NiscalaSpacing.xxl),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              minimumSize: const Size(double.infinity, 104),
              padding: const EdgeInsets.fromLTRB(
                146,
                NiscalaSpacing.m,
                NiscalaSpacing.l,
                NiscalaSpacing.m,
              ),
              side: BorderSide(color: theme.colorScheme.outline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(NiscalaRadius.card),
              ),
              textStyle: theme.textTheme.titleLarge,
            ),
            onPressed: () => context.push('/masuk', extra: role),
            child: Text(role.label),
          ),
        ),
        Positioned(
          left: NiscalaSpacing.l,
          bottom: 0,
          width: 120,
          height: 128,
          child: IgnorePointer(
            child: Image.asset(
              role.illustration,
              alignment: Alignment.bottomCenter,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ],
    );
  }
}
