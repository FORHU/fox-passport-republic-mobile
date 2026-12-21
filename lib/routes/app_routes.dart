import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/navigation/root_navigator.dart';
import 'package:flutter_template/core/services/storage_service.dart';
import 'package:flutter_template/core/utils/context_extensions.dart';
import 'package:flutter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_template/features/auth/presentation/pages/account_setup_page.dart';
import 'package:flutter_template/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:flutter_template/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_template/features/auth/presentation/pages/register_page.dart';
import 'package:flutter_template/features/auth/presentation/pages/reset_password_page.dart';
import 'package:flutter_template/features/auth/presentation/pages/verify_email_page.dart';
import 'package:flutter_template/features/blocks/presentation/pages/blocked_users_page.dart';
import 'package:flutter_template/features/booking/presentation/pages/booking_flow_page.dart';
import 'package:flutter_template/features/booking/presentation/pages/item_booking_page.dart';
import 'package:flutter_template/features/directions/presentation/pages/directions_page.dart';
import 'package:flutter_template/features/event/presentation/pages/event_detail_page.dart';
import 'package:flutter_template/features/event/presentation/pages/scheduled_event_detail_page.dart';
import 'package:flutter_template/features/foxer/presentation/pages/foxer_profile_page.dart';
import 'package:flutter_template/features/foxer/presentation/pages/match_request_page.dart';
import 'package:flutter_template/features/gamification/domain/foxer_board.dart';
import 'package:flutter_template/features/gamification/presentation/pages/achievements_page.dart';
import 'package:flutter_template/features/gamification/presentation/pages/challenges_page.dart';
import 'package:flutter_template/features/gamification/presentation/pages/how_it_works_page.dart';
import 'package:flutter_template/features/gamification/presentation/pages/leaderboard_page.dart';
import 'package:flutter_template/features/gamification/presentation/pages/milestone_journey_page.dart';
import 'package:flutter_template/features/gamification/presentation/pages/milestones_page.dart';
import 'package:flutter_template/features/gamification/presentation/widgets/rewards_progress.dart';
import 'package:flutter_template/features/home/domain/home_categories.dart';
import 'package:flutter_template/features/home/presentation/controllers/home_filter.dart';
import 'package:flutter_template/features/home/presentation/pages/home_map_page.dart';
import 'package:flutter_template/features/home/presentation/pages/home_page.dart';
import 'package:flutter_template/features/invitation/domain/invitation.dart';
import 'package:flutter_template/features/invitation/presentation/pages/invitation_page.dart';
import 'package:flutter_template/features/location/presentation/pages/location_gate_page.dart';
import 'package:flutter_template/features/match_requests/presentation/pages/match_request_detail_page.dart';
import 'package:flutter_template/features/match_requests/presentation/pages/match_requests_page.dart';
import 'package:flutter_template/features/messages/data/messages_repository.dart';
import 'package:flutter_template/features/messages/domain/entities/conversation.dart';
import 'package:flutter_template/features/messages/presentation/pages/messages_chat_page.dart';
import 'package:flutter_template/features/messages/presentation/pages/messages_page.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/record_request_page.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/request_sent_page.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/top_up_page.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/voice_card_sheet.dart';
import 'package:flutter_template/features/messages/presentation/private_voice/voice_request_page.dart';
import 'package:flutter_template/features/my_qr/presentation/pages/my_qr_page.dart';
import 'package:flutter_template/features/notifications/data/notifications_repository.dart';
import 'package:flutter_template/features/notifications/presentation/pages/notifications_page.dart';
import 'package:flutter_template/features/occasion/presentation/pages/all_categories_page.dart';
import 'package:flutter_template/features/occasion/presentation/pages/occasion_page.dart';
import 'package:flutter_template/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:flutter_template/features/passport/presentation/pages/foxer_passport_page.dart';
import 'package:flutter_template/features/passport/presentation/pages/passport_page.dart';
import 'package:flutter_template/features/perks/domain/perk.dart';
import 'package:flutter_template/features/perks/presentation/pages/add_perk_page.dart';
import 'package:flutter_template/features/perks/presentation/pages/my_perks_page.dart';
import 'package:flutter_template/features/perks/presentation/pages/offered_perks_page.dart';
import 'package:flutter_template/features/perks/presentation/pages/package_perks_page.dart';
import 'package:flutter_template/features/perks/presentation/pages/perk_code_page.dart';
import 'package:flutter_template/features/perks/presentation/pages/perk_detail_page.dart';
import 'package:flutter_template/features/perks/presentation/pages/perk_scan_page.dart';
import 'package:flutter_template/features/perks/presentation/widgets/perks_section.dart';
import 'package:flutter_template/features/profile/presentation/pages/citizen_profile_page.dart';
import 'package:flutter_template/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:flutter_template/features/profile/presentation/pages/identity_page.dart';
import 'package:flutter_template/features/profile/presentation/pages/people_page.dart';
import 'package:flutter_template/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter_template/features/public_events/presentation/pages/public_agreement_page.dart';
import 'package:flutter_template/features/public_events/presentation/pages/public_event_page.dart';
import 'package:flutter_template/features/public_events/presentation/pages/public_events_page.dart';
import 'package:flutter_template/features/public_events/presentation/pages/public_requests_page.dart';
import 'package:flutter_template/features/republic/data/feed_controller.dart';
import 'package:flutter_template/features/republic/presentation/pages/compose_post_page.dart';
import 'package:flutter_template/features/republic/presentation/pages/post_page.dart';
import 'package:flutter_template/features/republic/presentation/pages/republic_page.dart';
import 'package:flutter_template/features/republic/presentation/pages/saved_posts_page.dart';
import 'package:flutter_template/features/republic/presentation/pages/videos_page.dart';
import 'package:flutter_template/features/republic/presentation/widgets/home_video_grid.dart';
import 'package:flutter_template/features/republic/presentation/widgets/profile_posts.dart';
import 'package:flutter_template/features/reviews/presentation/widgets/reviews_section.dart';
import 'package:flutter_template/features/rewards/presentation/pages/rewards_page.dart';
import 'package:flutter_template/features/rewards/presentation/pages/wallet_page.dart';
import 'package:flutter_template/features/roles/domain/role_application.dart';
import 'package:flutter_template/features/roles/presentation/pages/provider_application_page.dart';
import 'package:flutter_template/features/roles/presentation/pages/role_resubmit_page.dart';
import 'package:flutter_template/features/roles/presentation/pages/role_wizard_page.dart';
import 'package:flutter_template/features/roles/presentation/pages/roles_page.dart';
import 'package:flutter_template/features/search/presentation/pages/search_page.dart';
import 'package:flutter_template/features/settings/presentation/pages/change_password_page.dart';
import 'package:flutter_template/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter_template/features/spaces/data/active_space.dart';
import 'package:flutter_template/features/spaces/data/new_foxer.dart';
import 'package:flutter_template/features/spaces/data/spaces_repository.dart';
import 'package:flutter_template/features/spaces/domain/app_space.dart';
import 'package:flutter_template/features/spaces/domain/appointment_models.dart';
import 'package:flutter_template/features/spaces/domain/partner_models.dart';
import 'package:flutter_template/features/spaces/domain/provider_kind.dart';
import 'package:flutter_template/features/spaces/domain/space_models.dart';
import 'package:flutter_template/features/spaces/domain/team_models.dart';
import 'package:flutter_template/features/spaces/presentation/pages/booked_event_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/check_in_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/earnings_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/event_bids_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/event_calendar_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/event_more_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/event_overview_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/event_studio_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/events_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/listing_studio_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/open_slots_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/organizer_invitations_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/organizer_more_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/organizer_overview_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/package_status_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/partners_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/promotions_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/provider_listings_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/provider_more_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/provider_overview_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/received_item_bookings_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/team_detail_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/team_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/ticket_scanner_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_calendar_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_hub_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_more_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_overview_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_requests_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venue_studio_page.dart';
import 'package:flutter_template/features/spaces/presentation/pages/venues_page.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/open_packages.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_layout.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/space_switcher.dart';
import 'package:flutter_template/features/spaces/presentation/widgets/venue_apply_strip.dart';
import 'package:flutter_template/features/tickets/presentation/pages/item_booking_detail_page.dart';
import 'package:flutter_template/features/tickets/presentation/pages/tickets_page.dart';
import 'package:flutter_template/features/venue/presentation/pages/venue_detail_page.dart';
import 'package:flutter_template/features/welcome/presentation/pages/welcome_page.dart';
import 'package:flutter_template/routes/fox_sheet_page.dart';
import 'package:flutter_template/routes/route_names.dart';
import 'package:flutter_template/shared/catalog/catalog_item.dart';
import 'package:flutter_template/shared/catalog/open_by_id_page.dart';
import 'package:flutter_template/shared/categories/category_labels.dart';
import 'package:flutter_template/shared/categories/category_summary.dart';
import 'package:flutter_template/shared/events/event_package.dart';
import 'package:flutter_template/shared/guests/guest_list_pages.dart';
import 'package:flutter_template/shared/navigation/return_after_sign_in.dart';
import 'package:flutter_template/shared/places/my_places_page.dart';
import 'package:flutter_template/shared/tickets/ticket.dart';
import 'package:flutter_template/shared/voice/open_chat.dart';
import 'package:flutter_template/shared/widgets/fox_bottom_nav.dart';
import 'package:flutter_template/shared/widgets/main_layout.dart';
import 'package:go_router/go_router.dart';

/// The places a perk can be offered, from the person's own event packages
/// and venues: loading until both are in, an error if either fails.
AsyncValue<List<PerkTarget>> _perkTargets(
  AsyncValue<List<SpaceListing>> events,
  AsyncValue<List<SpaceListing>> venues,
) {
  if (events.hasError) return AsyncError(events.error!, events.stackTrace!);
  if (venues.hasError) return AsyncError(venues.error!, venues.stackTrace!);
  final e = events.asData?.value;
  final v = venues.asData?.value;
  if (e == null || v == null) return const AsyncLoading();
  return AsyncData([
    for (final l in e) PerkTarget(id: l.id, name: l.name, isVenue: false),
    for (final l in v) PerkTarget(id: l.id, name: l.name, isVenue: true),
  ]);
}

/// Listenable helper to notify GoRouter whenever auth state changes.
class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(
      authControllerProvider,
      (previous, next) {
        // Account setup (api#419) opens and closes with the same user signed
        // in, so the router listens for that too.
        if (previous?.isAuthenticated != next.isAuthenticated ||
            previous?.user?.needsCredentialSetup !=
                next.user?.needsCredentialSetup) {
          notifyListeners();
        }
      },
    );
  }

  final Ref _ref;
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  return RouterNotifier(ref);
});

/// The app's router. `redirect` guards routes based on auth state; the login
/// form and logout button also navigate explicitly with `context.go(...)`.
final goRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);
  // The citizen tabs' popups, so the floating bar can step aside for them.
  final popups = ShellPopups();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RouteNames.home,
    refreshListenable: notifier,
    redirect: (context, state) {
      final isAuth = ref.read(authControllerProvider).isAuthenticated;
      final goingToLogin = state.matchedLocation == RouteNames.login;
      final goingToRegister = state.matchedLocation == RouteNames.register;
      // Reachable while signed out: OTP verification and password recovery.
      const publicPaths = {
        RouteNames.login,
        RouteNames.register,
        RouteNames.verifyEmail,
        RouteNames.forgotPassword,
        RouteNames.resetPassword,
      };

      final at = state.matchedLocation;

      // An invitation link is for someone who may have no account yet
      // (mobile#569): signed out, it opens without the welcome or the login.
      if (!isAuth && at.startsWith('/invite/')) return null;

      if (!isAuth) {
        // First launch: the welcome carousel comes before anything else. Only
        // the recovery and register links (e.g. from an email) skip past it.
        final welcomeSeen = ref.read(storageServiceProvider).welcomeSeen;
        const bypassWelcome = {
          RouteNames.welcome,
          RouteNames.register,
          RouteNames.verifyEmail,
          RouteNames.forgotPassword,
          RouteNames.resetPassword,
        };
        if (!welcomeSeen && !bypassWelcome.contains(at)) {
          return RouteNames.welcome;
        }

        return (publicPaths.contains(at) || at == RouteNames.welcome)
            ? null
            : RouteNames.login;
      }

      // An account without a username (and a Google one without a
      // password) sets it up before anything else, onboarding included
      // (api#419, api#817).
      final mustSetUp =
          ref.read(authControllerProvider).user?.needsCredentialSetup ?? false;
      if (mustSetUp) {
        return at == RouteNames.accountSetup ? null : RouteNames.accountSetup;
      }
      if (at == RouteNames.accountSetup) return RouteNames.home;

      // Onboarding gate: new users see it once.
      final seenOnboarding = ref.read(storageServiceProvider).onboardingSeen;
      if (!seenOnboarding) {
        // Onboarding's last step opens a role application from the phone, so
        // that form (and a resubmission) is reachable before onboarding is
        // finished; without this the form closed as soon as it opened
        // (mobile#426).
        final allowed = at == RouteNames.onboarding ||
            at.startsWith('/roles/apply/') ||
            at.startsWith('/roles/resubmit/');
        return allowed ? null : RouteNames.onboarding;
      }

      // Location is asked once, before the app is used.
      final askedLocation = ref.read(storageServiceProvider).locationPromptSeen;
      if (!askedLocation) {
        return at == RouteNames.location ? null : RouteNames.location;
      }
      if (at == RouteNames.location) return RouteNames.home;

      // The carousel is a signed-out screen.
      if (goingToLogin || goingToRegister || at == RouteNames.welcome) {
        return RouteNames.home;
      }

      // A space needs the role that opens it.
      final roles = ref.read(heldRolesProvider);
      final inSpace = AppSpace.forPath(at);
      if (inSpace != null && !inSpace.isAvailableTo(roles)) {
        return RouteNames.home;
      }
      // Opening the app, or landing on Home, goes to the space they were last
      // working in. Switching back to Citizen saves Citizen first, so this
      // does not pull them out again.
      if (at == RouteNames.home) {
        // Sent to sign in from an invitation: back to it first.
        final back = ref.read(returnAfterSignInProvider).take();
        if (back != null) return back;
        final active = ref.read(activeSpaceProvider);
        if (active != AppSpace.citizen) return active.root;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.welcome,
        builder: (context, state) => const WelcomePage(),
      ),
      // The sign-in screens swap without a page transition: Nightfall and
      // the top stay put and only the form's sheet animates in
      // (AuthPageShell, mobile#687).
      GoRoute(
        path: RouteNames.login,
        pageBuilder: (context, state) => _authPage(
          state,
          LoginPage(
            email: state.uri.queryParameters['email'],
            passwordUpdated: state.uri.queryParameters['updated'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: RouteNames.register,
        pageBuilder: (context, state) => _authPage(state, const RegisterPage()),
      ),
      GoRoute(
        path: RouteNames.verifyEmail,
        pageBuilder: (context, state) => _authPage(
          state,
          VerifyEmailPage(email: state.uri.queryParameters['email']),
        ),
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        pageBuilder: (context, state) =>
            _authPage(state, const ForgotPasswordPage()),
      ),
      GoRoute(
        path: RouteNames.resetPassword,
        pageBuilder: (context, state) => _authPage(
          state,
          ResetPasswordPage(email: state.uri.queryParameters['email']),
        ),
      ),
      GoRoute(
        path: RouteNames.accountSetup,
        builder: (context, state) => const AccountSetupPage(),
      ),
      GoRoute(
        path: '/invite/:token',
        builder: (context, state) => InvitationPage(
          source: InvitationSource.token(state.pathParameters['token']!),
        ),
      ),
      GoRoute(
        path: '/invitation/:id',
        builder: (context, state) => InvitationPage(
          source: InvitationSource.guest(state.pathParameters['id']!),
          // Answered: its "You're invited" notice no longer needs action.
          onAnswered: () => ref.invalidate(notificationInboxProvider),
        ),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: RouteNames.location,
        builder: (context, state) => const LocationGatePage(),
      ),
      GoRoute(
        path: RouteNames.roles,
        builder: (context, state) => const RolesPage(),
      ),
      GoRoute(
        path: '/occasion/:name',
        builder: (context, state) => OccasionPage(
          occasion:
              Occasion.fromName(state.pathParameters['name']) ?? Occasion.other,
        ),
      ),
      GoRoute(
        path: RouteNames.allCategories,
        builder: (context, state) => const AllCategoriesPage(),
      ),
      GoRoute(
        path: RouteNames.settings,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: RouteNames.changePassword,
        builder: (context, state) => const ChangePasswordPage(),
      ),
      GoRoute(
        path: RouteNames.blockedUsers,
        builder: (context, state) => const BlockedUsersPage(),
      ),
      GoRoute(
        path: RouteNames.howItWorks,
        builder: (context, state) => const HowItWorksPage(),
      ),
      // Profile is opened from both Passport and Settings, so it is a screen
      // of its own, not part of the Passport tab: a route inside a tab cannot
      // be pushed from outside it (the tab's page would be on the stack twice).
      GoRoute(
        path: RouteNames.profile,
        builder: (context, state) => ProfilePage(
          activityBuilder: (context, profile) =>
              ProfilePosts(authorId: profile.id),
        ),
      ),
      GoRoute(
        path: RouteNames.people,
        builder: (context, state) => const PeoplePage(),
      ),
      GoRoute(
        path: RouteNames.citizenPattern,
        builder: (context, state) => CitizenProfilePage(
          userId: state.pathParameters['id']!,
          activityBuilder: (context, profile) =>
              ProfilePosts(authorId: profile.id),
          onMessage: (context, profile) => openChatWithUser(
            context,
            ref.read(messagesRepositoryProvider).startWithUser,
            profile.id,
          ),
        ),
      ),
      GoRoute(
        path: RouteNames.profileEdit,
        builder: (context, state) => const EditProfilePage(),
      ),
      GoRoute(
        path: RouteNames.identity,
        builder: (context, state) => const IdentityPage(),
      ),
      GoRoute(
        path: '/roles/apply/:roleType',
        redirect: (context, state) =>
            appliesInApp.contains(state.pathParameters['roleType'])
                ? null
                : RouteNames.roles,
        builder: (context, state) =>
            state.pathParameters['roleType'] == 'providerFoxer'
                ? const ProviderApplicationPage()
                : RoleWizardPage(
                    roleType: state.pathParameters['roleType']!,
                  ),
      ),
      GoRoute(
        path: '/roles/resubmit/:id',
        builder: (context, state) =>
            RoleResubmitPage(requestId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: RouteNames.spaceVenueStudio,
        builder: (context, state) => const VenueStudioPage(),
      ),
      GoRoute(
        path: '${RouteNames.spaceVenueStudio}/:venueId',
        builder: (context, state) =>
            VenueStudioPage(venueId: state.pathParameters['venueId']),
      ),
      for (final kind in ProviderKind.values) ...[
        GoRoute(
          path: kind.studio,
          builder: (context, state) => ListingStudioPage(kind: kind),
        ),
        GoRoute(
          path: '${kind.studio}/:id',
          builder: (context, state) => ListingStudioPage(
            kind: kind,
            listingId: state.pathParameters['id'],
          ),
        ),
      ],
      GoRoute(
        path: RouteNames.spaceTeamVenues,
        builder: (context, state) => const TeamPage(events: false),
      ),
      GoRoute(
        path: RouteNames.spaceTeamEvents,
        builder: (context, state) => const TeamPage(events: true),
      ),
      GoRoute(
        path: RouteNames.spaceBidEvents,
        builder: (context, state) => const TeamPage(events: true, bids: true),
      ),
      GoRoute(
        path: RouteNames.spaceBidDetail,
        redirect: (context, state) =>
            state.extra is TeamTarget ? null : RouteNames.spaceEvent,
        builder: (context, state) =>
            EventBidsPage(event: state.extra! as TeamTarget),
      ),
      GoRoute(
        path: RouteNames.spaceTeamDetail,
        // Opened with the venue or event as `extra`; without it (a restored
        // link) there is nothing to show, so go back to the list.
        redirect: (context, state) =>
            state.extra is TeamTarget ? null : RouteNames.spaceVenue,
        builder: (context, state) =>
            TeamDetailPage(target: state.extra! as TeamTarget),
      ),
      GoRoute(
        path: RouteNames.spaceEventStudio,
        builder: (context, state) => const EventStudioPage(),
      ),
      // One gear or service booking, from Tickets, a Supplier's Bookings or a
      // notification.
      GoRoute(
        path: '${RouteNames.itemBookingPass}/:kind/:id',
        builder: (context, state) => ItemBookingDetailPage(
          kind: state.pathParameters['kind']!,
          bookingId: state.pathParameters['id']!,
        ),
      ),
      // One booked event with its Suppliers, from Overview or a notification.
      GoRoute(
        path: '${RouteNames.spaceEvent}/booked/:eventId',
        builder: (context, state) =>
            BookedEventPage(eventId: state.pathParameters['eventId']!),
      ),
      GoRoute(
        path: '${RouteNames.spaceEventStudio}/:eventId',
        builder: (context, state) =>
            EventStudioPage(eventId: state.pathParameters['eventId']),
      ),
      // Where a package stands (mobile#509). Messaging is passed in, so the
      // spaces feature does not import messages.
      GoRoute(
        path: RouteNames.packageStatusPattern,
        builder: (context, state) => PackageStatusPage(
          eventId: state.pathParameters['id']!,
          onMessage: (context, userId) async {
            final id = await ref
                .read(messagesRepositoryProvider)
                .startWithUser(userId);
            if (context.mounted) await context.push<void>(RouteNames.chat(id));
          },
        ),
      ),
      // Private voice (Comment → private voice). The card is a sheet over
      // the comments; the rest are full screen, outside the shell.
      GoRoute(
        path: RouteNames.voiceCardPattern,
        pageBuilder: (context, state) => FoxSheetPage<void>(
          key: state.pageKey,
          child: VoiceCardSheet(
            userId: state.pathParameters['userId']!,
            postId: state.uri.queryParameters['post'],
          ),
        ),
      ),
      GoRoute(
        path: RouteNames.voiceRequestRecordPattern,
        builder: (context, state) => RecordRequestPage(
          userId: state.pathParameters['userId']!,
          postId: state.uri.queryParameters['post'],
        ),
      ),
      GoRoute(
        path: RouteNames.voiceTopUpPattern,
        builder: (context, state) => TopUpPage(
          need: int.tryParse(state.uri.queryParameters['need'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: RouteNames.voiceRequestDetailPattern,
        builder: (context, state) => VoiceRequestPage(
          requestId: state.pathParameters['requestId']!,
        ),
      ),
      GoRoute(
        path: RouteNames.voiceRequestSent,
        // Without its details (a stale link) there is nothing to show.
        redirect: (context, state) =>
            state.extra is RequestSent ? null : RouteNames.messages,
        builder: (context, state) =>
            RequestSentPage(sent: state.extra! as RequestSent),
      ),
      // A chat is full screen, outside the shell, so the bottom navigation is
      // not drawn over the composer.
      GoRoute(
        path: '${RouteNames.messages}/:conversationId',
        builder: (context, state) => MessagesChatPage(
          conversationId: state.pathParameters['conversationId']!,
          conversation:
              state.extra is Conversation ? state.extra! as Conversation : null,
        ),
      ),
      GoRoute(
        path: RouteNames.book,
        // The venue travels as `extra`; without it (a stale deep link) go back
        // to Search rather than show an empty flow.
        redirect: (context, state) =>
            state.extra is CatalogItem || state.extra is EventBookingArgs
                ? null
                : RouteNames.search,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is EventBookingArgs) {
            return BookingFlowPage(
              venue: extra.item,
              package: extra.package,
              excluded: extra.excluded,
            );
          }
          return BookingFlowPage(venue: extra! as CatalogItem);
        },
      ),
      GoRoute(
        path: RouteNames.republicCompose,
        builder: (context, state) => ComposePostPage(
          startWithVideo: state.uri.queryParameters['video'] == '1',
        ),
      ),
      GoRoute(
        path: '/republic/post/:id',
        builder: (context, state) => PostPage(
          postId: state.pathParameters['id']!,
          openComments: state.uri.queryParameters['comments'] == '1',
        ),
      ),
      GoRoute(
        path: RouteNames.republicSaved,
        builder: (context, state) => const SavedPostsPage(),
      ),
      GoRoute(
        path: RouteNames.myPlaces,
        builder: (context, state) => const MyPlacesPage(),
      ),
      GoRoute(
        path: RouteNames.wallet,
        builder: (context, state) => const WalletPage(),
      ),
      GoRoute(
        path: RouteNames.foxerPassport,
        builder: (context, state) => FoxerPassportPage(
          path: state.uri.queryParameters['path'] ?? 'user',
        ),
      ),
      GoRoute(
        path: RouteNames.achievements,
        builder: (context, state) => const AchievementsPage(),
      ),
      GoRoute(
        path: RouteNames.challenges,
        builder: (context, state) => const ChallengesPage(),
      ),
      GoRoute(
        path: RouteNames.milestones,
        builder: (context, state) => const MilestonesPage(),
        routes: [
          GoRoute(
            path: ':key',
            builder: (context, state) => MilestoneJourneyPage(
              milestoneKey: state.pathParameters['key'] ?? '',
            ),
          ),
        ],
      ),
      GoRoute(
        path: RouteNames.leaderboard,
        builder: (context, state) => LeaderboardPage(
          initialRole:
              LeaderboardRole.fromRoute(state.uri.queryParameters['role']) ??
                  LeaderboardRole.event,
        ),
      ),
      GoRoute(
        path: RouteNames.rewards,
        builder: (context, state) => const RewardsPage(
          progress: RewardsProgress(),
          perksSection: PerksSection(),
        ),
      ),
      // Token perks. `/perks/mine` comes before `/perks/:id` so it is not read
      // as a perk id.
      GoRoute(
        path: RouteNames.perksMine,
        builder: (context, state) => const MyPerksPage(),
      ),
      GoRoute(
        path: RouteNames.perksOffered,
        builder: (context, state) => const OfferedPerksPage(),
      ),
      GoRoute(
        path: RouteNames.perkNew,
        // Where a perk can go: the person's own event packages and venues,
        // read here so Perks does not import the spaces feature.
        builder: (context, state) => Consumer(
          builder: (context, ref, _) {
            final events = ref.watch(myEventsProvider);
            final venues = ref.watch(myVenuesProvider);
            final targets = _perkTargets(events, venues);
            return AddPerkPage(targets: targets);
          },
        ),
      ),
      GoRoute(
        path: RouteNames.myQr,
        builder: (context, state) => const MyQrPage(),
      ),
      GoRoute(
        path: RouteNames.directions,
        // The booking travels as `extra`; without it, or without coordinates
        // (a stale deep link), go to Bookings.
        redirect: (context, state) {
          final ticket = state.extra;
          return ticket is Ticket && ticket.hasPin ? null : RouteNames.tickets;
        },
        builder: (context, state) =>
            DirectionsPage(ticket: state.extra! as Ticket),
      ),
      GoRoute(
        path: RouteNames.homeMap,
        builder: (context, state) => HomeMapPage(
          unreadOf: (ref) =>
              ref.watch(notificationInboxProvider).value?.unreadCount ?? 0,
          onDetails: (item) => unawaited(_openPin(context, item)),
          // A video about the event or listing from the reels Home has
          // loaded; its page when there is none yet.
          onPlay: (item) {
            final container = ProviderScope.containerOf(context, listen: false);
            final category = container.read(homeCategoryProvider);
            final tab = homeFeedTab(
              categories: category == null ? const [] : homeApiNames(category),
              search: container.read(homeSearchProvider),
            );
            final posts =
                container.read(feedControllerProvider(tab)).value?.posts ??
                    const [];
            final post = posts
                .where((p) => p.videoUrl != null && p.listing?.id == item.id)
                .firstOrNull;
            unawaited(
              post == null
                  ? _openPin(context, item)
                  : context.push(RouteNames.videosAt(post.id, tab: tab)),
            );
          },
        ),
      ),
      GoRoute(
        path: RouteNames.videos,
        builder: (context, state) => VideosPage(
          tab: state.uri.queryParameters['tab'],
          initialPostId: state.uri.queryParameters['post'],
          onBack: () => context.pop(),
        ),
      ),
      GoRoute(
        path: RouteNames.perkScan,
        // The same camera the ticket check-in uses.
        builder: (context, state) => Consumer(
          builder: (context, ref, _) =>
              PerkScanPage(scan: ref.watch(ticketScannerProvider)),
        ),
      ),
      GoRoute(
        path: '/perks/package/:id',
        builder: (context, state) =>
            PackagePerksPage(templateId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/perks/:id',
        builder: (context, state) =>
            PerkDetailPage(perkId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: RouteNames.publicRequests,
        builder: (context, state) => const PublicRequestsPage(),
      ),
      GoRoute(
        path: '/public-requests/:id',
        builder: (context, state) =>
            PublicRequestPage(requestId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/public-agreement/:bookingId',
        builder: (context, state) =>
            PublicAgreementPage(bookingId: state.pathParameters['bookingId']!),
      ),
      GoRoute(
        path: RouteNames.publicEvents,
        builder: (context, state) => const PublicEventsPage(),
      ),
      GoRoute(
        path: '/free-events/:id',
        builder: (context, state) =>
            PublicEventPage(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/booking-guests/:bookingId',
        builder: (context, state) =>
            BookingGuestsPage(bookingId: state.pathParameters['bookingId']!),
      ),
      GoRoute(
        path: '/perk-code/:id',
        builder: (context, state) =>
            PerkCodePage(redemptionId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: RouteNames.itemBooking,
        redirect: (context, state) =>
            state.extra is CatalogItem ? null : RouteNames.search,
        builder: (context, state) =>
            ItemBookingPage(item: state.extra! as CatalogItem),
      ),
      GoRoute(
        path: RouteNames.foxer,
        redirect: (context, state) =>
            state.extra is CatalogItem ? null : RouteNames.search,
        builder: (context, state) => FoxerProfilePage(
          item: state.extra! as CatalogItem,
          reviewsOf: _venueReviews,
        ),
      ),
      GoRoute(
        path: RouteNames.match,
        redirect: (context, state) =>
            state.extra is CatalogItem ? null : RouteNames.search,
        builder: (context, state) =>
            MatchRequestPage(item: state.extra! as CatalogItem),
      ),
      // Match requests (mobile#534): the list, then one request.
      GoRoute(
        path: RouteNames.matchRequests,
        builder: (context, state) => MatchRequestsPage(
          initialTab: state.uri.queryParameters['tab'] == 'inbox'
              ? MatchRequestsTab.inbox
              : MatchRequestsTab.sent,
        ),
      ),
      GoRoute(
        path: RouteNames.matchRequestPattern,
        builder: (context, state) =>
            MatchRequestDetailPage(id: state.pathParameters['id'] ?? ''),
      ),
      // Search is a page pushed over whichever tab opened it, like the detail
      // pages below, so Back always returns to that tab.
      GoRoute(
        path: RouteNames.search,
        builder: (context, state) => SearchPage(
          // `providers` is gear and services together.
          initialKind: state.uri.queryParameters['kind'] == 'providers'
              ? CatalogKind.services
              : CatalogKind.fromParam(state.uri.queryParameters['kind']),
          initialCategory: state.uri.queryParameters['category'],
          initialCity: state.uri.queryParameters['city'],
          initialMinCapacity: int.tryParse(
            state.uri.queryParameters['capacity'] ?? '',
          ),
          initialDate: DateTime.tryParse(
            state.uri.queryParameters['date'] ?? '',
          ),
          autofocus: state.uri.queryParameters.isEmpty,
        ),
      ),
      GoRoute(
        path: RouteNames.venueDetail,
        redirect: (context, state) =>
            state.extra is CatalogItem ? null : RouteNames.search,
        builder: (context, state) => VenueDetailPage(
          item: state.extra! as CatalogItem,
          previewOnly: state.uri.queryParameters['preview'] == '1',
          // For an Event Foxer: apply to host here, or where that stands.
          hostActions: (id, name) =>
              VenueApplyStrip(venueId: id, venueName: name),
        ),
      ),
      GoRoute(
        path: RouteNames.eventDetail,
        redirect: (context, state) =>
            state.extra is CatalogItem ? null : RouteNames.search,
        builder: (context, state) =>
            EventDetailPage(item: state.extra! as CatalogItem),
      ),
      // By id, for a link, a notification or a restored back stack: the row is
      // loaded instead of being passed in.
      GoRoute(
        path: '${RouteNames.venueDetail}/:id',
        builder: (context, state) => OpenByIdPage(
          kind: CatalogKind.venues,
          id: state.pathParameters['id']!,
          builder: (item) => VenueDetailPage(
            item: item,
            hostActions: (id, name) =>
                VenueApplyStrip(venueId: id, venueName: name),
          ),
        ),
      ),
      GoRoute(
        path: '${RouteNames.eventDetail}/:id',
        builder: (context, state) => OpenByIdPage(
          kind: CatalogKind.events,
          id: state.pathParameters['id']!,
          builder: (item) => EventDetailPage(item: item),
        ),
      ),
      GoRoute(
        path: '${RouteNames.foxer}/:id',
        builder: (context, state) => OpenByIdPage(
          kind: CatalogKind.foxers,
          id: state.pathParameters['id']!,
          builder: (item) =>
              FoxerProfilePage(item: item, reviewsOf: _venueReviews),
        ),
      ),
      GoRoute(
        path: RouteNames.scheduledEventDetail,
        redirect: (context, state) =>
            state.extra is CatalogItem ? null : RouteNames.search,
        builder: (context, state) =>
            ScheduledEventDetailPage(item: state.extra! as CatalogItem),
      ),
      // One navigator per tab, kept alive side by side: switching tabs keeps
      // each tab's own stack, scroll position and typed text.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainLayout(navigationShell: navigationShell, popups: popups),
        branches: [
          StatefulShellBranch(
            observers: [ShellPopupObserver(popups)],
            routes: [
              GoRoute(
                path: RouteNames.home,
                builder: (context, state) => HomePage(
                  videoGrid: (feedTab, categoryLabel, search) => HomeVideoGrid(
                    feedTab: feedTab,
                    categoryLabel: categoryLabel,
                    search: search,
                    labelFor: (o) => occasionLabel(context.l10n, o),
                    onOpen: (post) => unawaited(
                      context.push(RouteNames.videosAt(post.id, tab: feedTab)),
                    ),
                    onOpenFoxer: (card) =>
                        unawaited(_openPin(context, card.toCatalogItem())),
                  ),
                ),
              ),
              GoRoute(
                path: RouteNames.notifications,
                builder: (context, state) => const NotificationsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [ShellPopupObserver(popups)],
            routes: [
              GoRoute(
                path: RouteNames.republic,
                builder: (context, state) => const RepublicPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [ShellPopupObserver(popups)],
            routes: [
              GoRoute(
                path: RouteNames.tickets,
                builder: (context, state) => TicketsPage(
                  initialSegment: state.uri.queryParameters['segment'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [ShellPopupObserver(popups)],
            routes: [
              GoRoute(
                path: RouteNames.messages,
                builder: (context, state) => const MessagesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [ShellPopupObserver(popups)],
            routes: [
              GoRoute(
                path: RouteNames.passport,
                // Your Passport is your profile as others see it, with a
                // locked Saved tab; your private tools are in its ☰ menu.
                builder: (context, state) => PassportPage(
                  bodyBuilder: (context, summary) => Consumer(
                    builder: (context, ref, _) {
                      final me = ref.watch(currentUserIdProvider);
                      if (me == null) return const SizedBox.shrink();
                      final l10n = context.l10n;
                      return CitizenProfileView(
                        userId: me,
                        initialTab: state.uri.queryParameters['tab'] == 'badges'
                            ? 2
                            : 0,
                        bottomPadding: FoxBottomNav.overlap,
                        activityBuilder: (context, profile) =>
                            ProfilePosts(authorId: profile.id),
                        overrides: summary == null
                            ? null
                            : CitizenOverrides(
                                stamps: summary.stamps.length,
                                badges: summary.badges
                                    .where((b) => b.earned)
                                    .length,
                              ),
                        extraTabs: [
                          CitizenExtraTab(
                            label: l10n.passportTabSaved,
                            locked: true,
                            builder: (_) => const PassportSavedTab(),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      // The Venue space: its own tabs and bottom bar.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => Consumer(
          // A count of requests waiting for a reply, on the Overview tab.
          builder: (context, ref, _) => SpaceLayout(
            navigationShell: navigationShell,
            tourSpace: NewFoxerSpace.venue,
            items: SpaceLayout.venueItems(
              context,
              partnersWaiting:
                  ref.watch(partnersWaitingProvider(PartnerSide.mayor)),
              waiting: ref.watch(venueRequestsProvider).maybeWhen(
                    data: (list) => list.where((r) => r.needsReply).length,
                    orElse: () => 0,
                  ),
            ),
          ),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceVenue,
                builder: (context, state) => const VenueOverviewPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceVenueVenues,
                builder: (context, state) => const VenuesPage(),
                routes: [
                  GoRoute(
                    path: ':venueId',
                    builder: (context, state) => VenueHubPage(
                      venueId: state.pathParameters['venueId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceVenueCalendar,
                builder: (context, state) => VenueCalendarPage(
                  venueId: state.uri.queryParameters['venue'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceVenueEarnings,
                builder: (context, state) => const EarningsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceVenueMore,
                builder: (context, state) => const VenueMorePage(),
                routes: [
                  GoRoute(
                    path: 'requests',
                    builder: (context, state) => const VenueRequestsPage(),
                  ),
                  GoRoute(
                    path: 'open-packages',
                    builder: (context, state) => const OpenPackagesPage(),
                  ),
                  GoRoute(
                    path: 'partners',
                    builder: (context, state) =>
                        const PartnersPage(side: PartnerSide.mayor),
                  ),
                  GoRoute(
                    path: 'promotions',
                    builder: (context, state) => const PromotionsPage(),
                  ),
                  GoRoute(
                    path: 'check-in',
                    builder: (context, state) => const CheckInPage(),
                  ),
                  GoRoute(
                    path: 'messages',
                    builder: (context, state) =>
                        const MessagesPage(showBack: true),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      // The Event space.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => Consumer(
          // A count of partnerships waiting for an answer, on the More tab.
          builder: (context, ref, _) => SpaceLayout(
            navigationShell: navigationShell,
            tourSpace: NewFoxerSpace.event,
            items: SpaceLayout.eventItems(
              context,
              partnersWaiting:
                  ref.watch(partnersWaitingProvider(PartnerSide.eventFoxer)),
            ),
          ),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceEvent,
                builder: (context, state) => const EventOverviewPage(),
                routes: [
                  GoRoute(
                    path: 'partners',
                    builder: (context, state) =>
                        const PartnersPage(side: PartnerSide.eventFoxer),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceEventList,
                builder: (context, state) => EventsPage(
                  initialGroup: state.uri.queryParameters['group'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceEventCalendar,
                builder: (context, state) => const EventCalendarPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceEventEarnings,
                builder: (context, state) => const EarningsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceEventMore,
                builder: (context, state) => const EventMorePage(),
                routes: [
                  GoRoute(
                    path: 'check-in',
                    builder: (context, state) => const CheckInPage(),
                  ),
                  GoRoute(
                    path: 'messages',
                    builder: (context, state) =>
                        const MessagesPage(showBack: true),
                  ),
                  GoRoute(
                    path: 'open-packages',
                    builder: (context, state) => const OpenPackagesPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      // The Organizer space: the teams they help run.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => Consumer(
          // A count of invitations waiting for an answer, on the Overview tab.
          builder: (context, ref, _) => SpaceLayout(
            navigationShell: navigationShell,
            items: SpaceLayout.organizerItems(
              context,
              invitations: ref.watch(myAppointmentsProvider).maybeWhen(
                    data: (list) => list
                        .where((a) => a.state == AppointmentState.invited)
                        .length,
                    orElse: () => 0,
                  ),
            ),
          ),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceOrganizer,
                builder: (context, state) => const OrganizerOverviewPage(),
                routes: [
                  GoRoute(
                    path: 'invitations',
                    builder: (context, state) =>
                        const OrganizerInvitationsPage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceOrganizerCalendar,
                builder: (context, state) => const EventCalendarPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceOrganizerCheckIn,
                builder: (context, state) => const CheckInPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceOrganizerMessages,
                builder: (context, state) => const MessagesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.spaceOrganizerMore,
                builder: (context, state) => const OrganizerMorePage(),
              ),
            ],
          ),
        ],
      ),
      // The Gear and Services spaces share their screens.
      for (final kind in ProviderKind.values) _providerShell(kind),
    ],
  );
});

/// A sign-in screen, swapped in without a page transition.
Page<void> _authPage(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);

/// The shell of a provider's space: Overview, Listings, Calendar, Earnings and
/// More, for what [kind] supplies.
StatefulShellRoute _providerShell(ProviderKind kind) {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) => Consumer(
      // A count of requests waiting for a reply, on the Overview tab.
      builder: (context, ref, _) => SpaceLayout(
        navigationShell: navigationShell,
        tourSpace: kind.isGear ? NewFoxerSpace.gear : NewFoxerSpace.services,
        items: SpaceLayout.providerItems(
          context,
          listings: listingsLabel(
            context.l10n,
            kind,
            roles: ref.watch(heldRolesProvider),
          ),
          waiting: ref.watch(supplyRequestsProvider(kind.request)).maybeWhen(
                data: (list) => list.where((r) => r.needsReply).length,
                orElse: () => 0,
              ),
        ),
      ),
    ),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: kind.root,
            builder: (context, state) => ProviderOverviewPage(kind: kind),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: kind.listings,
            builder: (context, state) => ProviderListingsPage(kind: kind),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: kind.calendar,
            builder: (context, state) => const EventCalendarPage(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: kind.earnings,
            builder: (context, state) => const EarningsPage(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: kind.more,
            builder: (context, state) => ProviderMorePage(kind: kind),
            routes: [
              GoRoute(
                path: 'requests',
                builder: (context, state) => VenueRequestsPage(provider: kind),
              ),
              GoRoute(
                path: 'bookings',
                builder: (context, state) =>
                    ReceivedItemBookingsPage(gear: kind.isGear),
              ),
              GoRoute(
                path: 'slots',
                builder: (context, state) => const OpenSlotsPage(),
              ),
              GoRoute(
                path: 'open-packages',
                builder: (context, state) => const OpenPackagesPage(),
              ),
              GoRoute(
                path: 'messages',
                builder: (context, state) => const MessagesPage(showBack: true),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// A venue's reviews, for the Reviews tab of a Foxer's profile.
Widget _venueReviews(String listingId) => ReviewsSection(listingId: listingId);

/// Opens a map pin's page: an event's, a venue's, or a Provider listing's
/// booking page.
Future<Object?> _openPin(BuildContext context, CatalogItem item) =>
    switch (item.kind) {
      CatalogKind.venues => context.push(RouteNames.venueDetail, extra: item),
      CatalogKind.gear ||
      CatalogKind.services =>
        context.push(RouteNames.itemBooking, extra: item),
      CatalogKind.foxers => context.push(RouteNames.foxer, extra: item),
      CatalogKind.events => context.push(RouteNames.eventDetail, extra: item),
    };
