import 'package:flutter/material.dart';

/// A background and the text or icon colour drawn on it: role chips, status
/// chips and badge rarity.
@immutable
class FoxPair {
  const FoxPair(this.background, this.foreground);

  factory FoxPair.lerp(FoxPair a, FoxPair b, double t) => FoxPair(
        Color.lerp(a.background, b.background, t)!,
        Color.lerp(a.foreground, b.foreground, t)!,
      );

  final Color background;
  final Color foreground;

  @override
  bool operator ==(Object other) =>
      other is FoxPair &&
      other.background == background &&
      other.foreground == foreground;

  @override
  int get hashCode => Object.hash(background, foreground);
}

/// Design tokens: the light colours. Source of truth: `HANDOFF.md`,
/// Phase 0 (§0.2 core tokens, §0.3 extended tokens).
///
/// Read them with `context.fox` (see `lib/core/utils/context_extensions.dart`).
/// New and redesigned code uses these tokens only; `AppColors` is the legacy
/// set, re-pointed to the light values until nothing uses it.
@immutable
class FoxColors extends ThemeExtension<FoxColors> {
  const FoxColors({
    required this.primary,
    required this.primaryStrong,
    required this.onPrimary,
    required this.primarySoft,
    required this.primaryText,
    required this.primarySoftBorder,
    required this.ink,
    required this.muted,
    required this.line,
    required this.ground,
    required this.surface,
    required this.social,
    required this.socialText,
    required this.success,
    required this.successSoft,
    required this.successText,
    required this.location,
    required this.chip,
    required this.sunken,
    required this.lineStrong,
    required this.inputBorder,
    required this.faint,
    required this.danger,
    required this.mediaBg,
    required this.onMedia,
    required this.mediaScrim,
    required this.glassOnMedia,
    required this.glassOnMediaBorder,
    required this.scrim,
    required this.scrimLight,
    required this.scrimFocus,
    required this.gold,
    required this.goldSoft,
    required this.goldLine,
    required this.mapLand,
    required this.mapPark,
    required this.mapWater,
    required this.mapBuilding,
    required this.mapRoad,
    required this.mapRoadEdge,
    required this.inkCardMuted,
    required this.roleCitizen,
    required this.roleVenue,
    required this.roleProvider,
    required this.roleEvent,
    required this.roleCoordinator,
    required this.roleGear,
    required this.roleService,
    required this.rolePartner,
    required this.rarityRare,
    required this.rarityCommon,
    required this.rarityLocked,
  });

  // ── Core (§0.2) ─────────────────────────────────────────────────────────

  /// Brand coral: fills that carry no text (progress, active dots, map pin).
  final Color primary;

  /// Primary buttons, active tab icon, links, prices you act on.
  final Color primaryStrong;

  /// Text and icons on [primaryStrong].
  final Color onPrimary;

  /// Selected chip fill, soft highlight, picked reaction.
  final Color primarySoft;

  /// Text on [primarySoft]; hashtags and @mentions.
  final Color primaryText;

  /// The border of a selected [primarySoft] chip.
  final Color primarySoftBorder;

  /// Main text; dark "feature" cards (`InkCard`).
  final Color ink;

  /// Secondary text, inactive icons and tabs.
  final Color muted;

  /// Hairlines, card borders, dividers.
  final Color line;

  /// Page background.
  final Color ground;

  /// Cards, sheets, the bottom bar, inputs.
  final Color surface;

  /// Social/gold accents (featured, tokens). Never white text on it.
  final Color social;

  /// Text on gold tints.
  final Color socialText;

  /// Online dot, "light traffic" dot.
  final Color success;

  /// "Coming", "Live", "Draft restored", Provider role chip.
  final Color successSoft;

  /// Text on [successSoft]; ETA.
  final Color successText;

  /// You-are-here dot, verified tick, Venue role.
  final Color location;

  // ── Surfaces (§0.3) ─────────────────────────────────────────────────────

  /// Neutral chip, segmented control track.
  final Color chip;

  /// Disabled, locked tile.
  final Color sunken;

  /// Outlined controls.
  final Color lineStrong;

  /// Text field edge (3:1 against the field and the page).
  final Color inputBorder;

  /// Placeholder, "or" divider.
  final Color faint;

  /// Delete, Block, End, Decline text.
  final Color danger;

  // ── Media (§0.3): the same in both modes ────────────────────────────────

  /// Behind letterboxed video.
  final Color mediaBg;

  /// Text and icons on photos and video. Always white.
  final Color onMedia;

  /// The opaque end of the bottom fade on video; fade it to transparent.
  final Color mediaScrim;

  /// Round buttons on video.
  final Color glassOnMedia;

  /// The border of [glassOnMedia] buttons.
  final Color glassOnMediaBorder;

  // ── Scrims (§0.3) ───────────────────────────────────────────────────────

  /// Behind sheets.
  final Color scrim;

  /// Behind popovers and menus.
  final Color scrimLight;

  /// Reaction and long-press modes.
  final Color scrimFocus;

  // ── Gold: stamps, tokens (§0.3) ─────────────────────────────────────────

  final Color gold;
  final Color goldSoft;

  /// Stamp tile border.
  final Color goldLine;

  // ── Map (§0.3) ──────────────────────────────────────────────────────────

  final Color mapLand;
  final Color mapPark;
  final Color mapWater;
  final Color mapBuilding;
  final Color mapRoad;
  final Color mapRoadEdge;

  /// The route line on a map.
  Color get route => primaryStrong;

  /// Secondary text on an `InkCard` ([ink] fill).
  final Color inkCardMuted;

  // ── Role chips (§0.3) ───────────────────────────────────────────────────

  final FoxPair roleCitizen;

  /// Venue Foxer, "Venue inbox".
  final FoxPair roleVenue;
  final FoxPair roleProvider;

  /// Event Foxer, "Event inbox".
  final FoxPair roleEvent;
  final FoxPair roleCoordinator;

  /// A Gear listing's tile, and a Services one's: the Provider space's two
  /// halves, which the Foxer mockups tint apart.
  final FoxPair roleGear;
  final FoxPair roleService;
  final FoxPair rolePartner;

  // ── Status chips (§0.3) ─────────────────────────────────────────────────

  FoxPair get statusLive => FoxPair(successSoft, successText);
  FoxPair get statusPending => FoxPair(goldSoft, socialText);
  FoxPair get statusDraft => FoxPair(chip, muted);
  FoxPair get statusCancelled => FoxPair(chip, muted);
  FoxPair get statusAttended => FoxPair(successSoft, successText);

  // ── Badge rarity (§0.3) ─────────────────────────────────────────────────

  FoxPair get rarityLegendary => FoxPair(goldSoft, socialText);
  FoxPair get rarityEpic => FoxPair(primarySoft, primaryText);
  final FoxPair rarityRare;
  final FoxPair rarityCommon;
  final FoxPair rarityLocked;

  // ── Instances ───────────────────────────────────────────────────────────

  static const light = FoxColors(
    primary: Color(0xFFFF5A5F),
    primaryStrong: Color(0xFFD1323F),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFFFECEC),
    primaryText: Color(0xFFA8222D),
    primarySoftBorder: Color(0xFFF7C9CC),
    ink: Color(0xFF1B1740),
    muted: Color(0xFF5E5A7A),
    line: Color(0xFFE6E3F5),
    ground: Color(0xFFF7F6FF),
    surface: Color(0xFFFFFFFF),
    social: Color(0xFFFFC93C),
    socialText: Color(0xFF7A5600),
    success: Color(0xFF2BB673),
    successSoft: Color(0xFFE2F6EC),
    successText: Color(0xFF137A4A),
    location: Color(0xFF2F6FEB),
    chip: Color(0xFFEEEDF5),
    sunken: Color(0xFFF4F3F8),
    lineStrong: Color(0xFFD5D2EA),
    inputBorder: Color(0xFF8C88A6),
    faint: Color(0xFF8C88A6),
    danger: Color(0xFFB42318),
    mediaBg: Color(0xFF110E2B),
    onMedia: Color(0xFFFFFFFF),
    mediaScrim: Color(0xD9110E2B),
    glassOnMedia: Color(0x73110E2B),
    glassOnMediaBorder: Color(0x40FFFFFF),
    scrim: Color(0x8C110E2B),
    scrimLight: Color(0x47110E2B),
    scrimFocus: Color(0x73110E2B),
    gold: Color(0xFFE9B949),
    goldSoft: Color(0xFFFFF8E1),
    goldLine: Color(0xFFF1E2B3),
    mapLand: Color(0xFFF0EFFA),
    mapPark: Color(0xFFDDF3E6),
    mapWater: Color(0xFFD6E4FF),
    mapBuilding: Color(0xFFE6E3F5),
    mapRoad: Color(0xFFFFFFFF),
    mapRoadEdge: Color(0xFFDCD9EE),
    inkCardMuted: Color(0xFFC9C6E3),
    roleCitizen: FoxPair(Color(0xFFEEEDF5), Color(0xFF5E5A7A)),
    roleVenue: FoxPair(Color(0xFFE8F0FE), Color(0xFF1F4FBF)),
    roleProvider: FoxPair(Color(0xFFE2F6EC), Color(0xFF137A4A)),
    roleEvent: FoxPair(Color(0xFFFFECEC), Color(0xFFA8222D)),
    roleCoordinator: FoxPair(Color(0xFFF1EEFF), Color(0xFF5B47C9)),
    roleGear: FoxPair(Color(0xFFFFF1E0), Color(0xFF9A4A00)),
    roleService: FoxPair(Color(0xFFE0F5F2), Color(0xFF0B6A5C)),
    rolePartner: FoxPair(Color(0xFFFFF8E1), Color(0xFF7A5600)),
    rarityRare: FoxPair(Color(0xFFE8F0FE), Color(0xFF1F4FBF)),
    rarityCommon: FoxPair(Color(0xFFEEEDF5), Color(0xFF5E5A7A)),
    rarityLocked: FoxPair(Color(0xFFF4F3F8), Color(0xFF8C88A6)),
  );

  /// Dark values from HANDOFF §0.2/§0.3. The role, rarity and `inkCardMuted`
  /// values are not in the handoff (light only); they are derived so each
  /// pair keeps 4.5:1 (see `test/theme/fox_colors_test.dart`).
  static const dark = FoxColors(
    primary: Color(0xFFFF6B70),
    primaryStrong: Color(0xFFFF7A7F),
    onPrimary: Color(0xFF1B1740),
    primarySoft: Color(0xFF3A1C2A),
    primaryText: Color(0xFFFFB3B5),
    primarySoftBorder: Color(0xFF5A2A3A),
    ink: Color(0xFFF4F2FF),
    muted: Color(0xFFB7B3D6),
    line: Color(0xFF2E2A5A),
    ground: Color(0xFF110E2B),
    surface: Color(0xFF1B1740),
    social: Color(0xFFFFC93C),
    socialText: Color(0xFFFFD76B),
    success: Color(0xFF3DD68C),
    successSoft: Color(0xFF0F3325),
    successText: Color(0xFF7FE8B4),
    location: Color(0xFF5B8CFF),
    chip: Color(0xFF2E2A5A),
    sunken: Color(0xFF110E2B),
    lineStrong: Color(0xFF3A3670),
    inputBorder: Color(0xFF7D79A3),
    faint: Color(0xFF7D79A3),
    danger: Color(0xFFFF8A80),
    mediaBg: Color(0xFF110E2B),
    onMedia: Color(0xFFFFFFFF),
    mediaScrim: Color(0xD9110E2B),
    glassOnMedia: Color(0x73110E2B),
    glassOnMediaBorder: Color(0x40FFFFFF),
    scrim: Color(0x99000000),
    scrimLight: Color(0x66000000),
    scrimFocus: Color(0x8C000000),
    gold: Color(0xFFE9B949),
    goldSoft: Color(0xFF3A2E0A),
    goldLine: Color(0xFF5A4A1A),
    mapLand: Color(0xFF1A1738),
    mapPark: Color(0xFF12301F),
    mapWater: Color(0xFF14244A),
    mapBuilding: Color(0xFF25214A),
    mapRoad: Color(0xFF2E2A5A),
    mapRoadEdge: Color(0xFF3A3670),
    inkCardMuted: Color(0xFF5E5A7A),
    roleCitizen: FoxPair(Color(0xFF2E2A5A), Color(0xFFD9D6F0)),
    roleVenue: FoxPair(Color(0xFF14244A), Color(0xFFA9C2FF)),
    roleProvider: FoxPair(Color(0xFF0F3325), Color(0xFF7FE8B4)),
    roleEvent: FoxPair(Color(0xFF3A1C2A), Color(0xFFFFB3B5)),
    roleCoordinator: FoxPair(Color(0xFF2A2350), Color(0xFFC9BEFF)),
    roleGear: FoxPair(Color(0xFF3A2A14), Color(0xFFFFC27A)),
    roleService: FoxPair(Color(0xFF123A35), Color(0xFF7ADCCB)),
    rolePartner: FoxPair(Color(0xFF3A2E0A), Color(0xFFFFD76B)),
    rarityRare: FoxPair(Color(0xFF14244A), Color(0xFFA9C2FF)),
    rarityCommon: FoxPair(Color(0xFF2E2A5A), Color(0xFFD9D6F0)),
    rarityLocked: FoxPair(Color(0xFF110E2B), Color(0xFF7D79A3)),
  );

  @override
  FoxColors copyWith({
    Color? primary,
    Color? primaryStrong,
    Color? onPrimary,
    Color? primarySoft,
    Color? primaryText,
    Color? primarySoftBorder,
    Color? ink,
    Color? muted,
    Color? line,
    Color? ground,
    Color? surface,
    Color? social,
    Color? socialText,
    Color? success,
    Color? successSoft,
    Color? successText,
    Color? location,
    Color? chip,
    Color? sunken,
    Color? lineStrong,
    Color? inputBorder,
    Color? faint,
    Color? danger,
    Color? mediaBg,
    Color? onMedia,
    Color? mediaScrim,
    Color? glassOnMedia,
    Color? glassOnMediaBorder,
    Color? scrim,
    Color? scrimLight,
    Color? scrimFocus,
    Color? gold,
    Color? goldSoft,
    Color? goldLine,
    Color? mapLand,
    Color? mapPark,
    Color? mapWater,
    Color? mapBuilding,
    Color? mapRoad,
    Color? mapRoadEdge,
    Color? inkCardMuted,
    FoxPair? roleCitizen,
    FoxPair? roleVenue,
    FoxPair? roleProvider,
    FoxPair? roleEvent,
    FoxPair? roleCoordinator,
    FoxPair? roleGear,
    FoxPair? roleService,
    FoxPair? rolePartner,
    FoxPair? rarityRare,
    FoxPair? rarityCommon,
    FoxPair? rarityLocked,
  }) =>
      FoxColors(
        primary: primary ?? this.primary,
        primaryStrong: primaryStrong ?? this.primaryStrong,
        onPrimary: onPrimary ?? this.onPrimary,
        primarySoft: primarySoft ?? this.primarySoft,
        primaryText: primaryText ?? this.primaryText,
        primarySoftBorder: primarySoftBorder ?? this.primarySoftBorder,
        ink: ink ?? this.ink,
        muted: muted ?? this.muted,
        line: line ?? this.line,
        ground: ground ?? this.ground,
        surface: surface ?? this.surface,
        social: social ?? this.social,
        socialText: socialText ?? this.socialText,
        success: success ?? this.success,
        successSoft: successSoft ?? this.successSoft,
        successText: successText ?? this.successText,
        location: location ?? this.location,
        chip: chip ?? this.chip,
        sunken: sunken ?? this.sunken,
        lineStrong: lineStrong ?? this.lineStrong,
        inputBorder: inputBorder ?? this.inputBorder,
        faint: faint ?? this.faint,
        danger: danger ?? this.danger,
        mediaBg: mediaBg ?? this.mediaBg,
        onMedia: onMedia ?? this.onMedia,
        mediaScrim: mediaScrim ?? this.mediaScrim,
        glassOnMedia: glassOnMedia ?? this.glassOnMedia,
        glassOnMediaBorder: glassOnMediaBorder ?? this.glassOnMediaBorder,
        scrim: scrim ?? this.scrim,
        scrimLight: scrimLight ?? this.scrimLight,
        scrimFocus: scrimFocus ?? this.scrimFocus,
        gold: gold ?? this.gold,
        goldSoft: goldSoft ?? this.goldSoft,
        goldLine: goldLine ?? this.goldLine,
        mapLand: mapLand ?? this.mapLand,
        mapPark: mapPark ?? this.mapPark,
        mapWater: mapWater ?? this.mapWater,
        mapBuilding: mapBuilding ?? this.mapBuilding,
        mapRoad: mapRoad ?? this.mapRoad,
        mapRoadEdge: mapRoadEdge ?? this.mapRoadEdge,
        inkCardMuted: inkCardMuted ?? this.inkCardMuted,
        roleCitizen: roleCitizen ?? this.roleCitizen,
        roleVenue: roleVenue ?? this.roleVenue,
        roleProvider: roleProvider ?? this.roleProvider,
        roleEvent: roleEvent ?? this.roleEvent,
        roleCoordinator: roleCoordinator ?? this.roleCoordinator,
        roleGear: roleGear ?? this.roleGear,
        roleService: roleService ?? this.roleService,
        rolePartner: rolePartner ?? this.rolePartner,
        rarityRare: rarityRare ?? this.rarityRare,
        rarityCommon: rarityCommon ?? this.rarityCommon,
        rarityLocked: rarityLocked ?? this.rarityLocked,
      );

  @override
  FoxColors lerp(covariant ThemeExtension<FoxColors>? other, double t) {
    if (other is! FoxColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    FoxPair p(FoxPair a, FoxPair b) => FoxPair.lerp(a, b, t);
    return FoxColors(
      primary: c(primary, other.primary),
      primaryStrong: c(primaryStrong, other.primaryStrong),
      onPrimary: c(onPrimary, other.onPrimary),
      primarySoft: c(primarySoft, other.primarySoft),
      primaryText: c(primaryText, other.primaryText),
      primarySoftBorder: c(primarySoftBorder, other.primarySoftBorder),
      ink: c(ink, other.ink),
      muted: c(muted, other.muted),
      line: c(line, other.line),
      ground: c(ground, other.ground),
      surface: c(surface, other.surface),
      social: c(social, other.social),
      socialText: c(socialText, other.socialText),
      success: c(success, other.success),
      successSoft: c(successSoft, other.successSoft),
      successText: c(successText, other.successText),
      location: c(location, other.location),
      chip: c(chip, other.chip),
      sunken: c(sunken, other.sunken),
      lineStrong: c(lineStrong, other.lineStrong),
      inputBorder: c(inputBorder, other.inputBorder),
      faint: c(faint, other.faint),
      danger: c(danger, other.danger),
      mediaBg: c(mediaBg, other.mediaBg),
      onMedia: c(onMedia, other.onMedia),
      mediaScrim: c(mediaScrim, other.mediaScrim),
      glassOnMedia: c(glassOnMedia, other.glassOnMedia),
      glassOnMediaBorder: c(glassOnMediaBorder, other.glassOnMediaBorder),
      scrim: c(scrim, other.scrim),
      scrimLight: c(scrimLight, other.scrimLight),
      scrimFocus: c(scrimFocus, other.scrimFocus),
      gold: c(gold, other.gold),
      goldSoft: c(goldSoft, other.goldSoft),
      goldLine: c(goldLine, other.goldLine),
      mapLand: c(mapLand, other.mapLand),
      mapPark: c(mapPark, other.mapPark),
      mapWater: c(mapWater, other.mapWater),
      mapBuilding: c(mapBuilding, other.mapBuilding),
      mapRoad: c(mapRoad, other.mapRoad),
      mapRoadEdge: c(mapRoadEdge, other.mapRoadEdge),
      inkCardMuted: c(inkCardMuted, other.inkCardMuted),
      roleCitizen: p(roleCitizen, other.roleCitizen),
      roleVenue: p(roleVenue, other.roleVenue),
      roleProvider: p(roleProvider, other.roleProvider),
      roleEvent: p(roleEvent, other.roleEvent),
      roleCoordinator: p(roleCoordinator, other.roleCoordinator),
      roleGear: p(roleGear, other.roleGear),
      roleService: p(roleService, other.roleService),
      rolePartner: p(rolePartner, other.rolePartner),
      rarityRare: p(rarityRare, other.rarityRare),
      rarityCommon: p(rarityCommon, other.rarityCommon),
      rarityLocked: p(rarityLocked, other.rarityLocked),
    );
  }
}
