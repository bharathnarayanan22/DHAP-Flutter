import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/features/common/presentation/pages/profile_page.dart';
import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_bloc.dart';
import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_event.dart';
import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;
const Color successColor = AppColors.success;
const Color rejectColor = Colors.redAccent;
const List<String> statusFilters = ['All', 'Pending', 'Accepted', 'Rejected'];

class CoordinatorApplicationsPage extends StatefulWidget {
  const CoordinatorApplicationsPage({super.key});

  @override
  State<CoordinatorApplicationsPage> createState() =>
      _CoordinatorApplicationsPageState();
}

class _CoordinatorApplicationsPageState
    extends State<CoordinatorApplicationsPage> {
  String _selectedStatus = 'All';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CoordinatorBloc>().add(FetchApplicationsWithUsers());
    });
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() => setState(() {});

  List<Map<String, dynamic>> _filterApplications(
    List applications,
    List<User> users,
  ) {
    final searchTerm = _searchController.text.toLowerCase();
    List<Map<String, dynamic>> filtered = [];

    for (var app in applications) {
      User? user;
      for (final u in users) {
        if (u.email == app.email) {
          user = u;
          break;
        }
      }
      // Skip applications whose applicant no longer has a matching user doc,
      // rather than throwing and crashing the whole list.
      if (user == null) continue;
      final matchesStatus =
          _selectedStatus == 'All' ||
          app.status.toLowerCase() == _selectedStatus.toLowerCase();
      final matchesSearch =
          searchTerm.isEmpty || (user.name.toLowerCase().contains(searchTerm));
      if (matchesStatus && matchesSearch) {
        filtered.add({'app': app, 'user': user});
      }
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.assignment_ind, color: Colors.white, size: 24.r),
            SizedBox(width: 8.w),
            const Text("Applications", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[100],
      body: BlocBuilder<CoordinatorBloc, CoordinatorState>(
        builder: (context, state) {
          if (state is CoordinatorLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is FetchApplicationWithUserSuccess) {
            final filteredApps = _filterApplications(
              state.applications,
              state.users,
            );

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search by name...',
                            prefixIcon: const Icon(
                              Icons.search,
                              color: primaryColor,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.r),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 0,
                              horizontal: 10.w,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedStatus,
                            icon: const Icon(
                              Icons.filter_list,
                              color: primaryColor,
                            ),
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                setState(() {
                                  _selectedStatus = newValue;
                                });
                              }
                            },
                            items: statusFilters
                                .map(
                                  (value) => DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: filteredApps.isEmpty
                      ? const Center(child: Text('No applications found.'))
                      : ListView.builder(
                          padding: EdgeInsets.all(16.r),
                          itemCount: filteredApps.length,
                          itemBuilder: (context, index) {
                            final app = filteredApps[index]['app'];
                            final user = filteredApps[index]['user'];

                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              margin: EdgeInsets.only(bottom: 16.h),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(16.r),
                                    decoration: BoxDecoration(
                                      color: primaryColor,
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(16.r),
                                        topRight: Radius.circular(16.r),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 24.r,
                                          backgroundColor: accentColor,
                                          child: Text(
                                            user.name.isNotEmpty
                                                ? user.name[0].toUpperCase()
                                                : '?',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 20.sp,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 16.w),
                                        Expanded(
                                          child: Text(
                                            user.name,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18.sp,
                                            ),
                                          ),
                                        ),
                                        ElevatedButton.icon(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    ProfilePage(user: user),
                                              ),
                                            );
                                          },
                                          icon: Icon(
                                            Icons.remove_red_eye,
                                            color: primaryColor,
                                            size: 20.r,
                                          ),
                                          label: const Text(
                                            'View Profile',
                                            style: TextStyle(
                                              color: primaryColor,
                                              fontWeight: FontWeight.bold,
                                              // fontSize: 18,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  Container(
                                    padding: EdgeInsets.all(16.r),
                                    color: Colors.white,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          app.message,
                                          style: TextStyle(
                                            color: primaryColor,
                                            fontSize: 15.sp,
                                          ),
                                        ),
                                        SizedBox(height: 12.h),
                                        app.status.toLowerCase() == 'pending'
                                            ? Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  ElevatedButton.icon(
                                                    onPressed: () {
                                                      context
                                                          .read<
                                                            CoordinatorBloc
                                                          >()
                                                          .add(
                                                            AcceptApplication(
                                                              app.id,
                                                            ),
                                                          );
                                                    },
                                                    icon: const Icon(
                                                      Icons.check,
                                                      color: Colors.white,
                                                    ),
                                                    label: const Text("Accept"),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                          successColor,
                                                      foregroundColor:
                                                          Colors.white,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12.r,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 8.w),
                                                  ElevatedButton.icon(
                                                    onPressed: () {
                                                      context
                                                          .read<
                                                            CoordinatorBloc
                                                          >()
                                                          .add(
                                                            RejectApplication(
                                                              app.id,
                                                            ),
                                                          );
                                                    },
                                                    icon: const Icon(
                                                      Icons.close,
                                                      color: Colors.white,
                                                    ),
                                                    label: const Text("Reject"),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                          rejectColor,
                                                      foregroundColor:
                                                          Colors.white,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12.r,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          vertical: 6.h,
                                                          horizontal: 12.w,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          app.status
                                                                  .toLowerCase() ==
                                                              'accepted'
                                                          ? successColor
                                                          : rejectColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12.r,
                                                          ),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          app.status.toLowerCase() ==
                                                                  'accepted'
                                                              ? Icons
                                                                    .check_circle
                                                              : Icons.cancel,
                                                          color: Colors.white,
                                                          size: 16.r,
                                                        ),
                                                        SizedBox(
                                                          width: 6.w,
                                                        ),
                                                        Text(
                                                          app.status
                                                              .toUpperCase(),
                                                          style:
                                                              const TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          }

          if (state is CoordinatorFailure) {
            return Center(child: Text("Error: ${state.error}"));
          }

          return const Center(child: Text("No applications found."));
        },
      ),
    );
  }
}
