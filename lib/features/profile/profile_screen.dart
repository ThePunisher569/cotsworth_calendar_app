import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/permissions/location_notice_handler.dart';
import '../../core/theme/app_theme.dart';
import 'presentation/widgets/saved_location_card.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/smooth_page_transitions.dart';
import '../settings/presentation/cubit/settings_cubit.dart';
import '../auth/domain/auth_user.dart';
import '../auth/presentation/cubit/auth_cubit.dart';
import '../auth/presentation/cubit/auth_state.dart';
import '../auth/presentation/widgets/auth_feedback_banner.dart';

/// User profile page displaying account details, vibrant green verified badge,
/// display name editor, disabled email field, and account actions.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;

  @override
  void initState() {
    super.initState();
    final state = context.read<AuthCubit>().state;
    final initialName = state is AuthAuthenticated ? state.user.username : '';
    final initialEmail = state is AuthAuthenticated
        ? (state.user.email ?? 'Guest Session')
        : '';
    _nameCtrl = TextEditingController(text: initialName);
    _emailCtrl = TextEditingController(text: initialEmail);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await context.read<AuthCubit>().updateDisplayName(_nameCtrl.text);
  }

  Future<void> _confirmDeleteAccount(AuthUser user) async {
    final password = await showDialog<String?>(
      context: context,
      builder: (_) => _DeleteAccountDialog(isGuest: user.isGuest),
    );
    if (password == null || !mounted) return;
    final deleted = await context.read<AuthCubit>().deleteAccount(
      currentPassword: password.isEmpty ? null : password,
    );
    if (deleted && mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: SafeArea(
        child: LocationNoticeHandler.wrapWithListener(
          context,
          child: BlocConsumer<AuthCubit, AuthState>(
            listener: (context, state) {
              if (state is AuthAuthenticated && !state.isLoading) {
                if (_nameCtrl.text != state.user.username) {
                  _nameCtrl.text = state.user.username;
                }
                final nextEmail = state.user.email ?? 'Guest Session';
                if (_emailCtrl.text != nextEmail) {
                  _emailCtrl.text = nextEmail;
                }
              }
              if (state is AuthUnauthenticated &&
                  Navigator.of(context).canPop()) {
                Navigator.of(context).popUntil((r) => r.isFirst);
              }
            },
            builder: (context, state) {
              if (state is! AuthAuthenticated) {
                return const SizedBox.shrink();
              }
              final user = state.user;
              final isLoading = state.isLoading;
              final info = state.infoMessage;
              final error = state.errorMessage;

              return SingleChildScrollView(
                padding: const EdgeInsetsDirectional.all(20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Identity Header Card
                        StaggeredEntrance(
                          index: 0,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.all(20),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 30,
                                    backgroundColor: theme.colorScheme.primary
                                        .withAlpha(32),
                                    foregroundColor: theme.colorScheme.primary,
                                    child: user.isGuest
                                        ? const Icon(
                                            Icons.person_outline_rounded,
                                            size: 28,
                                          )
                                        : Text(
                                            user.initials,
                                            style: theme.textTheme.headlineSmall
                                                ?.copyWith(
                                                  color:
                                                      theme.colorScheme.primary,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                user.username,
                                                style: theme
                                                    .textTheme
                                                    .headlineSmall
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (!user.isGuest &&
                                                user.emailVerified)
                                              Padding(
                                                padding:
                                                    const EdgeInsetsDirectional.only(
                                                      start: 6,
                                                    ),
                                                child: Tooltip(
                                                  message:
                                                      l10n.profileVerifiedBadge,
                                                  child: Icon(
                                                    Icons.verified_rounded,
                                                    key: const Key(
                                                      'profile_verified_tick',
                                                    ),
                                                    size: 22,
                                                    color:
                                                        AppTheme.verifiedGreen(
                                                          context,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          user.accountSubtitle,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 6),
                                        AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 240,
                                          ),
                                          child: Wrap(
                                            key: ValueKey(
                                              '${user.isGuest}_${user.emailVerified}_${state.isVerifyingEmail}',
                                            ),
                                            spacing: 8,
                                            runSpacing: 6,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              Container(
                                                key: const Key(
                                                  'profile_verification_status_pill',
                                                ),
                                                padding:
                                                    const EdgeInsetsDirectional.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: user.emailVerified
                                                      ? AppTheme.verifiedGreen(
                                                          context,
                                                        ).withAlpha(28)
                                                      : state.isVerifyingEmail
                                                      ? theme
                                                            .colorScheme
                                                            .primary
                                                            .withAlpha(20)
                                                      : theme
                                                            .colorScheme
                                                            .surfaceContainerHigh,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        999,
                                                      ),
                                                  border: Border.all(
                                                    color: user.emailVerified
                                                        ? AppTheme.verifiedGreen(
                                                            context,
                                                          ).withAlpha(110)
                                                        : state.isVerifyingEmail
                                                        ? theme
                                                              .colorScheme
                                                              .primary
                                                              .withAlpha(90)
                                                        : theme
                                                              .colorScheme
                                                              .outlineVariant,
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    if (!user.isGuest &&
                                                        !user.emailVerified &&
                                                        state
                                                            .isVerifyingEmail) ...[
                                                      SizedBox(
                                                        width: 10,
                                                        height: 10,
                                                        child:
                                                            CircularProgressIndicator(
                                                              strokeWidth: 1.6,
                                                              color: theme
                                                                  .colorScheme
                                                                  .primary,
                                                            ),
                                                      ),
                                                      const SizedBox(width: 5),
                                                    ],
                                                    Text(
                                                      user.isGuest
                                                          ? l10n.profileGuestSession
                                                          : user.emailVerified
                                                          ? l10n.profileVerifiedBadge
                                                          : state
                                                                .isVerifyingEmail
                                                          ? l10n.profileWaitingConfirmation
                                                          : l10n.profileVerificationPending,
                                                      style: theme.textTheme.labelSmall?.copyWith(
                                                        fontSize: 10.5,
                                                        color:
                                                            user.emailVerified
                                                            ? AppTheme.verifiedGreen(
                                                                context,
                                                              )
                                                            : state
                                                                  .isVerifyingEmail
                                                            ? theme
                                                                  .colorScheme
                                                                  .primary
                                                            : theme
                                                                  .colorScheme
                                                                  .onSurfaceVariant,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (!user.isGuest &&
                                                  !user.emailVerified)
                                                ActionChip(
                                                  key: const Key(
                                                    'profile_send_verification_button',
                                                  ),
                                                  avatar: const Icon(
                                                    Icons.send_outlined,
                                                    size: 14,
                                                  ),
                                                  label: Text(
                                                    state.isVerifyingEmail
                                                        ? l10n.profileResendShort
                                                        : l10n.dialogSendVerificationEmail,
                                                    style: theme
                                                        .textTheme
                                                        .labelSmall
                                                        ?.copyWith(
                                                          fontSize: 10.5,
                                                        ),
                                                  ),
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  onPressed: isLoading
                                                      ? null
                                                      : () => context
                                                            .read<AuthCubit>()
                                                            .sendVerificationEmail(),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (error != null || info != null) ...[
                          const SizedBox(height: 10),
                          AuthFeedbackBanner(
                            infoMessage: info,
                            errorMessage: error,
                            infoKey: const Key('profile_info_banner'),
                            errorKey: const Key('profile_error_banner'),
                            onDismiss: () =>
                                context.read<AuthCubit>().clearMessages(),
                          ),
                        ],
                        const SizedBox(height: 14),
                        // Edit User Info Form
                        StaggeredEntrance(
                          index: 1,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.all(20),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      l10n.profileEditSection,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            letterSpacing:
                                                settings.localeCode.isRtl
                                                ? 0.0
                                                : 0.8,
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: 14),
                                    TextFormField(
                                      key: const Key('profile_name_field'),
                                      controller: _nameCtrl,
                                      enabled: !user.isGuest && !isLoading,
                                      decoration: InputDecoration(
                                        labelText: l10n.profileDisplayNameLabel,
                                        prefixIcon: const Icon(
                                          Icons.badge_outlined,
                                        ),
                                      ),
                                      validator: (v) {
                                        if (v == null || v.trim().length < 2) {
                                          return l10n.authRequired;
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      key: const Key('profile_email_field'),
                                      controller: _emailCtrl,
                                      enabled: false,
                                      readOnly: true,
                                      decoration: InputDecoration(
                                        labelText:
                                            l10n.profileAccountEmailLabel,
                                        prefixIcon: const Icon(
                                          Icons.email_outlined,
                                        ),
                                        helperText:
                                            l10n.profileEmailLockedHelper,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    if (user.isGuest)
                                      Text(
                                        l10n.profileGuestEditNotice,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      )
                                    else
                                      FilledButton.icon(
                                        key: const Key('profile_save_button'),
                                        onPressed: isLoading ? null : _saveName,
                                        icon: const Icon(Icons.save_rounded),
                                        label: Text(
                                          isLoading
                                              ? l10n.profileSavingButton
                                              : l10n.profileUpdateButton,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const StaggeredEntrance(
                          index: 2,
                          child: Card(
                            child: Padding(
                              padding: EdgeInsetsDirectional.all(14),
                              child: SavedLocationCard(
                                keyPrefix: 'profile_location',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Danger Zone: Sign Out & Delete Account
                        StaggeredEntrance(
                          index: 3,
                          child: Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: theme.colorScheme.error.withAlpha(110),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    l10n.profileActionsSection,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      letterSpacing: settings.localeCode.isRtl
                                          ? 0.0
                                          : 0.8,
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  OutlinedButton.icon(
                                    key: const Key('profile_sign_out_button'),
                                    onPressed: isLoading
                                        ? null
                                        : () => context
                                              .read<AuthCubit>()
                                              .logout(),
                                    icon: const Icon(Icons.logout_rounded),
                                    label: Text(l10n.authSignOutButton),
                                  ),
                                  const SizedBox(height: 10),
                                  FilledButton.icon(
                                    key: const Key('profile_delete_button'),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: theme.colorScheme.error,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: isLoading
                                        ? null
                                        : () => _confirmDeleteAccount(user),
                                    icon: const Icon(
                                      Icons.delete_forever_rounded,
                                    ),
                                    label: Text(
                                      user.isGuest
                                          ? l10n.profileClearGuestButton
                                          : l10n.profileDeleteAccountButton,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.isGuest});
  final bool isGuest;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        widget.isGuest
            ? l10n.profileClearGuestDialogTitle
            : l10n.profileDeleteDialogTitle,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isGuest
                ? l10n.profileDeleteGuestBody
                : l10n.profileDeleteFirebaseBody,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (!widget.isGuest) ...[
            const SizedBox(height: 14),
            TextField(
              key: const Key('delete_account_password_field'),
              controller: _passCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l10n.profileDeleteCurrentPasswordLabel,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('confirm_delete_account_button'),
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(context).pop(_passCtrl.text),
          child: Text(
            widget.isGuest
                ? l10n.profileClearSessionConfirm
                : l10n.profileDeleteForeverConfirm,
          ),
        ),
      ],
    );
  }
}
