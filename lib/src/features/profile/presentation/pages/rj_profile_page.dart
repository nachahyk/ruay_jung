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
      ),
    );
  }
}
