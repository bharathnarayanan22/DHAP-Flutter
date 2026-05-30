import 'package:dhap_flutter_project/core/theme/app_theme.dart';
import 'package:dhap_flutter_project/data/db/couchbase_core_helper.dart';
import 'package:dhap_flutter_project/data/db/sessiondb_helper.dart';
import 'package:dhap_flutter_project/data/db/userdb_helper.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/features/auth/presentation/pages/auth_page.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_bloc.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_event.dart';
import 'package:dhap_flutter_project/features/common/presentation/pages/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CouchbaseCoreHelper().init();
  final sessionHelper = SessionDbHelper();
  final isLoggedIn = await sessionHelper.isLoggedIn();
  final userHelper = UserDbHelper();
  User? userDetails;
  if (isLoggedIn) {
    final userEmail = await sessionHelper.getUserEmail();
    userDetails = await userHelper.getUserByEmail(userEmail);
  }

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
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: "DHAP",
        theme: AppTheme.light(),
        home: SafeArea(
          child: isLoggedIn && userDetails != null
              ? DashboardPage(userDetails: userDetails!)
              : const AuthPage(),
        ),
      ),
    );
  }
}
