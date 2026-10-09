import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/providers/auth_providers.dart';
import '../../moderation/widgets/moderation_actions.dart';
import '../models/post.dart';
import '../providers/community_providers.dart';

/// Maximum post length.
const maxPostLength = 1000;

/// Create ([postId] null) or edit a post.
class PostEditorScreen extends ConsumerWidget {
  const PostEditorScreen({super.key, this.postId});

  final int? postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = postId;
    if (id == null) return const _Editor();
    final post = ref.watch(postDetailProvider(id));
    return switch (post) {
      AsyncValue(hasValue: true, :final value?) => _Editor(initial: value),
      AsyncValue(:final error?) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: error,
          onRetry: () => ref.invalidate(postDetailProvider(id)),
        ),
      ),
      _ => const Scaffold(body: LoadingView()),
    };
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({this.initial});

  final Post? initial;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late final _text = TextEditingController(text: widget.initial?.text);
  String? _imagePath;

  bool get _isEdit => widget.initial != null;

  bool get _isDirty =>
      _text.text.trim() != (widget.initial?.text ?? '').trim() ||
      _imagePath != null;

  bool get _canSubmit {
    final text = _text.text.trim();
    return text.isNotEmpty && text.length <= maxPostLength && _isDirty;
  }

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await pickPhoto(context);
    if (file != null && mounted) setState(() => _imagePath = file.path);
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    final l10n = context.l10n;
    if (!await ensureGuidelinesAccepted(context, ref) || !mounted) return;
    try {
      await ref
          .read(postEditorProvider.notifier)
          .submit(
            postId: widget.initial?.id,
            text: _text.text.trim(),
            imagePath: _imagePath,
          );
      if (!mounted) return;
      showAppSnackBar(
        context,
        _isEdit ? l10n.communityPostUpdated : l10n.communityPostPublished,
        type: SnackType.success,
      );
      context.pop();
    } on Object catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    }
  }

  Future<void> _confirmDiscard() async {
    final l10n = context.l10n;
    final discard = await showConfirmDialog(
      context,
      title: l10n.communityDiscardTitle,
      confirmLabel: l10n.communityDiscard,
      destructive: true,
    );
    if (discard && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editor = ref.watch(postEditorProvider);
    final user = ref.watch(currentUserProvider);
    final existingImage = widget.initial?.imageUrl ?? '';
    final progress = editor.progress;

    return PopScope(
      canPop: !_isDirty && !editor.isSubmitting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !editor.isSubmitting) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEdit ? l10n.communityEditPost : l10n.communityNewPost),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: AppButton(
                label: _isEdit ? l10n.commonSave : l10n.communityPublish,
                isLoading: editor.isSubmitting,
                onPressed: _canSubmit ? _submit : null,
              ),
            ),
          ],
          bottom: editor.isSubmitting
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(4),
                  child: LinearProgressIndicator(
                    value: progress == null || progress >= 1 ? null : progress,
                  ),
                )
              : null,
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          children: [
            PageBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      UserAvatar(
                        name: user?.name ?? '',
                        imageUrl: user?.profilePicture,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          user?.name ?? '',
                          style: context.textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    controller: _text,
                    autofocus: !_isEdit,
                    enabled: !editor.isSubmitting,
                    minLines: 5,
                    maxLines: 12,
                    maxLength: maxPostLength,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: l10n.communityTextHint,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (_imagePath case final path?)
                    _PhotoPreview(
                      onRemove: editor.isSubmitting
                          ? null
                          : () => setState(() => _imagePath = null),
                      child: AppFileImage(path: path),
                    )
                  else if (existingImage.isNotEmpty) ...[
                    _PhotoPreview(child: AppNetworkImage(url: existingImage)),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.communityPhotoReplaceNote,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppButton.tonal(
                      label: _imagePath != null || existingImage.isNotEmpty
                          ? l10n.communityReplacePhoto
                          : l10n.communityAddPhoto,
                      icon: Icons.add_photo_alternate_outlined,
                      onPressed: editor.isSubmitting ? null : _pickPhoto,
                    ),
                  ),
                  if (editor.isSubmitting &&
                      progress != null &&
                      progress < 1) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.communityUploading('${(progress * 100).round()}%'),
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({required this.child, this.onRemove});

  final Widget child;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.lgAll,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            child,
            if (onRemove != null)
              Positioned(
                top: AppSpacing.sm,
                right: AppSpacing.sm,
                child: IconButton.filled(
                  tooltip: context.l10n.commonRemove,
                  onPressed: onRemove,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.55),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
