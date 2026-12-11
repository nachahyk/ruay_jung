import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jung_studio_auth/jung_studio_auth.dart';

import 'package:ruay_jung/l10n/app_localizations.dart';

/// Ruay Jung's Profile tab — the shared [AccountProfilePage] with Ruay Jung's own
/// strings, and the same back-to-switcher app bar as the other tabs; its
/// colors come from the [RjTheme] the shell route wraps it in.
class RjProfilePage extends StatelessWidget {
  const RjProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AccountProfilePage(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.navBackToSwitcher,
          onPressed: () => context.go('/'),
        ),
      ),
      strings: AccountProfilePageStrings(
        title: l10n.profileTitle,
        guestName: l10n.profileGuestName,
        guestBadge: l10n.profileGuestBadge,
        emailLabel: l10n.profileEmailLabel,
        phoneLabel: l10n.profilePhoneLabel,
        addressLabel: l10n.profileAddressLabel,
        memberSinceLabel: l10n.profileMemberSinceLabel,
        notSet: l10n.profileNotSet,
        editButton: l10n.profileEditButton,
        editTitle: l10n.profileEditTitle,
        fullNameLabel: l10n.profileFullNameLabel,
        fullNameRequired: l10n.profileFullNameRequired,
        saveButton: l10n.commonSave,
        savedMessage: l10n.profileSavedMessage,
        signOutButton: l10n.profileSignOut,
        preferencesTitle: l10n.profilePreferences,
        languageLabel: l10n.profileLanguage,
        themeLabel: l10n.profileTheme,
        themeSystem: l10n.themeModeSystem,
        themeLight: l10n.themeModeLight,
        themeDark: l10n.themeModeDark,
        changePassword: ChangePasswordStrings(
          button: l10n.profileChangePasswordButton,
          title: l10n.profileChangePasswordTitle,
          currentPasswordLabel: l10n.profileCurrentPasswordLabel,
          newPasswordLabel: l10n.profileNewPasswordLabel,
          confirmPasswordLabel: l10n.profileConfirmPasswordLabel,
          passwordTooShort: l10n.profilePasswordTooShort,
          passwordsDoNotMatch: l10n.profilePasswordsDoNotMatch,
          passwordMustDiffer: l10n.profilePasswordMustDiffer,
          wrongCurrentPassword: l10n.profileWrongCurrentPassword,
          saveButton: l10n.commonSave,
          changedMessage: l10n.profilePasswordChanged,
        ),
      ),
    );
  }
}
