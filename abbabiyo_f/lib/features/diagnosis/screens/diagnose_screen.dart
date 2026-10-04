import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../models/diagnosis.dart';
import '../providers/diagnosis_providers.dart';
import '../widgets/analysis_progress_overlay.dart';
import '../widgets/diagnosis_widgets.dart';
import '../widgets/photo_picker_card.dart';

/// Diagnose tab: pick a crop photo and analyze it.
class DiagnoseScreen extends ConsumerStatefulWidget {
  const DiagnoseScreen({super.key});

  @override
  ConsumerState<DiagnoseScreen> createState() => _DiagnoseScreenState();
}

class _DiagnoseScreenState extends ConsumerState<DiagnoseScreen> {
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _recoverLostPhoto();
  }

  /// Android may kill the app while the camera is open; recover the photo.
  Future<void> _recoverLostPhoto() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final response = await _picker.retrieveLostData();
      final file = response.file;
      if (file != null && mounted) {
        ref.read(diagnosisControllerProvider.notifier).selectImage(file.path);
      }
    } on Object {
      // Nothing to recover (or no plugin in tests).
    }
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        ref.read(diagnosisControllerProvider.notifier).selectImage(file.path);
      }
    } on PlatformException {
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.diagnosisCameraError,
          type: SnackType.error,
        );
      }
    }
  }

  Future<void> _retake() async {
    final source = await ImageSourceSheet.show(context);
    if (source != null) await _pick(source);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final flow = ref.watch(diagnosisControllerProvider);
    final controller = ref.read(diagnosisControllerProvider.notifier);

    ref.listen(diagnosisControllerProvider, (previous, next) {
      switch (next) {
        case DiagnosisCompleted(:final diagnosisId):
          HapticFeedback.mediumImpact();
          controller.reset();
          context.pushDiagnosisResult(diagnosisId);
        case DiagnosisFailed():
          HapticFeedback.heavyImpact();
        default:
          break;
      }
    });

    final analyzing = flow is DiagnosisAnalyzing ? flow : null;

    return PopScope(
      canPop: analyzing == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.cancel();
      },
      child: Scaffold(
        body: Stack(
          children: [
            CustomScrollView(
              slivers: [
                _Header(
                  onHistory: context.pushDiagnosisHistory,
                  historyTooltip: l10n.diagnosisHistoryTitle,
                ),
                SliverPageBody(
                  vertical: AppSpacing.lg,
                  sliver: SliverList.list(
                    children: [
                      InfoBanner(
                        message: l10n.diagnosisSupportedCrops,
                        icon: Icons.eco_outlined,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AnimatedSwitcher(
                        duration: AppDurations.normal,
                        child: switch (flow.imagePath) {
                          final path? => Column(
                            key: ValueKey(path),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              PhotoPreviewCard(
                                imagePath: path,
                                onRetake: _retake,
                                onRemove: controller.clearImage,
                              ),
                              if (flow case DiagnosisFailed(:final error)) ...[
                                const SizedBox(height: AppSpacing.md),
                                InfoBanner(
                                  message:
                                      '${l10n.diagnosisFailed}. ${context.errorMessage(error)}',
                                  icon: context.errorIcon(error),
                                  tone: InfoBannerTone.error,
                                ),
                              ],
                              const SizedBox(height: AppSpacing.lg),
                              AppButton(
                                label: flow is DiagnosisFailed
                                    ? l10n.commonRetry
                                    : l10n.diagnosisAnalyze,
                                icon: Icons.auto_awesome_rounded,
                                expand: true,
                                isLoading: analyzing != null,
                                onPressed: controller.analyze,
                              ),
                            ],
                          ),
                          null => PhotoPickerCard(
                            key: const ValueKey('picker'),
                            onCamera: () => _pick(ImageSource.camera),
                            onGallery: () => _pick(ImageSource.gallery),
                          ),
                        },
                      ),
                      SectionHeader(title: l10n.diagnosisTipsTitle),
                      IconTextRow(
                        icon: Icons.wb_sunny_outlined,
                        text: l10n.diagnosisTipLight,
                      ),
                      IconTextRow(
                        icon: Icons.crop_free_rounded,
                        text: l10n.diagnosisTipCloseUp,
                      ),
                      IconTextRow(
                        icon: Icons.center_focus_strong_outlined,
                        text: l10n.diagnosisTipFocus,
                      ),
                      IconTextRow(
                        icon: Icons.search_rounded,
                        text: l10n.diagnosisTipSymptoms,
                      ),
                      const _RecentDiagnoses(),
                      const SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
                ),
              ],
            ),
            if (analyzing != null)
              Positioned.fill(
                child: AnalysisProgressOverlay(
                  state: analyzing,
                  onCancel: controller.cancel,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onHistory, required this.historyTooltip});

  final VoidCallback onHistory;
  final String historyTooltip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SliverAppBar(
      pinned: true,
      expandedHeight: 200,
      foregroundColor: Colors.white,
      backgroundColor: context.colors.primary,
      actions: [
        IconButton(
          tooltip: historyTooltip,
          onPressed: onHistory,
          icon: const Icon(Icons.history_rounded),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsetsDirectional.only(
          start: AppSpacing.lg,
          bottom: AppSpacing.md,
        ),
        title: Text(
          l10n.diagnosisTitle,
          style: const TextStyle(color: Colors.white),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              BrandAssets.maizeSeedlings,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
            Positioned(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: 48,
              child: Text(
                l10n.diagnosisSubtitle,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentDiagnoses extends ConsumerWidget {
  const _RecentDiagnoses();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final history =
        ref.watch(diagnosisHistoryProvider).value ?? const <Diagnosis>[];
    if (history.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n.diagnosisRecent,
          actionLabel: l10n.commonSeeAll,
          onAction: context.pushDiagnosisHistory,
        ),
        for (final diagnosis in history.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: DiagnosisTile(
              diagnosis: diagnosis,
              onTap: () => context.pushDiagnosisResult(diagnosis.id),
            ),
          ),
      ],
    );
  }
}
