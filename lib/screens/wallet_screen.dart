import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../state/wallet_controller.dart';
import '../theme/app_theme.dart';

const double _screenPad = 20; // assumption: the brief gave no spacing values

final ButtonStyle _bigButton = FilledButton.styleFrom(
  minimumSize: const Size.fromHeight(52),
);

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key, required this.card});

  final CardInfo card;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WalletController(),
      child: _WalletView(card: card),
    );
  }
}

class _WalletView extends StatelessWidget {
  const _WalletView({required this.card});

  final CardInfo card;

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletController>();
    final Widget body = switch (wallet.step) {
      WalletStep.intro => _IntroStep(key: const ValueKey('intro'), card: card),
      WalletStep.code => const _CodeStep(key: ValueKey('code')),
      WalletStep.adding => const _AddingStep(key: ValueKey('adding')),
      WalletStep.success =>
        _SuccessStep(key: const ValueKey('success'), card: card),
    };

    return PopScope(
      // No backing out while the card is being added.
      canPop: wallet.step != WalletStep.adding,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Add to ${wallet.walletName}'),
          automaticallyImplyLeading: wallet.step != WalletStep.adding,
        ),
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: body,
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(_screenPad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _CardPreview extends StatelessWidget {
  const _CardPreview({required this.card});

  final CardInfo card;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: '${card.brand} ending ${card.last4}, expires ${card.expiry}',
      child: ExcludeSemantics(
        child: Container(
          height: 180,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: c.primary,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(card.brand,
                  style: AppText.heading.copyWith(color: c.onPrimary)),
              Text('•••• •••• •••• ${card.last4}',
                  style: AppText.title.copyWith(color: c.onPrimary)),
              Text('Expires ${card.expiry}',
                  style: AppText.body.copyWith(color: c.onPrimary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: c.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: AppText.body)),
        ],
      ),
    );
  }
}

class _IntroStep extends StatelessWidget {
  const _IntroStep({super.key, required this.card});

  final CardInfo card;

  @override
  Widget build(BuildContext context) {
    final wallet = context.read<WalletController>();
    final c = context.colors;
    return _Page(
      children: [
        _CardPreview(card: card),
        const SizedBox(height: AppSpacing.lg),
        const Text('Pay with your phone', style: AppText.title),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Add your card to ${wallet.walletName} to tap and pay in shops and online.',
          style: AppText.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.lg),
        const _Point(
          icon: Icons.sms_outlined,
          text: "We'll text you a 6-digit code to confirm it's you.",
        ),
        const _Point(
          icon: Icons.lock_outline,
          text: 'Shops never see your real card number.',
        ),
        const _Point(
          icon: Icons.delete_outline,
          text: 'You can remove the card from your wallet at any time.',
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          style: _bigButton,
          onPressed: wallet.start,
          child: const Text('Continue'),
        ),
      ],
    );
  }
}

class _CodeStep extends StatefulWidget {
  const _CodeStep({super.key});

  @override
  State<_CodeStep> createState() => _CodeStepState();
}

class _CodeStepState extends State<_CodeStep> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletController>();
    final c = context.colors;
    final ready = _controller.text.length == 6 && !wallet.checking;

    return _Page(
      children: [
        const Text('Enter your code', style: AppText.title),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'We sent a 6-digit code by SMS to your registered phone number.',
          style: AppText.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: _controller,
          autofocus: true,
          enabled: !wallet.checking,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          style: AppText.display.copyWith(
            color: c.textPrimary,
            letterSpacing: 8,
          ),
          decoration: InputDecoration(
            hintText: '••••••',
            errorText: wallet.codeError,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          onChanged: (_) {
            context.read<WalletController>().clearError();
            setState(() {});
          },
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          style: _bigButton,
          onPressed: ready
              ? () => context
                  .read<WalletController>()
                  .submitCode(_controller.text)
              : null,
          child: wallet.checking
              ? SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: c.onPrimary,
                  ),
                )
              : const Text('Verify'),
        ),
        TextButton(
          onPressed: wallet.checking
              ? null
              : () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('A new code has been sent.')),
                  ),
          child: const Text('Send a new code'),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Demo: any 6 digits work, except 000000.',
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

class _AddingStep extends StatelessWidget {
  const _AddingStep({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      liveRegion: true,
      label: 'Adding your card. Please wait.',
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(_screenPad),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.lg),
              const Text('Adding your card…', style: AppText.title),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Please keep this screen open.',
                style: AppText.body.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuccessStep extends StatelessWidget {
  const _SuccessStep({super.key, required this.card});

  final CardInfo card;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final wallet = context.read<WalletController>();
    return _Page(
      children: [
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: c.success.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, size: 48, color: c.success),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Text('Card added',
            textAlign: TextAlign.center, style: AppText.title),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${card.brand} •••• ${card.last4} is ready to use in ${wallet.walletName}.',
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          style: _bigButton,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}