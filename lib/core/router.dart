import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:niscala/core/session/session_controller.dart';
import 'package:niscala/core/shell/account_screen.dart';
import 'package:niscala/core/shell/app_shell.dart';
import 'package:niscala/core/shell/fading_tab_stack.dart';
import 'package:niscala/core/widgets/loading_screen.dart';
import 'package:niscala/features/auth/data/welcome_store.dart';
import 'package:niscala/features/auth/ui/accept_invitation_screen.dart';
import 'package:niscala/features/auth/ui/activation_screen.dart';
import 'package:niscala/features/auth/ui/confirm_email_change_screen.dart';
import 'package:niscala/features/auth/ui/forgot_password_screen.dart';
import 'package:niscala/features/auth/ui/login_screen.dart';
import 'package:niscala/features/auth/ui/reset_password_screen.dart';
import 'package:niscala/features/auth/ui/register_owner_screen.dart';
import 'package:niscala/features/auth/ui/role_picker_screen.dart';
import 'package:niscala/features/auth/ui/welcome_screen.dart';
import 'package:niscala/features/account/ui/active_sessions_screen.dart';
import 'package:niscala/features/account/ui/add_password_screen.dart';
import 'package:niscala/features/account/ui/change_password_screen.dart';
import 'package:niscala/features/account/ui/delete_account_screen.dart';
import 'package:niscala/features/account/ui/link_google_screen.dart';
import 'package:niscala/features/auth/ui/verify_email_screen.dart';
import 'package:niscala/features/complaints/ui/complaint_form_screen.dart';
import 'package:niscala/features/complaints/ui/complaint_photo_screen.dart';
import 'package:niscala/features/complaints/ui/management_complaint_detail_screen.dart';
import 'package:niscala/features/complaints/ui/management_complaint_list_screen.dart';
import 'package:niscala/features/complaints/ui/tenant_complaint_detail_screen.dart';
import 'package:niscala/features/complaints/ui/tenant_complaint_list_screen.dart';
import 'package:niscala/features/dashboard/ui/occupancy_dashboard_screen.dart';
import 'package:niscala/features/home/ui/tenant_home_screen.dart';
import 'package:niscala/features/managers/ui/manager_detail_screen.dart';
import 'package:niscala/features/managers/ui/manager_form_screen.dart';
import 'package:niscala/features/managers/ui/manager_invitation_qr_screen.dart';
import 'package:niscala/features/managers/ui/manager_invitation_share_screen.dart';
import 'package:niscala/features/managers/ui/manager_list_screen.dart';
import 'package:niscala/features/notifications/ui/notification_detail_screen.dart';
import 'package:niscala/features/notifications/ui/notification_list_screen.dart';
import 'package:niscala/features/notifications/ui/notification_settings_screen.dart';
import 'package:niscala/features/properties/ui/property_detail_screen.dart';
import 'package:niscala/features/properties/ui/property_form_screen.dart';
import 'package:niscala/features/properties/ui/property_list_screen.dart';
import 'package:niscala/features/rent_bills/ui/cash_payment_screen.dart';
import 'package:niscala/features/rent_bills/ui/payment_overview_screen.dart';
import 'package:niscala/features/rent_bills/ui/installment_request_queue_screen.dart';
import 'package:niscala/features/rent_bills/ui/payment_pattern_screen.dart';
import 'package:niscala/features/rent_bills/ui/payment_verification_list_screen.dart';
import 'package:niscala/features/rent_bills/ui/receipt_view_screen.dart';
import 'package:niscala/features/rent_bills/ui/rent_bill_detail_screen.dart';
import 'package:niscala/features/rent_bills/ui/tenant_payment_history_screen.dart';
import 'package:niscala/features/rent_bills/ui/tenant_payments_screen.dart';
import 'package:niscala/features/rent_bills/ui/tenant_rent_bill_detail_screen.dart';
import 'package:niscala/features/rent_bills/ui/upload_receipt_screen.dart';
import 'package:niscala/features/rooms/ui/room_detail_screen.dart';
import 'package:niscala/features/rooms/ui/room_form_screen.dart';
import 'package:niscala/features/rooms/ui/room_list_screen.dart';
import 'package:niscala/features/subscription/ui/downgrade_screen.dart';
import 'package:niscala/features/subscription/ui/subscription_screen.dart';
import 'package:niscala/features/tenants/ui/invitation_qr_screen.dart';
import 'package:niscala/features/tenants/ui/invitation_share_screen.dart';
import 'package:niscala/features/tenants/ui/tenant_detail_screen.dart';
import 'package:niscala/features/tenants/ui/tenant_form_screen.dart';
import 'package:niscala/features/tenants/ui/tenant_list_screen.dart';
import 'package:niscala/features/user_accounts/ui/user_account_detail_screen.dart';
import 'package:niscala/features/user_accounts/ui/user_account_edit_screen.dart';
import 'package:niscala/features/user_accounts/ui/user_account_list_screen.dart';
import 'package:niscala_api/api.dart';

const _startup = '/';
const _loading = '/memuat';
const _signIn = '/masuk';
const _welcome = '/selamat-datang';
const _rolePicker = '/pilih-peran';
const _verifyEmail = '/verifikasi-email';
const _admin = '/admin';
const _managementHome = '/beranda';
const _tenantHome = '/penyewa/beranda';
const _propertyRoot = '/properti';
const _managementComplaints = '/keluhan';
const _tenantComplaints = '/penyewa/keluhan';
const _tenantPayments = '/penyewa/pembayaran';
const _managementPayments = '/pembayaran';
const _managementNotifications = '/akun/notifikasi';
const _tenantNotifications = '/penyewa/akun/notifikasi';
const _activationScreen = '/aktivasi';
const _resetScreen = '/atur-ulang-kata-sandi';
const _confirmEmailScreen = '/konfirmasi-email-baru';
const _managementAcceptScreen = '/akun/undangan';
const _subscriptionRoot = '/akun/langganan';
const _tenantAcceptScreen = '/penyewa/akun/undangan';

/// The navigator of the whole app. Sub-pages are shown on it, above the tab
/// shell, so they cover the bottom navigation bar. Tab roots stay in the shell.
final _rootNavigatorKey = GlobalKey<NavigatorState>();

const _signedOutRoutes = {
  _signIn,
  _welcome,
  _rolePicker,
  '/daftar',
  '/aktivasi',
  '/lupa-kata-sandi',
  '/atur-ulang-kata-sandi',
  '/konfirmasi-email-baru',
};
const _managementRoutes = {
  _managementHome,
  '/keluhan',
  '/akun',
  '/akun/perangkat',
  '/akun/kata-sandi',
  '/akun/tambah-kata-sandi',
  '/akun/hubungkan-google',
  '/akun/undangan',
  '/akun/hapus-akun',
};
const _tenantRoutes = {
  _tenantHome,
  '/penyewa/keluhan',
  '/penyewa/akun',
  '/penyewa/akun/perangkat',
  '/penyewa/akun/kata-sandi',
  '/penyewa/akun/tambah-kata-sandi',
  '/penyewa/akun/hubungkan-google',
  '/penyewa/akun/undangan',
  '/penyewa/akun/hapus-akun',
};

/// [root] itself or any location below it.
bool _isUnder(String location, String root) =>
    location == root || location.startsWith('$root/');

/// The manager screens of a property, `/properti/:id/pengelola` and below. Only
/// the Owner manages managers.
bool _isManagerScreen(String location) {
  final segments = location.split('/');
  return segments.length > 3 &&
      segments[1] == 'properti' &&
      segments[3] == 'pengelola';
}

/// Where [location] must be redirected for the session, or null to stay.
/// A null [location] means the router found no matching screen.
String? redirectFor(SessionState session, String? location) {
  switch (session) {
    case SessionLoading():
      return location == _loading ? null : _loading;
    case SignedOut():
      return _signedOutRoutes.contains(location) ? null : _signIn;
    case SignedIn(emailVerified: false):
      return location == _verifyEmail ? null : _verifyEmail;
    case SignedIn(:final role):
      if (location == null) return _homeOf(role);
      if (role == UserRole.tenant) {
        final allowed =
            _tenantRoutes.contains(location) ||
            _isUnder(location, _tenantComplaints) ||
            _isUnder(location, _tenantPayments) ||
            _isUnder(location, _tenantNotifications);
        return allowed ? null : _tenantHome;
      }
      if (role == UserRole.admin) {
        return _isUnder(location, _admin) ? null : _admin;
      }
      if (role == UserRole.manager && _isManagerScreen(location)) {
        return _managementHome;
      }
      if (_isUnder(location, _subscriptionRoot)) {
        return role == UserRole.owner ? null : _managementHome;
      }
      final allowed =
          _managementRoutes.contains(location) ||
          _isUnder(location, _managementPayments) ||
          _isUnder(location, _propertyRoot) ||
          _isUnder(location, _managementComplaints) ||
          _isUnder(location, _managementNotifications);
      return allowed ? null : _managementHome;
  }
}

/// Whether [uri] is a link from outside the app: an invitation link with a
/// token segment, a password reset link or an email change link.
bool isAppLink(Uri uri) {
  return switch (uri.pathSegments) {
    ['invitations', final token] => token.isNotEmpty,
    ['password-reset'] || ['email-change'] => true,
    _ => false,
  };
}

/// Where a link must be redirected for the session, or null to stay on the
/// loading screen while the session loads. Only links of [isAppLink] are
/// expected here.
String? redirectForLink(SessionState session, Uri uri) {
  final segments = uri.pathSegments;
  final isInvitation = segments.first == 'invitations';
  final token = isInvitation ? segments[1] : uri.queryParameters['token'];
  return switch (session) {
    SessionLoading() => null,
    SignedOut() => _signedOutLink(segments.first, token),
    SignedIn(emailVerified: false) => _verifyEmail,
    SignedIn(:final role) when isInvitation => _invitationAcceptance(
      role,
      segments[1],
    ),
    SignedIn(:final role) => _homeOf(role),
  };
}

String _signedOutLink(String kind, String? token) => switch (kind) {
  'invitations' => _location(_activationScreen, token),
  'password-reset' => _location(_resetScreen, token),
  _ => _location(_confirmEmailScreen, token),
};

/// The Terima Undangan screen of a signed in user for an invitation link. Owners
/// and admins have no such screen, so they go to their home.
String _invitationAcceptance(UserRole role, String token) => switch (role) {
  UserRole.tenant => _location(_tenantAcceptScreen, token),
  UserRole.manager => _location(_managementAcceptScreen, token),
  _ => _homeOf(role),
};

String _homeOf(UserRole role) => switch (role) {
  UserRole.tenant => _tenantHome,
  UserRole.admin => _admin,
  _ => _managementHome,
};

/// [path] with [token] in its query. Without a token it is the bare path, so
/// the screen shows its paste step.
String _location(String path, String? token) => Uri(
  path: path,
  queryParameters: token == null || token.isEmpty ? null : {'token': token},
).toString();

/// Cross-fades the tabs of a shell when the tab changes.
Widget _fadingTabs(
  BuildContext context,
  StatefulNavigationShell navigationShell,
  List<Widget> children,
) => FadingTabStack(index: navigationShell.currentIndex, children: children);

GoRoute _screen(String path, Widget screen) =>
    GoRoute(path: path, builder: (context, state) => screen);

/// A link path. It only shows the loading screen: [redirectForLink] moves the
/// user on once the session is known.
GoRoute _linkRoute(String path) =>
    GoRoute(path: path, builder: (context, state) => const LoadingScreen());

/// A sub-page of a tab root. It is shown on the root navigator, so it covers
/// the shell and its bottom navigation bar. As a [MaterialPage] it takes the
/// page transition of the theme, so it slides in and out.
GoRoute _subPage({
  required String path,
  required Widget Function(BuildContext, GoRouterState) builder,
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  parentNavigatorKey: _rootNavigatorKey,
  pageBuilder: (context, state) =>
      MaterialPage<void>(key: state.pageKey, child: builder(context, state)),
  routes: routes,
);

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, state) => screen)],
);

NavigationDestination _tab(String label, IconData icon) =>
    NavigationDestination(icon: Icon(icon), label: label);

/// A tab whose list screen has child routes. The children sit under the list,
/// so the tab stays selected and Kembali returns to the list.
StatefulShellBranch _nestedBranch(
  String path,
  Widget screen,
  List<RouteBase> routes,
) => StatefulShellBranch(
  routes: [
    GoRoute(path: path, builder: (context, state) => screen, routes: routes),
  ],
);

/// The Owner's subscription page and its downgrade page, sub-pages of the Akun
/// tab. The downgrade page takes its plan from the `paket` query. A query that
/// names no plan a downgrade can go to shows the subscription page instead.
List<RouteBase> _subscriptionRoutes() => [
  _subPage(
    path: 'langganan',
    builder: (context, state) => const SubscriptionScreen(),
    routes: [
      _subPage(
        path: 'turunkan',
        builder: (context, state) {
          final plan = downgradePlanOf(state.uri.queryParameters['paket']);
          return plan == null
              ? const SubscriptionScreen()
              : DowngradeScreen(planCode: plan);
        },
      ),
    ],
  ),
];

/// The Akun tab of a role and its sub-pages. The tab reads the notice that a
/// sub-page passes with `extra`, such as the result of a password change.
StatefulShellBranch _accountBranch(
  String path, {
  bool showLease = false,
  bool showSubscription = false,
}) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      builder: (context, state) =>
          AccountScreen(showLease: showLease, notice: state.extra as String?),
      routes: [
        if (showSubscription) ..._subscriptionRoutes(),
        _subPage(
          path: 'perangkat',
          builder: (context, state) => const ActiveSessionsScreen(),
        ),
        _subPage(
          path: 'kata-sandi',
          builder: (context, state) => const ChangePasswordScreen(),
        ),
        _subPage(
          path: 'tambah-kata-sandi',
          builder: (context, state) => const AddPasswordScreen(),
        ),
        _subPage(
          path: 'hubungkan-google',
          builder: (context, state) => const LinkGoogleScreen(),
        ),
        _subPage(
          path: 'undangan',
          builder: (context, state) =>
              AcceptInvitationScreen(
              key: ValueKey(state.uri.queryParameters['token']),
              token: state.uri.queryParameters['token'],
            ),
        ),
        _subPage(
          path: 'hapus-akun',
          builder: (context, state) => const DeleteAccountScreen(),
        ),
        _subPage(
          path: 'notifikasi',
          builder: (context, state) => const NotificationListScreen(),
          routes: [
            // The settings route comes before `:notificationId`, so that
            // `pengaturan` is not read as a notification id.
            _subPage(
              path: 'pengaturan',
              builder: (context, state) => const NotificationSettingsScreen(),
            ),
            _subPage(
              path: ':notificationId',
              builder: (context, state) => NotificationDetailScreen(
                notificationId: state.pathParameters['notificationId']!,
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// The rooms of a property: the list, the add form, and one room with its edit
/// form. The add route comes before `:roomId` so it is not read as a room id.
List<RouteBase> _roomRoutes() => [
  _subPage(
    path: 'kamar',
    builder: (context, state) =>
        RoomListScreen(propertyId: state.pathParameters['propertyId']!),
    routes: [
      _subPage(
        path: 'tambah',
        builder: (context, state) =>
            RoomFormScreen(propertyId: state.pathParameters['propertyId']!),
      ),
      _subPage(
        path: ':roomId',
        builder: (context, state) => RoomDetailScreen(
          propertyId: state.pathParameters['propertyId']!,
          roomId: state.pathParameters['roomId']!,
        ),
        routes: [
          _subPage(
            path: 'ubah',
            builder: (context, state) => RoomFormScreen(
              propertyId: state.pathParameters['propertyId']!,
              roomId: state.pathParameters['roomId'],
            ),
          ),
        ],
      ),
    ],
  ),
];

/// The tenants of a property: the list, the add form, one tenant with its edit
/// form, and the invitation screens of that tenant. The add route comes before
/// `:tenantId`, as for rooms.
List<RouteBase> _tenantScreenRoutes() => [
  _subPage(
    path: 'penyewa',
    builder: (context, state) =>
        TenantListScreen(propertyId: state.pathParameters['propertyId']!),
    routes: [
      _subPage(
        path: 'tambah',
        builder: (context, state) => TenantFormScreen(
          propertyId: state.pathParameters['propertyId']!,
          preselectedRoomId: state.uri.queryParameters['kamar'],
        ),
      ),
      _subPage(
        path: ':tenantId',
        builder: (context, state) => TenantDetailScreen(
          propertyId: state.pathParameters['propertyId']!,
          tenantId: state.pathParameters['tenantId']!,
        ),
        routes: [
          _subPage(
            path: 'ubah',
            builder: (context, state) => TenantFormScreen(
              propertyId: state.pathParameters['propertyId']!,
              tenantId: state.pathParameters['tenantId'],
            ),
          ),
          _subPage(
            path: 'undangan',
            builder: (context, state) => InvitationShareScreen(
              propertyId: state.pathParameters['propertyId']!,
              tenantId: state.pathParameters['tenantId']!,
              isNew: state.uri.queryParameters['baru'] == '1',
            ),
            routes: [
              _subPage(
                path: 'qr',
                builder: (context, state) => InvitationQrScreen(
                  propertyId: state.pathParameters['propertyId']!,
                  tenantId: state.pathParameters['tenantId']!,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  ),
];

/// The managers of a property (Owner only): the add form, the list, and one
/// manager with its edit form and invitation screens.
///
/// The add form is not nested under the list, so opening it does not load the
/// list; its Kembali goes back to the list explicitly. It comes first, so that
/// `pengelola/tambah` is not read as a manager id.
List<RouteBase> _managerScreenRoutes() => [
  _subPage(
    path: 'pengelola/tambah',
    builder: (context, state) =>
        ManagerFormScreen(propertyId: state.pathParameters['propertyId']!),
  ),
  _subPage(
    path: 'pengelola',
    builder: (context, state) =>
        ManagerListScreen(propertyId: state.pathParameters['propertyId']!),
    routes: [
      _subPage(
        path: ':managerId',
        builder: (context, state) => ManagerDetailScreen(
          propertyId: state.pathParameters['propertyId']!,
          managerId: state.pathParameters['managerId']!,
        ),
        routes: [
          _subPage(
            path: 'ubah',
            builder: (context, state) => ManagerFormScreen(
              propertyId: state.pathParameters['propertyId']!,
              managerId: state.pathParameters['managerId'],
            ),
          ),
          _subPage(
            path: 'undangan',
            builder: (context, state) => ManagerInvitationShareScreen(
              propertyId: state.pathParameters['propertyId']!,
              managerId: state.pathParameters['managerId']!,
              isNew: state.uri.queryParameters['baru'] == '1',
            ),
            routes: [
              _subPage(
                path: 'qr',
                builder: (context, state) => ManagerInvitationQrScreen(
                  propertyId: state.pathParameters['propertyId']!,
                  managerId: state.pathParameters['managerId']!,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  ),
];

/// The Properti tab. The list is the tab root; the add form, the detail and the
/// room, tenant and manager routes of a property are sub-pages shown above the
/// shell.
StatefulShellBranch _propertiesBranch() => StatefulShellBranch(
  routes: [
    GoRoute(
      path: _propertyRoot,
      builder: (context, state) => const PropertyListScreen(),
      routes: [
        _subPage(
          path: 'tambah',
          builder: (context, state) => const PropertyFormScreen(),
        ),
        _subPage(
          path: ':propertyId',
          builder: (context, state) => PropertyDetailScreen(
            propertyId: state.pathParameters['propertyId']!,
          ),
          routes: [
            _subPage(
              path: 'ubah',
              builder: (context, state) => PropertyFormScreen(
                propertyId: state.pathParameters['propertyId'],
              ),
            ),
            ..._roomRoutes(),
            ..._tenantScreenRoutes(),
            ..._managerScreenRoutes(),
          ],
        ),
      ],
    ),
  ],
);

final routerProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<SessionState>(
    ref.read(sessionControllerProvider),
  );
  ref.listen(sessionControllerProvider, (_, next) => session.value = next);
  ref.onDispose(session.dispose);

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: _startup,
    refreshListenable: session,
    redirect: (context, state) {
      final currentSession = session.value;
      if (isAppLink(state.uri)) {
        return redirectForLink(currentSession, state.uri);
      }
      final location = state.error == null ? state.uri.path : null;
      if (location == _startup) {
        // Other loading routes can also be reached during an auth flow.
        switch (currentSession) {
          case SessionLoading():
            return null;
          case SignedOut(accountDeleted: false):
            return hasCompletedWelcome().then(
              (completed) => completed ? _rolePicker : _welcome,
            );
          default:
            break;
        }
      }
      return redirectFor(currentSession, location);
    },
    routes: [
      _screen(_startup, const LoadingScreen()),
      GoRoute(
        path: _loading,
        builder: (context, state) => const LoadingScreen(),
      ),
      // A link is redirected once the session is known; until then it shows
      // the loading screen.
      _linkRoute('/invitations/:token'),
      _linkRoute('/password-reset'),
      _linkRoute('/email-change'),
      _screen(_welcome, const WelcomeScreen()),
      _screen(_rolePicker, const RolePickerScreen()),
      GoRoute(
        path: _signIn,
        builder: (context, state) => LoginScreen(
          roleLabel: switch (state.extra) {
            SignInRole role => role.label,
            _ => null,
          },
        ),
      ),
      _screen('/daftar', const RegisterOwnerScreen()),
      GoRoute(
        path: _activationScreen,
        builder: (context, state) => ActivationScreen(
          key: ValueKey(state.uri.queryParameters['token']),
          token: state.uri.queryParameters['token'],
        ),
      ),
      _screen('/lupa-kata-sandi', const ForgotPasswordScreen()),
      GoRoute(
        path: _resetScreen,
        builder: (context, state) =>
            ResetPasswordScreen(
              key: ValueKey(state.uri.queryParameters['token']),
              token: state.uri.queryParameters['token'],
            ),
      ),
      GoRoute(
        path: _confirmEmailScreen,
        builder: (context, state) =>
            ConfirmEmailChangeScreen(
              key: ValueKey(state.uri.queryParameters['token']),
              token: state.uri.queryParameters['token'],
            ),
      ),
      _screen(_verifyEmail, const VerifyEmailScreen()),
      GoRoute(
        path: _admin,
        builder: (context, state) => const UserAccountListScreen(),
        routes: [
          _subPage(
            path: ':accountId',
            builder: (context, state) => UserAccountDetailScreen(
              accountId: state.pathParameters['accountId']!,
            ),
            routes: [
              _subPage(
                path: 'ubah',
                builder: (context, state) => UserAccountEditScreen(
                  accountId: state.pathParameters['accountId']!,
                ),
              ),
            ],
          ),
        ],
      ),
      StatefulShellRoute(
        builder: (context, state, shell) => AppShell(
          navigationShell: shell,
          destinations: [
            _tab('Beranda', Icons.home_outlined),
            _tab('Keluhan', Icons.build_outlined),
            _tab('Pembayaran', Icons.credit_card_outlined),
            _tab('Properti', Icons.apartment_outlined),
            _tab('Akun', Icons.person_outline),
          ],
        ),
        navigatorContainerBuilder: _fadingTabs,
        branches: [
          _branch(_managementHome, const OccupancyDashboardScreen()),
          _nestedBranch(
            _managementComplaints,
            const ManagementComplaintListScreen(),
            [
              _subPage(
                path: ':complaintId',
                builder: (context, state) => ManagementComplaintDetailScreen(
                  complaintId: state.pathParameters['complaintId']!,
                ),
                routes: [
                  _subPage(
                    path: 'foto',
                    builder: (context, state) => ComplaintPhotoScreen(
                      complaintId: state.pathParameters['complaintId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          _nestedBranch(_managementPayments, const PaymentOverviewScreen(), [
            _subPage(
              path: 'cicilan',
              builder: (context, state) =>
                  const InstallmentRequestQueueScreen(),
            ),
            _subPage(
              path: 'verifikasi',
              builder: (context, state) => PaymentVerificationListScreen(
                propertyId: state.uri.queryParameters['properti'],
              ),
            ),
            _subPage(
              path: 'tunai',
              builder: (context, state) => CashPaymentScreen(
                propertyId: state.uri.queryParameters['properti'],
                billId: state.uri.queryParameters['tagihan'],
              ),
            ),
            _subPage(
              path: 'risiko',
              builder: (context, state) => PaymentPatternScreen(
                propertyId: state.uri.queryParameters['properti'],
              ),
            ),
            _subPage(
              path: 'penyewa/:tenantId',
              builder: (context, state) => TenantPaymentHistoryScreen(
                tenantId: state.pathParameters['tenantId']!,
                propertyId: state.uri.queryParameters['properti'],
              ),
            ),
            _subPage(
              path: 'tagihan/:rentBillId',
              builder: (context, state) => RentBillDetailScreen(
                billId: state.pathParameters['rentBillId']!,
                showInstallments: state.uri.queryParameters['cicilan'] == '1',
              ),
            ),
          ]),
          _propertiesBranch(),
          _accountBranch('/akun', showSubscription: true),
        ],
      ),
      StatefulShellRoute(
        builder: (context, state, shell) => AppShell(
          navigationShell: shell,
          destinations: [
            _tab('Beranda', Icons.home_outlined),
            _tab('Keluhan', Icons.build_outlined),
            _tab('Pembayaran', Icons.credit_card_outlined),
            _tab('Akun', Icons.person_outline),
          ],
        ),
        navigatorContainerBuilder: _fadingTabs,
        branches: [
          _branch(_tenantHome, const TenantHomeScreen()),
          _nestedBranch(_tenantComplaints, const TenantComplaintListScreen(), [
            // The form route comes before `:complaintId`, as for rooms.
            _subPage(
              path: 'baru',
              builder: (context, state) => const ComplaintFormScreen(),
            ),
            _subPage(
              path: ':complaintId',
              builder: (context, state) => TenantComplaintDetailScreen(
                complaintId: state.pathParameters['complaintId']!,
                submitted: state.uri.queryParameters['terkirim'] == '1',
                photoNotUploaded: state.uri.queryParameters['fotoGagal'] == '1',
              ),
              routes: [
                _subPage(
                  path: 'foto',
                  builder: (context, state) => ComplaintPhotoScreen(
                    complaintId: state.pathParameters['complaintId']!,
                  ),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: _tenantPayments,
                builder: (context, state) => TenantPaymentsScreen(
                  history: state.uri.queryParameters['tab'] == 'riwayat',
                ),
                routes: [
                  _subPage(
                    path: 'tagihan/:id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return TenantRentBillDetailScreen(
                        key: ValueKey(id),
                        billId: id,
                        showInstallments:
                            state.uri.queryParameters['cicilan'] == '1',
                      );
                    },
                  ),
                  _subPage(
                    path: 'unggah/:id',
                    builder: (context, state) => UploadReceiptScreen(
                      billId: state.pathParameters['id']!,
                    ),
                  ),
                  _subPage(
                    path: 'bukti/:id',
                    builder: (context, state) =>
                        ReceiptViewScreen(billId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          _accountBranch('/penyewa/akun', showLease: true),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
