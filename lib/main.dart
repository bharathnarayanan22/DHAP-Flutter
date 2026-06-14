import 'package:dhap_flutter_project/core/theme/app_theme.dart';
import 'package:dhap_flutter_project/data/db/couchbase_core_helper.dart';
import 'package:dhap_flutter_project/data/db/sessiondb_helper.dart';
import 'package:dhap_flutter_project/data/db/userdb_helper.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/data/remote/authenticated_client.dart';
import 'package:dhap_flutter_project/data/sync/sync_service.dart';
import 'package:dhap_flutter_project/features/auth/presentation/pages/auth_page.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_bloc.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_event.dart';
import 'package:dhap_flutter_project/features/common/presentation/pages/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

/// Global navigator so the auth layer can route to the login page when a
/// token refresh fails (no BuildContext available there).
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Don't fetch fonts over the network at runtime — offline that throws an
  // unhandled exception (Failed host lookup: fonts.gstatic.com). google_fonts
  // still uses a previously-downloaded (device-cached) or bundled Poppins;
  // otherwise it falls back to the system font instead of crashing.
  GoogleFonts.config.allowRuntimeFetching = false;
  await CouchbaseCoreHelper().init();
  final sessionHelper = SessionDbHelper();
  final isLoggedIn = await sessionHelper.isLoggedIn();
  final userHelper = UserDbHelper();
  User? userDetails;
  if (isLoggedIn) {
    final userEmail = await sessionHelper.getUserEmail();
    userDetails = await userHelper.getUserByEmail(userEmail);
    if (userDetails != null) {
      // Restore the dashboard the user was actively viewing (e.g. a coordinator
      // who chose the Participant view). Falls back to the stored role for
      // sessions saved before this field existed.
      final activeRole = await sessionHelper.getUserRole();
      if (activeRole.isNotEmpty) {
        userDetails = userDetails.copyWith(role: activeRole);
      }
    }
  }

  // Drain queued offline writes now and on every reconnect.
  SyncService().start();

  // Session expired and refresh failed -> back to the login page.
  AuthenticatedClient().onAuthFailure.listen((_) {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const AuthPage()),
      (route) => false,
    );
  });

  runApp(MyApp(isLoggedIn: isLoggedIn, userDetails: userDetails));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final User? userDetails;

  const MyApp({super.key, required this.isLoggedIn, required this.userDetails});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Provide CommonBloc at the top level
        BlocProvider<CommonBloc>(
          create: (context) => CommonBloc()..add(FetchDataEvent()),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812), // iPhone X baseline
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: "DHAP",
          navigatorKey: navigatorKey,
          theme: AppTheme.light(),
          home: isLoggedIn && userDetails != null
              ? DashboardPage(userDetails: userDetails!)
              : const AuthPage(),
        ),
      ),
    );
  }
}
