/// Who may type in a chat. One place, so every screen agrees.
///
/// A chat takes voice only when both people are Citizens with no Foxer role,
/// or when it was opened through a private voice request. A Citizen and a
/// Foxer (venue or event inbox, Foxer profile) keep text, photos and voice.
/// Whether a user's roles include a Foxer role (venue, event, provider).
bool hasFoxerRole(Iterable<String> roles) =>
    roles.any((r) => r.toLowerCase().endsWith('foxer'));

bool isVoiceOnlyChat({
  required bool meIsFoxer,
  required bool otherIsFoxer,
  bool openedByVoiceRequest = false,
}) =>
    openedByVoiceRequest || !(meIsFoxer || otherIsFoxer);
