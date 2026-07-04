import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/role_selection_screen.dart';
import '../../features/auth/presentation/screens/customer_registration_screen.dart';
import '../../features/auth/presentation/screens/helper_registration_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/customer/presentation/screens/customer_home_screen.dart';
import '../../features/customer/presentation/screens/booking_tracker_screen.dart';
import '../../features/customer/presentation/screens/booking_history_screen.dart';
import '../../features/customer/presentation/screens/booking_step1_screen.dart';
import '../../features/customer/presentation/screens/booking_step2_screen.dart';
import '../../features/customer/presentation/screens/booking_step3_screen.dart';
import '../../features/customer/presentation/screens/booking_confirmation_screen.dart';
import '../../features/customer/presentation/screens/booking_review_screen.dart';
import '../../features/customer/presentation/screens/customer_profile_screen.dart';
import '../../features/customer/presentation/screens/payment_screen.dart';
import '../../features/customer/presentation/screens/category_listing_screen.dart';
import '../../features/helper/presentation/screens/helper_dashboard_screen.dart';
import '../../features/helper/presentation/screens/helper_profile_screen.dart';
import '../../features/helper/presentation/screens/active_job_screen.dart';
import '../../features/helper/presentation/screens/job_history_screen.dart';
import '../../features/helper/presentation/screens/available_jobs_screen.dart';
import '../../features/helper/presentation/screens/job_detail_screen.dart';
import '../providers/auth_provider.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final roleState = ref.watch(userRoleProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // While auth state is still loading, stay put
      if (authState.isLoading) return null;

      final isAuth = authState.value != null;
      final isLoggingIn = state.uri.path == '/login' || state.uri.path.startsWith('/auth');
      final isSplash = state.uri.path == '/';

      if (!isAuth) {
        if (isSplash || isLoggingIn) return null;
        return '/login';
      }

      // If authenticated and trying to log in/register or on splash, redirect to their role home
      if (isLoggingIn || isSplash) {
        // Wait for role to resolve before redirecting
        if (roleState.isLoading) return null;

        final role = roleState.value;
        if (role == 'customer') return '/customer/home';
        if (role == 'helper') return '/helper/dashboard';
        if (role == 'admin') return '/admin/dashboard';
        // No Firestore users doc yet (e.g. freshly created via Firebase Console).
        // Send to customer home so they can reach the seeder FAB and create their profile.
        return '/customer/home';
      }

      final role = roleState.value;
      if (state.uri.path.startsWith('/customer') && role != null && role != 'customer') return '/login';
      if (state.uri.path.startsWith('/helper') && role != null && role != 'helper') return '/login';
      if (state.uri.path.startsWith('/admin') && role != null && role != 'admin') return '/login';

      return null;
    },

    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/role-selection',
        name: 'roleSelection',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/auth/register/customer',
        name: 'customerRegister',
        builder: (context, state) => const CustomerRegistrationScreen(),
      ),
      GoRoute(
        path: '/auth/register/helper',
        name: 'helperRegister',
        builder: (context, state) => const HelperRegistrationScreen(),
      ),
      GoRoute(
        path: '/customer/home',
        name: 'customerHome',
        builder: (context, state) => const CustomerHomeScreen(),
      ),
      GoRoute(
        path: '/customer/book/:helperId/step1',
        name: 'bookingStep1',
        builder: (context, state) {
          final id = state.pathParameters['helperId'] ?? 'helper-default';
          return BookingStep1Screen(helperId: id);
        },
      ),
      GoRoute(
        path: '/customer/book/:helperId/step2',
        name: 'bookingStep2',
        builder: (context, state) {
          final id = state.pathParameters['helperId'] ?? 'helper-default';
          return BookingStep2Screen(helperId: id);
        },
      ),
      GoRoute(
        path: '/customer/book/:helperId/step3',
        name: 'bookingStep3',
        builder: (context, state) {
          final id = state.pathParameters['helperId'] ?? 'helper-default';
          return BookingStep3Screen(helperId: id);
        },
      ),
      GoRoute(
        path: '/customer/book/:bookingId/success',
        name: 'bookingSuccess',
        builder: (context, state) {
          final id = state.pathParameters['bookingId'] ?? 'bk-default';
          return BookingConfirmationScreen(bookingId: id);
        },
      ),
      GoRoute(
        path: '/customer/booking/:id',
        name: 'bookingTracker',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'bk-default';
          return BookingTrackerScreen(bookingId: id);
        },
      ),
      GoRoute(
        path: '/customer/booking/:id/review',
        name: 'bookingReview',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'bk-default';
          return BookingReviewScreen(bookingId: id);
        },
      ),
      GoRoute(
        path: '/customer/booking/:bookingId/pay',
        name: 'bookingPayment',
        builder: (context, state) {
          final id = state.pathParameters['bookingId'] ?? 'bk-default';
          return PaymentScreen(bookingId: id);
        },
      ),
      GoRoute(
        path: '/customer/category/:categoryName',
        name: 'categoryListing',
        builder: (context, state) {
          final name = state.pathParameters['categoryName'] ?? 'Cleaning';
          return CategoryListingScreen(categoryName: name);
        },
      ),
      GoRoute(
        path: '/customer/profile',
        name: 'customerProfile',
        builder: (context, state) => const CustomerProfileScreen(),
      ),
      GoRoute(
        path: '/customer/history',
        name: 'bookingHistory',
        builder: (context, state) => const BookingHistoryScreen(),
      ),
      GoRoute(
        path: '/helper/dashboard',
        name: 'helperDashboard',
        builder: (context, state) => const HelperDashboardScreen(),
      ),
      GoRoute(
        path: '/helper/profile/:id',
        name: 'helperProfile',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'helper-default';
          return HelperProfileScreen(helperId: id);
        },
      ),
      GoRoute(
        path: '/helper/jobs/available',
        name: 'availableJobs',
        builder: (context, state) => const AvailableJobsScreen(),
      ),
      GoRoute(
        path: '/helper/job/:id/detail',
        name: 'jobDetail',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'job-default';
          return JobDetailScreen(jobId: id);
        },
      ),
      GoRoute(
        path: '/helper/job/:id',
        name: 'activeJob',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'job-default';
          return ActiveJobScreen(jobId: id);
        },
      ),
      GoRoute(
        path: '/helper/history',
        name: 'jobHistory',
        builder: (context, state) => const JobHistoryScreen(),
      ),
    ],
  );
});
