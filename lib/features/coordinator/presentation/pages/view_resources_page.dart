import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/resource_model.dart';
import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_bloc.dart';
import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_event.dart';
import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_state.dart';
import 'package:dhap_flutter_project/features/coordinator/presentation/widgets/resource_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;

class ViewResourcesPage extends StatefulWidget {
  const ViewResourcesPage({super.key});

  @override
  State<ViewResourcesPage> createState() => _ViewResourcesPageState();
}

class _ViewResourcesPageState extends State<ViewResourcesPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CoordinatorBloc>().add(FetchResourcesEvent());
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

  // Near the bottom → ask for the next page. The bloc ignores the event when
  // it's already loading or there are no more pages.
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      context.read<CoordinatorBloc>().add(LoadMoreResourcesEvent());
    }
  }

  List<ResourceModel> _filterResources(List<ResourceModel> resource) {
    final searchTerm = _searchController.text.toLowerCase();

    final resourceFiltered = resource
        .where((u) => u.resource.toLowerCase().contains(searchTerm))
        .toList();

    return resourceFiltered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.food_bank_rounded, color: Colors.white, size: 24.r),
            SizedBox(width: 8.w),
            const Text(
              "View Resources",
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
          } else if (state is ResourceSuccess) {
            final filteredResources = _filterResources(state.resources);

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.0.r),

                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search by Resource Name...',
                        prefixIcon: const Icon(Icons.search, color: primaryColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: const BorderSide(color: primaryColor, width: 2),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.symmetric(
                            vertical: 0, horizontal: 10.w),
                      ),
                    ),
                  ),
                Expanded(
                  child: filteredResources.isEmpty
                      ? Center(
                    child: Text(
                      _searchController.text.isEmpty
                          ? 'No resources available.'
                          : 'No resources found for "${_searchController.text}"',
                      style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
                    ),
                  )
                      : ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.only(bottom: 16.h, left: 16.w, right: 16.w),
                    itemCount:
                        filteredResources.length + (state.isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= filteredResources.length) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: const Center(child: CircularProgressIndicator()),
                        );
                      }
                      final resource = filteredResources[index];
                      return ResourceCard(resource: resource);
                    },
                  ),
                ),
              ]
            );
          }

          return const Center(child: Text('No Resources found.'));
        },
      ),
    );
  }
}
