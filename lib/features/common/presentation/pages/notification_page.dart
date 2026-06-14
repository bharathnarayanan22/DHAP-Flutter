import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/core/theme/app_spacing.dart';
import 'package:dhap_flutter_project/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_bloc.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_state.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_event.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  Widget _imageFallback() => Container(
        width: 72.r,
        height: 72.r,
        color: AppColors.surfaceMuted,
        child: Icon(
          Icons.article_outlined,
          color: AppColors.textMuted,
          size: AppSpacing.iconLg,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Latest News'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: BlocProvider(
        create: (context) => CommonBloc()..add(FetchNewsEvent()),
        child: BlocBuilder<CommonBloc, CommonState>(
          builder: (context, state) {
            if (state is FetchNewsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is FetchNewsSuccess) {
              final newsList = state.newsList;
              return ListView.builder(
                padding: EdgeInsets.all(AppSpacing.md),
                itemCount: newsList.length,
                itemBuilder: (context, index) {
                  final news = newsList[index];
                  return Card(
                    margin: EdgeInsets.only(bottom: AppSpacing.md),
                    child: InkWell(
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusMd),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text(news['title'] ?? 'No Title'),
                            content: Text(news['content'] ?? 'No Content'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Close'),
                              ),
                              TextButton(
                                onPressed: () async {
                                  final url = Uri.parse(news['url']);
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url,
                                        mode: LaunchMode.externalApplication);
                                  }
                                },
                                child: const Text('Open'),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusSm),
                              child: news['image'] != null
                                  ? Image.network(
                                      news['image'],
                                      width: 72.r,
                                      height: 72.r,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          _imageFallback(),
                                    )
                                  : _imageFallback(),
                            ),
                            SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    news['title'] ?? 'No Title',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.cardTitle
                                        .copyWith(fontSize: 15.sp),
                                  ),
                                  SizedBox(height: AppSpacing.xs),
                                  Text(
                                    news['description'] ?? 'No Description',
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: AppColors.textMuted,
                              size: AppSpacing.iconMd,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            } else if (state is CommonFailure) {
              return Center(
                child: Text(state.error, style: const TextStyle(color: Colors.red)),
              );
            } else {
              return const Center(child: Text('No data.'));
            }
          },
        ),
      ),
    );
  }
}
