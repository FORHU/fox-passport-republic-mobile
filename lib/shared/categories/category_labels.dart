import 'package:flutter/material.dart';
import 'package:flutter_template/l10n/generated/app_localizations.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';

/// The words and icon for a bookable category (the API's name for it).
String categoryLabel(AppLocalizations l10n, String name) => switch (name) {
      'venues' => l10n.categoryVenues,
      'photography' => l10n.categoryPhotography,
      'videography' => l10n.categoryVideography,
      'dj' => l10n.categoryDj,
      'live_band' => l10n.categoryLiveBand,
      'mc' => l10n.categoryMc,
      'catering' => l10n.categoryCatering,
      'design' => l10n.categoryDesign,
      'service_staff' => l10n.categoryStaff,
      'entertainment' => l10n.categoryEntertainment,
      'sound_system' => l10n.categorySound,
      'decorations' => l10n.categoryDecor,
      'furnitures' => l10n.categoryFurniture,
      'equipment' => l10n.categoryEquipment,
      'lighting' => l10n.categoryLighting,
      'led_screens' => l10n.categoryLedScreens,
      'stage_truss' => l10n.categoryStageTruss,
      'special_effects' => l10n.categorySpecialEffects,
      'tents' => l10n.categoryTents,
      'linens_tableware' => l10n.categoryLinens,
      'generators_power' => l10n.categoryGenerators,
      'backdrops_props' => l10n.categoryBackdrops,
      'gowns_suits' => l10n.categoryGowns,
      'photo_booth' => l10n.categoryPhotoBooth,
      'drone_coverage' => l10n.categoryDrone,
      'live_streaming' => l10n.categoryLiveStreaming,
      'solo_performer' => l10n.categorySoloPerformer,
      'dancers' => l10n.categoryDancers,
      'kids_entertainers' => l10n.categoryKidsEntertainers,
      'cakes_desserts' => l10n.categoryCakes,
      'mobile_bar' => l10n.categoryMobileBar,
      'food_carts' => l10n.categoryFoodCarts,
      'flowers' => l10n.categoryFlowers,
      'balloons' => l10n.categoryBalloons,
      'event_coordinators' => l10n.categoryCoordinators,
      'ushers' => l10n.categoryUshers,
      'security' => l10n.categorySecurity,
      'cleaning' => l10n.categoryCleaning,
      'hair_makeup' => l10n.categoryHairMakeup,
      'bridal_cars' => l10n.categoryBridalCars,
      'guest_shuttles' => l10n.categoryShuttles,
      _ => _humanize(name),
    };

/// A category the app has no word for yet: "beach_resort" -> "Beach resort".
String _humanize(String name) {
  final spaced = name.replaceAll('_', ' ').trim();
  if (spaced.isEmpty) return name;
  return spaced[0].toUpperCase() + spaced.substring(1);
}

IconData categoryIcon(String name) => switch (name) {
      'venues' => Icons.apartment_outlined,
      'photography' => Icons.photo_camera_outlined,
      'videography' => Icons.videocam_outlined,
      'dj' => Icons.album_outlined,
      'live_band' => Icons.music_note_outlined,
      'mc' => Icons.mic_none_rounded,
      'catering' => Icons.restaurant_outlined,
      'design' => Icons.palette_outlined,
      'service_staff' => Icons.badge_outlined,
      'entertainment' => Icons.theater_comedy_outlined,
      'sound_system' => Icons.speaker_outlined,
      'decorations' => Icons.celebration_outlined,
      'furnitures' => Icons.chair_outlined,
      'equipment' => Icons.build_outlined,
      'lighting' => Icons.lightbulb_outline_rounded,
      'led_screens' => Icons.tv_outlined,
      'tents' => Icons.holiday_village_outlined,
      'photo_booth' => Icons.camera_front_outlined,
      'cakes_desserts' => Icons.cake_outlined,
      'mobile_bar' => Icons.local_bar_outlined,
      'food_carts' => Icons.storefront_outlined,
      'flowers' => Icons.local_florist_outlined,
      'balloons' => Icons.bubble_chart_outlined,
      'event_coordinators' => Icons.assignment_ind_outlined,
      'security' => Icons.shield_outlined,
      _ => Icons.category_outlined,
    };

String occasionLabel(AppLocalizations l10n, Occasion occasion) =>
    switch (occasion) {
      Occasion.birthday => l10n.occasionBirthday,
      Occasion.wedding => l10n.occasionWedding,
      Occasion.corporate => l10n.occasionCorporate,
      Occasion.social => l10n.occasionSocial,
      Occasion.other => l10n.occasionOther,
    };
