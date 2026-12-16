import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../debug_flags.dart';
import '../state/identity_controller.dart';
import '../theme/app_theme.dart';

const double _screenPad = 20; // assumption: the brief gave no spacing values

final ButtonStyle _bigButton = FilledButton.styleFrom(
  minimumSize: const Size.fromHeight(52),
);

class IdentityScreen extends StatelessWidget {
  const IdentityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => IdentityController(ctx.read<DebugFlags>()),
      child: const _IdentityView(),
    );
  }
}

class _IdentityView extends StatelessWidget {
  const _IdentityView();

  @override
  Widget build(BuildContext context) {
    final identity = context.watch<IdentityController>();
    final Widget body = switch (identity.step) {
      IdentityStep.intro => const _IntroStep(key: ValueKey('intro')),
      IdentityStep.document => const _DocumentStep(key: ValueKey('document')),
      IdentityStep.liveness => const _LivenessStep(key: ValueKey('liveness')),
      IdentityStep.success => const _SuccessStep(key: ValueKey('success')),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Verify your identity')),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: body,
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
  const _IntroStep({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return _Page(
      children: [
        const SizedBox(height: AppSpacing.md),
        const Text('Confirm it\'s you', style: AppText.title),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Two quick steps keep your account and your money safe.',
          style: AppText.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.lg),
        const _Point(
          icon: Icons.badge_outlined,
          text: 'Take a clear photo of your ID document.',
        ),
        const _Point(
          icon: Icons.face_outlined,
          text: 'Then complete three short face checks.',
        ),
        const _Point(
          icon: Icons.lock_outline,
          text: 'Demo only: nothing is uploaded or stored.',
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          style: _bigButton,
          onPressed: context.read<IdentityController>().begin,
          child: const Text('Start'),
        ),
      ],
    );
  }
}

Future<void> _pickDocument(BuildContext context, ImageSource source) async {
  final controller = context.read<IdentityController>();
  try {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file != null) controller.setDocument(file.path);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open the camera. Check permission and try again.'),
        ),
      );
    }
  }
}

class _DocumentStep extends StatelessWidget {
  const _DocumentStep({super.key});

  @override
  Widget build(BuildContext context) {
    final identity = context.watch<IdentityController>();
    final c = context.colors;
    final path = identity.documentPath;

    return _Page(
      children: [
        const Text('Photograph your ID', style: AppText.title),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Place the document on a flat, well-lit surface. Make sure all four corners and the text are visible.',
          style: AppText.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.lg),
        AspectRatio(
          aspectRatio: 1.6,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: c.border),
            ),
            child: path == null
                ? Center(
                    child: Icon(Icons.badge_outlined,
                        size: 48, color: c.textSecondary),
                  )
                : Image.file(
                    File(path),
                    fit: BoxFit.cover,
                    semanticLabel: 'Photo of your ID document',
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (path == null) ...[
          FilledButton.icon(
            style: _bigButton,
            onPressed: () => _pickDocument(context, ImageSource.camera),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('Take photo'),
          ),
          TextButton(
            onPressed: () => _pickDocument(context, ImageSource.gallery),
            child: const Text('Choose from gallery'),
          ),
        ] else ...[
          FilledButton(
            style: _bigButton,
            onPressed: identity.startLiveness,
            child: const Text('Use this photo'),
          ),
          TextButton(
            onPressed: identity.clearDocument,
            child: const Text('Retake'),
          ),
        ],
      ],
    );
  }
}

class _LivenessStep extends StatelessWidget {
  const _LivenessStep({super.key});

  @override
  Widget build(BuildContext context) {
    final identity = context.watch<IdentityController>();
    final c = context.colors;
    final state = identity.checkState;

    final String status;
    final Color statusColor;
    switch (state) {
      case CheckState.ready:
        status = 'Tap Start, then hold the pose.';
        statusColor = c.textSecondary;
      case CheckState.holding:
        status = 'Hold still…';
        statusColor = c.textPrimary;
      case CheckState.passed:
        status = 'Check passed';
        statusColor = c.success;
      case CheckState.failed:
        status = "We couldn't confirm that. Please try again.";
        statusColor = c.error;
    }

    final ringColor = state == CheckState.passed
        ? c.success
        : (state == CheckState.failed ? c.error : c.primary);

    return _Page(
      children: [
        Text(
          'Check ${identity.checkIndex + 1} of ${IdentityController.prompts.length}',
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(identity.prompt,
            textAlign: TextAlign.center, style: AppText.title),
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: SizedBox(
            width: 220,
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: identity.progress,
                    strokeWidth: 8,
                    backgroundColor: c.border.withValues(alpha: 0.3),
                    color: ringColor,
                  ),
                ),
                Container(
                  width: 168,
                  height: 168,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.surface,
                    border: Border.all(color: c.border),
                  ),
                  child: Icon(
                    state == CheckState.passed
                        ? Icons.check_rounded
                        : Icons.face_outlined,
                    size: 84,
                    color: state == CheckState.passed
                        ? c.success
                        : c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          liveRegion: true,
          child: Text(
            status,
            textAlign: TextAlign.center,
            style: AppText.heading.copyWith(color: statusColor),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          style: _bigButton,
          onPressed: switch (state) {
            CheckState.ready => identity.startHold,
            CheckState.failed => () {
                identity.retryCheck();
                identity.startHold();
              },
            _ => null,
          },
          child: Text(switch (state) {
            CheckState.ready => 'Start check',
            CheckState.holding => 'Hold still…',
            CheckState.passed => 'Passed',
            CheckState.failed => 'Try again',
          }),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Demo: checks are simulated. Use the bug icon on the dashboard to make a check fail.',
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

class _SuccessStep extends StatelessWidget {
  const _SuccessStep({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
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
        const Text('Identity verified',
            textAlign: TextAlign.center, style: AppText.title),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Your document and face checks are complete.',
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