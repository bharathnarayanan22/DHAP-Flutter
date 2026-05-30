import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_bloc.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_state.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_event.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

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
                itemCount: newsList.length,
                itemBuilder: (context, index) {
                  final news = newsList[index];
                  return Card(
                    margin: const EdgeInsets.all(8),
                    child: ListTile(
                      leading: news['image'] != null
                          ? SizedBox(
                        width: 80,
                        height: 80,
                        child: Image.network(
                          news['image'],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image),
                        ),
                      )
                          : const Icon(Icons.image_not_supported),
                      title: Text(news['title'] ?? 'No Title'),
                      subtitle: Text(news['description'] ?? 'No Description'),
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
