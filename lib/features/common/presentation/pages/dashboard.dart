import 'dart:async';

import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/db/couchbase_core_helper.dart';
import 'package:dhap_flutter_project/data/sync/sync_service.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/data/remote/auth_api_service.dart';
import 'package:dhap_flutter_project/features/auth/presentation/pages/auth_page.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_bloc.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_event.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_state.dart';
import 'package:dhap_flutter_project/features/common/presentation/pages/profile_page.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/drawer_list.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/coordinator_dashboard.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/donor_dashboard.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/switch_button.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/volunteer_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'notification_page.dart';

class DashboardPage extends StatefulWidget {
  //final Map<String, dynamic> userDetails;
  final User userDetails;

  const DashboardPage({super.key, required this.userDetails});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with WidgetsBindingObserver {
  late User currentUser;
  StreamSubscription<String>? _syncErrorSub;
  // While logging out, ignore data-stream emissions so clearing the local DB
  // can't re-push the dashboard and hijack navigation to the login page.
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    currentUser = widget.userDetails;
    // Queued offline writes that the server permanently rejects surface here
    // as a non-blocking message.
    _syncErrorSub = SyncService().onSyncError.listen((message) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _syncErrorSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-pull from the server when the app returns to the foreground so data
    // changed externally (e.g. another client, an admin tool) shows up.
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<CommonBloc>().add(RefreshDataEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CommonBloc, CommonState>(
      listener: (context, state) {
        // Logout is in progress — don't let data churn re-push the dashboard.
        if (_loggingOut) return;
        if (state is SwitchRoleSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
          setState(() {
            currentUser = currentUser.copyWith(role: state.newRole);
          });
        } else if (state is CommonFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        final role = currentUser.role;

        return Scaffold(
            appBar: AppBar(
              title: Text("$role Dashboard"),
              foregroundColor: Colors.white,
              backgroundColor: AppColors.primary,
              actions: [
                IconButton(icon: const Icon(Icons.notifications), onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const NotificationsPage(),
                    ),
                  );
                }),
              ],
            ),
            drawer: Drawer(
              child: Column(
                children: [
                  InkWell(
                    onTap: () {
                      // Reuse the already-loaded dashboard bloc so the profile's
                      // Activity Summary shows counts instantly instead of
                      // spinning up a fresh CommonBloc and re-fetching.
                      final commonBloc = context.read<CommonBloc>();
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: commonBloc,
                            child: ProfilePage(user: currentUser),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.only(
                        top: 30.h,
                        bottom: 30.h,
                        left: 16.w,
                        right: 16.w,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30.r,
                            backgroundColor: Colors.grey[300],
                            child: Text(
                              (currentUser.name).isNotEmpty == true ? (currentUser.name).substring(0, 1).toUpperCase() : 'U',
                              style: TextStyle(
                                fontSize: 30.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  currentUser.name,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "Role: $role",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        RoleBasedDrawerItems(
                          role: role,
                          userDetails: currentUser,
                          onRefresh: () =>
                              context.read<CommonBloc>()
                                ..add(RefreshDataEvent()),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1.h),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text(
                      'Logout',
                      style: TextStyle(color: Colors.red),
                    ),
                    onTap: () async {
                      // Close the drawer first.
                      Navigator.of(context).pop();

                      // 1. Confirm.
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (dialogCtx) => AlertDialog(
                          title: const Text('Log out?'),
                          content: const Text(
                            "You'll be signed out and local data on this "
                            'device will be cleared.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(dialogCtx).pop(false),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () =>
                                  Navigator.of(dialogCtx).pop(true),
                              child: const Text('Log out'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed != true || !context.mounted) return;

                      // 2. Block the UI with a please-wait loader while we
                      //    clear. _loggingOut stops the data-stream listener
                      //    from re-pushing the dashboard mid-logout.
                      _loggingOut = true;
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => PopScope(
                          canPop: false,
                          child: AlertDialog(
                            content: Row(
                              children: [
                                const CircularProgressIndicator(),
                                SizedBox(width: 20.w),
                                const Expanded(child: Text('Please wait…')),
                              ],
                            ),
                          ),
                        ),
                      );

                      // 3. Best-effort server logout + wipe the local DB
                      //    (session + all cached data), even offline.
                      await AuthApiService().logout();
                      await CouchbaseCoreHelper().clearAllData();

                      // 4. To the login page (also removes the loader dialog).
                      if (!context.mounted) return;
                      Navigator.of(context, rootNavigator: true)
                          .pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const AuthPage()),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),

            floatingActionButton: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (role == 'Volunteer' || role == 'Donor')
                  BlocProvider.value(
                    value: context.read<CommonBloc>(),
                    child: SwitchButton(
                      userDetails: currentUser,
                      onSwitch: () async {
                        final newRole = currentUser.role == "Volunteer"
                            ? "Donor"
                            : "Volunteer";

                        context.read<CommonBloc>().add(
                          SwitchRoleSubmitted(
                            email: currentUser.email,
                            newRole: newRole,
                          ),
                        );
                      },
                    ),
                  ),

                SizedBox(height: 12.h),

                if (currentUser.role != 'Coordinator' && !currentUser.isCoordinator)
                  Container(
                    width: 125.w,
                    height: 40.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.accent],
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(20.r)),
                    ),
                    child: FloatingActionButton.extended(
                      heroTag: 'applyCoordinatorFab',
                      backgroundColor: Colors.transparent,
                      onPressed: () {
                        final TextEditingController msgController = TextEditingController();

                        showDialog(
                          context: context,
                          builder: (dialogCtx) => BlocProvider.value(
                            value: context.read<CommonBloc>(),
                            child: AlertDialog(
                              title: const Text('Apply for Coordinator Role'),
                              content: currentUser.isSubmitted == true
                                  ? Text(
                                'Your application has already been submitted and is under review.',
                                style: TextStyle(fontSize: 16.sp),
                              )
                                  : TextField(
                                controller: msgController,
                                decoration: const InputDecoration(
                                  labelText: 'Message',
                                  border: OutlineInputBorder(),
                                ),
                                maxLines: 3,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(dialogCtx).pop(),
                                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                                  child: const Text('Close'),
                                ),
                                if (currentUser.isSubmitted != true)
                                  ElevatedButton(
                                    onPressed: () {
                                      final message = msgController.text.trim();
                                      if (message.isNotEmpty) {
                                        context.read<CommonBloc>().add(
                                          BecomeCoSubmitted(
                                            email: currentUser.email,
                                            message: message,
                                          ),
                                        );
                                        Navigator.of(dialogCtx).pop();
                                        setState(() {
                                          currentUser = currentUser.copyWith(isSubmitted: true);
                                        });
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Submit'),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.how_to_reg, color: Colors.white),
                      label: const Text(
                        'Become Co',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),


            body: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 1000.w),
                child: switch (role) {
                  'Coordinator' => CoordinatorDashboard(
                    userDetails: currentUser,
                  ),
                  'Volunteer' => VolunteerDashboard(userDetails: currentUser),
                  'Donor' => DonorDashboard(userDetails: currentUser),
                  _ => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Welcome, ${currentUser.name}!',
                          style: TextStyle(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Text('Email: ${currentUser.email}'),
                        Text('Role: $role'),
                      ],
                    ),
                  ),
                },
              ),
            ),
          );
      },
    );
  }
}
