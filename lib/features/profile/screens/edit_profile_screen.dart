import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/location_fields.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/models/user.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/profile_providers.dart';

/// Edit name, photo and location (the phone number cannot be changed).
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profileEdit)),
      body: user == null ? const LoadingView() : _EditProfileForm(user: user),
    );
  }
}

class _EditProfileForm extends ConsumerStatefulWidget {
  const _EditProfileForm({required this.user});

  final User user;

  @override
  ConsumerState<_EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends ConsumerState<_EditProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.name);
  late String? _region = _nonEmpty(widget.user.region);
  late String? _zone = _nonEmpty(widget.user.zone);
  late String? _woreda = _nonEmpty(widget.user.woreda);
  String? _imagePath;
  var _showLocationErrors = false;
  var _saving = false;

  static String? _nonEmpty(String value) => value.isEmpty ? null : value;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await pickPhoto(context, maxWidth: 800, imageQuality: 80);
    if (file != null && mounted) setState(() => _imagePath = file.path);
  }

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    final locationValid = LocationFields.isComplete(_region, _zone, _woreda);
    setState(() => _showLocationErrors = !locationValid);
    if (!valid || !locationValid) return;

    final user = widget.user;
    String? changed(String? value, String original) =>
        value != null && value.trim() != original ? value.trim() : null;

    setState(() => _saving = true);
    try {
      final updated = await ref
          .read(profileRepositoryProvider)
          .updateProfile(
            name: changed(_name.text, user.name),
            region: changed(_region, user.region),
            zone: changed(_zone, user.zone),
            woreda: changed(_woreda, user.woreda),
            imagePath: _imagePath,
          );
      await ref.read(authControllerProvider.notifier).updateUser(updated);
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.profileSaved,
        type: SnackType.success,
      );
      context.pop();
    } on Object catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = widget.user;
    final colors = context.colors;
    final imagePath = _imagePath;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        children: [
          PageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Semantics(
                    button: true,
                    label: l10n.profileChangePhoto,
                    child: InkWell(
                      onTap: _saving ? null : _pickPhoto,
                      customBorder: const CircleBorder(),
                      child: Stack(
                        children: [
                          imagePath == null
                              ? UserAvatar(
                                  name: user.name,
                                  imageUrl: user.profilePicture,
                                  radius: 52,
                                )
                              : CircleAvatar(
                                  radius: 52,
                                  backgroundImage: FileImage(File(imagePath)),
                                ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              decoration: BoxDecoration(
                                color: colors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colors.surface,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                Icons.photo_camera_outlined,
                                size: 18,
                                color: colors.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: TextButton(
                    onPressed: _saving ? null : _pickPhoto,
                    child: Text(l10n.profileChangePhoto),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  controller: _name,
                  label: l10n.authFullNameLabel,
                  prefixIcon: Icons.person_outline_rounded,
                  textCapitalization: TextCapitalization.words,
                  enabled: !_saving,
                  validator: context.validators.fullName,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: l10n.authPhoneLabel,
                  initialValue: user.phoneNumber,
                  prefixIcon: Icons.phone_outlined,
                  enabled: false,
                  helper: l10n.profilePhoneReadOnly,
                ),
                SectionHeader(title: l10n.authLocationSection),
                LocationFields(
                  region: _region,
                  zone: _zone,
                  woreda: _woreda,
                  showErrors: _showLocationErrors,
                  enabled: !_saving,
                  onChanged: (region, zone, woreda) => setState(() {
                    _region = region;
                    _zone = zone;
                    _woreda = woreda;
                  }),
                ),
                const SizedBox(height: AppSpacing.xxxl),
                AppButton(
                  label: l10n.profileSaveChanges,
                  icon: Icons.check_rounded,
                  isLoading: _saving,
                  expand: true,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
