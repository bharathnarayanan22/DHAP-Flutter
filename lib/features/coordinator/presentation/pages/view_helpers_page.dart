import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/features/common/presentation/pages/profile_page.dart';
import 'package:dhap_flutter_project/features/common/presentation/widgets/built_metric_card.dart';
import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_bloc.dart';
import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_event.dart';
import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color primaryColor = AppColors.primary;
const List<String> statusFilters = [
  'All',
  'Coordinator',
  'Volunteer',
  'Donor',
];

class ViewHelpersPage extends StatefulWidget {
  const ViewHelpersPage({super.key});

  @override
  State<ViewHelpersPage> createState() => _ViewHelpersPageState();
}

class _ViewHelpersPageState extends State<ViewHelpersPage> {
  String _selectedRole = 'All';
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CoordinatorBloc>().add(FetchUsersEvent());
    });
    _searchController.addListener(_onSearchChanged);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {});
  }

  // Near the bottom → request the next page (bloc guards against duplicate /
  // exhausted loads). Note: the role/search filters apply only to loaded pages.
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      context.read<CoordinatorBloc>().add(LoadMoreUsersEvent());
    }
  }

  List<User> _filterUsers(List<User> users) {
    final searchTerm = _searchController.text.toLowerCase();

    final roleFiltered = _selectedRole == 'All'
        ? users
        : users.where((u) => u.role == _selectedRole).toList();

    if (searchTerm.isEmpty) return roleFiltered;

    return roleFiltered
        .where((u) => u.name.toLowerCase().contains(searchTerm))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people, color: Colors.white, size: 24.r),
            SizedBox(width: 8.w),
            const Text(
              "Helpers",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<CoordinatorBloc, CoordinatorState>(
        builder: (context, state) {
          if (state is CoordinatorLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is UserSuccess) {
            final filteredUsers = _filterUsers(state.users);

            final volunteerCount =
                state.users.where((u) => u.role == "Volunteer").length;
            final donorCount =
                state.users.where((u) => u.role == "Donor").length;

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.0.r),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: MetricCard(
                              title: 'Volunteers',
                              value: volunteerCount,
                              icon: Icons.list_alt,
                              color: Colors.blueAccent,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: MetricCard(
                              title: 'Donors',
                              value: donorCount,
                              icon: Icons.check_circle_outline,
                              color: Colors.blueAccent,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      const Divider(),
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: 'Search by name...',
                                prefixIcon: const Icon(Icons.search, color: primaryColor),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 0, horizontal: 10.w),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10.r),
                              //border: Border.all(color: primaryColor, width: 2),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedRole,
                                icon: const Icon(Icons.filter_list, color: primaryColor),
                                onChanged: (String? newValue) {
                                  if (newValue != null) {
                                    setState(() {
                                      _selectedRole = newValue;
                                    });
                                  }
                                },
                                items: statusFilters
                                    .map((value) => DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                ))
                                    .toList(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView.separated(
                    controller: _scrollController,
                    itemCount:
                        filteredUsers.length + (state.isLoadingMore ? 1 : 0),
                    separatorBuilder: (_, __) => Divider(height: 1.h),
                    itemBuilder: (context, index) {
                      if (index >= filteredUsers.length) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: const Center(child: CircularProgressIndicator()),
                        );
                      }
                      final user = filteredUsers[index];
                      Color borderColor;
                      switch (user.role) {
                        case 'Coordinator':
                          borderColor = Colors.blue;
                          break;
                        case 'Volunteer':
                          borderColor = Colors.green;
                          break;
                        case 'Donor':
                          borderColor = Colors.orange;
                          break;
                        default:
                          borderColor = Colors.grey;
                      }
                      return Container(
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(color: borderColor, width: 5),
                          ),
                        ),
                        child: ListTile(
                          title: Text(user.name,
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(user.role),
                          trailing: Icon(Icons.arrow_forward_ios, size: 16.r),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProfilePage(user: user),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),

                // Expanded(
                //   child: ReorderableListView.builder(
                //     itemCount: filteredUsers.length,
                //     onReorder: (oldIndex, newIndex) {
                //       setState(() {
                //         if (newIndex > oldIndex) {
                //           newIndex -= 1;
                //         }
                //         final item = filteredUsers.removeAt(oldIndex);
                //         filteredUsers.insert(newIndex, item);
                //       });
                //     },
                //     itemBuilder: (context, index) {
                //       final user = filteredUsers[index];
                //       Color borderColor;
                //       switch (user.role) {
                //         case 'Coordinator':
                //           borderColor = Colors.blue;
                //           break;
                //         case 'Volunteer':
                //           borderColor = Colors.green;
                //           break;
                //         case 'Donor':
                //           borderColor = Colors.orange;
                //           break;
                //         default:
                //           borderColor = Colors.grey;
                //       }
                //
                //       return Container(
                //         key: ValueKey(user), // 🔑 Required for ReorderableListView
                //         decoration: BoxDecoration(
                //           border: Border(
                //             left: BorderSide(color: borderColor, width: 5),
                //           ),
                //         ),
                //         child: ListTile(
                //           title: Text(user.name,
                //               style: const TextStyle(fontWeight: FontWeight.w600)),
                //           subtitle: Text(user.role),
                //           trailing: const Icon(Icons.drag_handle, color: Colors.grey),
                //           onTap: () {
                //             Navigator.push(
                //               context,
                //               MaterialPageRoute(
                //                 builder: (_) => UserProfilePage(user: user),
                //               ),
                //             );
                //           },
                //         ),
                //       );
                //     },
                //   ),
                // ),

              ],
            );

          }

          return const Center(child: Text('No users found.'));
        },
      ),
    );
  }
}
