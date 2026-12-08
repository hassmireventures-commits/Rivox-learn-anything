/// Filter for split settings hubs from You → Study / Account / AI.
enum SettingsHub {
  all,
  study,
  account,
  ai,
}

extension SettingsHubFilter on SettingsHub {
  bool includesSection(String sectionId) {
    return switch (this) {
      SettingsHub.all => true,
      SettingsHub.study => sectionId == 'goals' || sectionId == 'habits' || sectionId == 'support',
      SettingsHub.account =>
        sectionId == 'account' ||
        sectionId == 'app' ||
        sectionId == 'privacy' ||
        sectionId == 'about',
      SettingsHub.ai => sectionId == 'ai',
    };
  }

  bool get showsProfileHeader => this == SettingsHub.all || this == SettingsHub.account;
}
