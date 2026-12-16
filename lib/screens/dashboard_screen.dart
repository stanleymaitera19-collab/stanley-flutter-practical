import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../data/models.dart';
import '../debug_flags.dart';
import '../state/dashboard_controller.dart';
import '../state/wallet_controller.dart';
import '../theme/app_theme.dart';
import 'identity_screen.dart';
import 'wallet_screen.dart';

const double _screenPad = 20; // assumption: the brief gave no spacing values

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load once, after the first frame is drawn.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardController>().load();
    });
  }

  void _showDebugSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const _DebugSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stanley'),
        actions: [
          IconButton(
            tooltip: 'Debug switches',
            icon: const Icon(Icons.bug_report_outlined),
            onPressed: _showDebugSheet,
          ),
        ],
      ),
      body: SafeArea(
        child: switch (controller.status) {
          DashboardStatus.loading => const _LoadingView(),
          DashboardStatus.error => _ErrorView(
              message: controller.error ?? 'Something went wrong.',
              onRetry: controller.load,
            ),
          DashboardStatus.success => _DashboardBody(controller: controller),
        },
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    final data = controller.data!;

    return RefreshIndicator(
      onRefresh: controller.load,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(_screenPad),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _Header(name: data.customer.name),
                const SizedBox(height: AppSpacing.lg),
                _BalanceCard(
                  balance: data.balance,
                  hidden: controller.balanceHidden,
                  onToggle: controller.toggleBalanceHidden,
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text('Your card', style: AppText.heading),
                const SizedBox(height: AppSpacing.sm),
                _CardTile(card: data.card),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => WalletScreen(card: data.card),
                    ),
                  ),
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                  label: Text('Add to ${platformWalletName()}'),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const IdentityScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.verified_user_outlined),
                  label: const Text('Verify your identity'),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text('Recent activity', style: AppText.heading),
                const SizedBox(height: AppSpacing.sm),
              ]),
            ),
          ),
          // builder = only the rows on screen are built, so 1,000 items stay smooth
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: _screenPad),
            sliver: SliverList.builder(
              itemCount: data.activity.length,
              itemBuilder: (context, i) => _ActivityRow(item: data.activity[i]),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.primary.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Text(
        text,
        style: AppText.caption.copyWith(
          color: c.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        _Avatar(text: initialsOf(name)),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good morning',
                  style: AppText.caption.copyWith(color: c.textSecondary)),
              Text(name.split(' ').first, style: AppText.title),
            ],
          ),
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.balance,
    required this.hidden,
    required this.onToggle,
  });

  final Balance balance;
  final bool hidden;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shown = formatMoney(balance.amount, currency: balance.currency);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.border.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Available balance',
                    style: AppText.caption.copyWith(color: c.textSecondary)),
                Semantics(
                  label: hidden ? 'Balance hidden' : 'Balance $shown',
                  child: ExcludeSemantics(
                    child: Text(hidden ? 'USD ••••••' : shown,
                        style: AppText.display),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: hidden ? 'Show balance' : 'Hide balance',
            onPressed: onToggle,
            icon: Icon(hidden
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined),
          ),
        ],
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  const _CardTile({required this.card});

  final CardInfo card;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.border.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF1F2937),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${card.brand} •••• ${card.last4}',
                    style: AppText.body.copyWith(fontWeight: FontWeight.w500)),
                Text('Expires ${card.expiry}',
                    style: AppText.caption.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.item});

  final ActivityItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          _Avatar(text: initialsOf(item.title)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: AppText.body, maxLines: 2),
                Text(formatDate(item.date),
                    style: AppText.caption.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            formatMoney(item.amount, showSign: item.isCredit),
            style: AppText.body.copyWith(
              fontWeight: FontWeight.w500,
              color: item.isCredit ? c.success : c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.height, this.width});

  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: context.colors.border.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading your account',
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(_screenPad),
        child: Column(
          children: [
            const Row(
              children: [
                _SkeletonBox(height: 44, width: 44),
                SizedBox(width: AppSpacing.md),
                _SkeletonBox(height: 32, width: 140),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const _SkeletonBox(height: 96),
            const SizedBox(height: AppSpacing.lg),
            const _SkeletonBox(height: 64),
            const SizedBox(height: AppSpacing.lg),
            for (var i = 0; i < 4; i++) ...const [
              _SkeletonBox(height: 48),
              SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(_screenPad),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: c.error),
            const SizedBox(height: AppSpacing.md),
            const Text('Could not load', style: AppText.title),
            const SizedBox(height: AppSpacing.sm),
            Text(message,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: c.textSecondary)),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

class _DebugSheet extends StatelessWidget {
  const _DebugSheet();

  @override
  Widget build(BuildContext context) {
    final flags = context.watch<DebugFlags>();
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwitchListTile(
            title: const Text('Make dashboard fail'),
            subtitle: const Text('Then pull to refresh or tap Try again'),
            value: flags.failDashboard,
            onChanged: (v) => flags.failDashboard = v,
          ),
          SwitchListTile(
            title: const Text('Make liveness check fail'),
            value: flags.failLiveness,
            onChanged: (v) => flags.failLiveness = v,
          ),
        ],
      ),
    );
  }
}