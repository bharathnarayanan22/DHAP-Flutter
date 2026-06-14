import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_bloc.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_event.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_state.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/built_metric_card.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/dashboard_cards.dart';
import 'package:dhap_flutter_project/features/donor/bloc/donor_bloc.dart';
import 'package:dhap_flutter_project/features/donor/presentation/pages/donate_resources.dart';
import 'package:dhap_flutter_project/features/donor/presentation/pages/view_resource_requests_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;
const Color successColor = AppColors.success;

class DonorDashboard extends StatefulWidget {
  final User userDetails;

  const DonorDashboard({super.key, required this.userDetails});

  @override
  State<DonorDashboard> createState() => _DonorDashboardState();
}

class _DonorDashboardState extends State<DonorDashboard> {
  late User _userDetails;

  @override
  void initState() {
    super.initState();
    _userDetails = widget.userDetails;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CommonBloc()..add(FetchDataEvent()),
      child: BlocBuilder<CommonBloc, CommonState>(
        builder: (context, state) {
          if (state is CommonLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is FetchDataSuccess) {
            // Pending-requests count comes from the dashboard stats (no full
            // request list is downloaded here anymore); fall back to cached
            // requests only until the first stats load.
            final stats = state.stats;
            final requests = stats != null
                ? stats.requests.pending
                : state.requests.where((r) => r.status == 'Pending').length;

            // The server links donations by Resource.donorId (it has no
            // user.resourceIds field), so count the donor's own resources from
            // state.resources rather than the fragile in-memory resourceIds
            // mirror. This updates immediately: a new donation is saved locally
            // and the live watch on resources re-emits FetchDataSuccess.
            var myUserId = _userDetails.id;
            for (final u in state.users) {
              if (u.email == _userDetails.email) {
                myUserId = u.id;
                break;
              }
            }
            final resources =
                state.resources.where((r) => r.donorId == myUserId).length;

            final dashboardBloc = context.read<CommonBloc>();
            return RefreshIndicator(
              onRefresh: () async {
                dashboardBloc.add(RefreshDataEvent());
                await dashboardBloc.stream
                    .firstWhere((s) => s is FetchDataSuccess || s is CommonFailure)
                    .timeout(const Duration(seconds: 5), onTimeout: () => state);
              },
              child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(16.0.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.waving_hand,
                          color: primaryColor, size: 24.r),
                      SizedBox(width: 8.w),
                      Text(
                        'Welcome, ${_userDetails.name}!',
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.45,
                        child: MetricCard(
                          title: 'Resource Requests',
                          value: requests,
                          icon: Icons.pending_actions,
                          color: accentColor,
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.45,
                        child: MetricCard(
                          title: 'Resource Donated',
                          value: resources,
                          icon: Icons.volunteer_activism,
                          color: successColor,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  const Divider(color: Colors.grey),
                  SizedBox(height: 15.h),
                  Row(
                    children: [
                      const Icon(Icons.flash_on),
                      SizedBox(width: 6.w),
                      Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),

                  DashboardCard(
                    icon: Icons.campaign,
                    title: 'Resource Requests',
                    imageAsset: 'images/r1.svg',
                    description:
                    'View current resource needs and respond to communities in need.',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BlocProvider(
                            create: (context) => DonorBloc(),
                            child:
                            ViewResourceRequestsPage(userDetails: _userDetails),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 12.h),
                  DashboardCard(
                    icon: Icons.inventory,
                    title: 'Donate Resources',
                    imageAsset: 'images/r3.svg',
                    description:
                    'Offer food, clothing, medicine, or other essentials to support relief efforts.',
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BlocProvider(
                            create: (context) => DonorBloc(),
                            child:
                            DonateResourcesPage(userDetails: _userDetails),
                          ),
                        ),
                      );
                      if (result is User) {
                        setState(() {
                          _userDetails = result;
                        });
                      }
                      if (!context.mounted) return;
                      // Always refresh on return — the user may have donated
                      // and then backed out manually (result not a User), so
                      // gating the refresh on the popped result misses it.
                      context.read<CommonBloc>().add(RefreshDataEvent());
                    },
                  ),
                  // const SizedBox(height: 12),
                  // DashboardCard(
                  //   icon: Icons.handshake,
                  //   title: 'My Contributions',
                  //   imageAsset: 'images/r4.svg',
                  //   description:
                  //   'Review your past donations and see the difference you’ve made.',
                  //   onTap: () => Navigator.push(
                  //     context,
                  //     MaterialPageRoute(
                  //       builder: (context) => MyContributionsPage(),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
            );
          } else if (state is CommonFailure) {
            return Center(child: Text("Error: ${state.error}"));
          }
          return const SizedBox();
        },
      ),
    );
  }
}

