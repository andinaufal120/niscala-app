import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/form_widgets.dart';
import 'package:niscala/core/widgets/status_badge.dart';
import 'package:niscala/features/auth/data/welcome_store.dart';

const _slides = [
  (
    title: 'Niscala, kelola kost tanpa ribet',
    message: 'Satu aplikasi untuk pemilik, pengelola, dan penyewa kost.',
    illustration: _DashboardIllustration(),
  ),
  (
    title: 'Pembayaran dan keluhan, rapi di satu tempat',
    message:
        'Pantau sewa, verifikasi bukti bayar, dan tanggapi keluhan '
        'penyewa tanpa catatan manual.',
    illustration: ExcludeSemantics(child: _ActivityIllustration()),
  ),
  (
    title: 'AI ikut membantu pemilik kost',
    message:
        'AI merangkum keluhan dan menandai pembayaran yang berisiko, '
        'sehingga Anda tahu mana yang perlu didahulukan.',
    illustration: ExcludeSemantics(child: _AiIllustration()),
  ),
];

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  var _step = 0;
  var _saving = false;
  var _saveFailed = false;

  Future<void> _finish(String destination) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await completeWelcome();
    } on Exception {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveFailed = true;
      });
      return;
    }
    if (mounted) context.go(destination);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final slide = _slides[_step];
    final last = _step == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: NiscalaSpacing.xxl,
                  vertical: NiscalaSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '${_step + 1} dari ${_slides.length}',
                            style: theme.textTheme.labelMedium,
                          ),
                        ),
                        const SizedBox(width: NiscalaSpacing.s),
                        Flexible(
                          child: TextButton(
                            onPressed: _saving
                                ? null
                                : () => _finish('/pilih-peran'),
                            child: const Text('Lewati'),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: NiscalaSpacing.l,
                      ),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 300),
                        padding: const EdgeInsets.all(NiscalaSpacing.l),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(
                            NiscalaRadius.sheet,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: slide.illustration,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          liveRegion: true,
                          child: Text(
                            slide.title,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                        const SizedBox(height: NiscalaSpacing.m),
                        Text(
                          slide.message,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.secondary,
                          ),
                        ),
                        const SizedBox(height: NiscalaSpacing.xxl),
                        _WelcomeProgress(step: _step),
                        const SizedBox(height: NiscalaSpacing.xl),
                        if (_saveFailed) ...[
                          const FormMessage(
                            'Kemajuan belum tersimpan. Silakan coba lagi.',
                          ),
                          const SizedBox(height: NiscalaSpacing.m),
                        ],
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (_step > 0) ...[
                              Flexible(
                                flex: 2,
                                child: OutlinedButton(
                                  onPressed: _saving
                                      ? null
                                      : () => setState(() => _step--),
                                  child: const Text('Kembali'),
                                ),
                              ),
                              const SizedBox(width: NiscalaSpacing.m),
                            ],
                            Expanded(
                              flex: 3,
                              child: FilledButton(
                                onPressed: _saving
                                    ? null
                                    : last
                                    ? () => _finish('/pilih-peran')
                                    : () => setState(() => _step++),
                                child: Text(last ? 'Masuk' : 'Lanjut'),
                              ),
                            ),
                          ],
                        ),
                        if (last)
                          TextButton(
                            onPressed: _saving
                                ? null
                                : () => _finish('/daftar'),
                            child: const Text(
                              'Pemilik kost baru? Daftar',
                              textAlign: TextAlign.center,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeProgress extends StatelessWidget {
  const _WelcomeProgress({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: NiscalaSpacing.s,
      children: [
        for (var i = 0; i < _slides.length; i++)
          Container(
            width: i == step ? NiscalaSpacing.xxl : NiscalaSpacing.s,
            height: NiscalaSpacing.s,
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: i == step ? colors.primary : colors.outline,
            ),
          ),
      ],
    );
  }
}

class _DashboardIllustration extends StatelessWidget {
  const _DashboardIllustration();

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/onboarding/dashboard.png',
    height: 260,
    fit: BoxFit.contain,
    semanticLabel: 'Dua orang meninjau dasbor bersama di depan komputer',
  );
}

class _ActivityIllustration extends StatelessWidget {
  const _ActivityIllustration();

  @override
  Widget build(BuildContext context) {
    final badges = NiscalaTokens.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: NiscalaSpacing.m,
      children: [
        _ActivityExample(
          icon: Icons.payments_outlined,
          title: 'Pembayaran sewa',
          label: 'Lunas',
          colors: badges.paymentPaid,
        ),
        _ActivityExample(
          icon: Icons.build_outlined,
          title: 'Keluhan penyewa',
          label: 'Diproses',
          colors: badges.complaintInProgress,
        ),
      ],
    );
  }
}

class _ActivityExample extends StatelessWidget {
  const _ActivityExample({
    required this.icon,
    required this.title,
    required this.label,
    required this.colors,
  });

  final IconData icon;
  final String title;
  final String label;
  final BadgeColors colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(NiscalaSpacing.m),
        child: Row(
          spacing: NiscalaSpacing.m,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NiscalaSpacing.s,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const _ExampleLine(widthFactor: 0.6),
                ],
              ),
            ),
            Flexible(
              child: StatusBadge(label: label, colors: colors),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiIllustration extends StatelessWidget {
  const _AiIllustration();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final badges = NiscalaTokens.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(NiscalaSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: NiscalaSpacing.m,
          children: [
            Row(
              spacing: NiscalaSpacing.m,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(NiscalaRadius.small),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(NiscalaSpacing.s),
                    child: Icon(
                      Icons.auto_awesome,
                      color: colors.onPrimary,
                      size: 20,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Ringkasan AI',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const _ExampleLine(),
            const _ExampleLine(widthFactor: 0.82),
            Wrap(
              spacing: NiscalaSpacing.s,
              runSpacing: NiscalaSpacing.s,
              children: [
                StatusBadge(
                  label: 'Prioritas keluhan',
                  colors: badges.urgencyHigh,
                ),
                StatusBadge(
                  label: 'Risiko pembayaran',
                  colors: badges.paymentPaid,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ExampleLine extends StatelessWidget {
  const _ExampleLine({this.widthFactor = 1});

  final double widthFactor;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: widthFactor,
    child: Container(
      height: NiscalaSpacing.s,
      decoration: ShapeDecoration(
        color: Theme.of(context).colorScheme.outlineVariant,
        shape: const StadiumBorder(),
      ),
    ),
  );
}
