/// Who may type in a chat. One place, so every screen agrees.
///
/// A chat takes voice only when both people are Citizens with no Foxer role,
/// or when it was opened through a private voice request. A Citizen and a
/// Foxer (venue or event inbox, Foxer profile) keep text, photos and voice.
bool isVoiceOnlyChat({
  required bool meIsFoxer,
  required bool otherIsFoxer,
  bool openedByVoiceRequest = false,
}) =>
    openedByVoiceRequest || !(meIsFoxer || otherIsFoxer);
