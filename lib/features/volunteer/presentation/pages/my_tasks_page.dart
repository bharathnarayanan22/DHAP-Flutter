import 'package:dhap_flutter_project/core/config/api_config.dart';
import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/task_model.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/features/volunteer/bloc/volunteer_bloc.dart';
import 'package:dhap_flutter_project/features/volunteer/bloc/volunteer_event.dart';
import 'package:dhap_flutter_project/features/volunteer/bloc/volunteer_state.dart';
import 'package:dhap_flutter_project/features/volunteer/presentation/widgets/my_task_card.dart';
import 'package:dhap_flutter_project/features/volunteer/presentation/widgets/status_filter_segment.dart';
import 'package:dhap_flutter_project/utils/method_channel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../widgets/video_proof_player.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;

class MyTasksPage extends StatefulWidget {
  //final Map<String, dynamic> userDetails;
  final User userDetails;

  const MyTasksPage({super.key, required this.userDetails});

  @override
  State<MyTasksPage> createState() => _MyTasksPageState();
}

class _MyTasksPageState extends State<MyTasksPage> {
  String _selectedStatus = "All";

  void showSubmitProofSheet(
    BuildContext context,
    Function(String msg, List<XFile> files) onSubmit, {
    String? initialMessage,
    List<XFile>? initialFiles,
  }) {
    final TextEditingController messageController = TextEditingController(text: initialMessage);

    List<XFile> selectedFiles = initialFiles != null ? List<XFile>.from(initialFiles) : [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20.r))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16.w, right: 16.w, top: 16.h),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Submit Proof",
                      style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: primaryColor),
                    ),
                    SizedBox(height: 12.h),

                    TextField(
                      controller: messageController,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: "Message", border: OutlineInputBorder()),
                    ),
                    SizedBox(height: 12.h),

                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: primaryColor,
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          side: const BorderSide(color: primaryColor, width: 1),
                        ),
                      ),
                      // onPressed: () async {
                      //   final ImagePicker picker = ImagePicker();
                      //   showModalBottomSheet(
                      //     context: context,
                      //     builder: (ctx) {
                      //       return Wrap(
                      //         children: [
                      //           ListTile(
                      //             leading: const Icon(Icons.image, color: primaryColor),
                      //             title: const Text("Pick Images from Gallery", style: TextStyle(color: primaryColor)),
                      //             onTap: () async {
                      //               final files = await picker.pickMultiImage();
                      //               if (files.isNotEmpty) {
                      //                 setState(() {
                      //                   selectedFiles.addAll(files);
                      //                 });
                      //               }
                      //               Navigator.pop(ctx);
                      //             },
                      //           ),
                      //           ListTile(
                      //             leading: const Icon(Icons.camera_alt, color: primaryColor),
                      //             title: const Text("Capture Image with Camera", style: TextStyle(color: primaryColor)),
                      //             onTap: () async {
                      //               final file = await picker.pickImage(source: ImageSource.camera);
                      //               if (file != null) {
                      //                 setState(() {
                      //                   selectedFiles.add(file);
                      //                 });
                      //               }
                      //               Navigator.pop(ctx);
                      //             },
                      //           ),
                      //
                      //           ListTile(
                      //             leading: const Icon(Icons.videocam, color: primaryColor),
                      //             title: const Text("Pick Video from Gallery", style: TextStyle(color: primaryColor)),
                      //             onTap: () async {
                      //               final file = await picker.pickVideo(source: ImageSource.gallery);
                      //               if (file != null) {
                      //                 setState(() {
                      //                   selectedFiles.add(file);
                      //                 });
                      //               }
                      //               Navigator.pop(ctx);
                      //             },
                      //           ),
                      //           ListTile(
                      //             leading: const Icon(Icons.videocam_outlined, color: primaryColor),
                      //             title: const Text("Record Video with Camera", style: TextStyle(color: primaryColor)),
                      //             onTap: () async {
                      //               final file = await picker.pickVideo(source: ImageSource.camera);
                      //               if (file != null) {
                      //                 setState(() {
                      //                   selectedFiles.add(file);
                      //                 });
                      //               }
                      //               Navigator.pop(ctx);
                      //             },
                      //           ),
                      //         ],
                      //       );
                      //     },
                      //   );
                      // },
                      onPressed: () async {
                        showModalBottomSheet(
                          context: context,
                          builder: (ctx) {
                            return Wrap(
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.image, color: primaryColor),
                                  title: const Text("Pick Image from Gallery", style: TextStyle(color: primaryColor)),
                                  onTap: () async {
                                    final path = await MediaChannel.pickFromGallery();
                                    if (path != null) {
                                      setState(() {
                                        selectedFiles.add(XFile(path));
                                      });
                                    }
                                    if (!ctx.mounted) return;
                                    Navigator.pop(ctx);
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.camera_alt, color: primaryColor),
                                  title: const Text("Capture Image", style: TextStyle(color: primaryColor)),
                                  onTap: () async {
                                    final path = await MediaChannel.captureImage();
                                    if (path != null) {
                                      setState(() {
                                        selectedFiles.add(XFile(path));
                                      });
                                    }
                                    if (!ctx.mounted) return;
                                    Navigator.pop(ctx);
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.videocam, color: primaryColor),
                                  title: const Text("Record Video", style: TextStyle(color: primaryColor)),
                                  onTap: () async {
                                    final path = await MediaChannel.recordVideo();
                                    if (path != null) {
                                      setState(() {
                                        selectedFiles.add(XFile(path));
                                      });
                                    }
                                    if (!ctx.mounted) return;
                                    Navigator.pop(ctx);
                                  },
                                ),
                              ],
                            );
                          },
                        );
                      },


                      icon: const Icon(Icons.add_a_photo, color: Colors.white),
                      label: Text(
                        selectedFiles.isEmpty ? "Add Images/Videos" : "Add More (${selectedFiles.length} currently)",
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),

                    if (selectedFiles.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: selectedFiles.asMap().entries.map((entry) {
                          final index = entry.key;
                          final file = entry.value;
                          final Widget contentWidget;
                          if (file.path.endsWith(".mp4")) {
                            contentWidget = Icon(Icons.videocam, size: 80.r, color: primaryColor);
                          } else {
                            contentWidget = ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: Image.file(File(file.path), width: 80.w, height: 80.h, fit: BoxFit.cover),
                            );
                          }

                          return Stack(
                            children: [
                              SizedBox(width: 80.w, height: 80.h, child: Center(child: contentWidget)),
                              Positioned(
                                top: -10,
                                right: -10,
                                child: IconButton(
                                  icon: Icon(Icons.cancel, color: Colors.red, size: 24.r),
                                  style: IconButton.styleFrom(minimumSize: Size.zero, padding: EdgeInsets.zero),
                                  onPressed: () {
                                    setState(() {
                                      selectedFiles.removeAt(index);
                                    });
                                  },
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ],

                    SizedBox(height: 12.h),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        //maximumSize: const Size(double.infinity, 100),
                        backgroundColor: primaryColor,
                        padding: EdgeInsets.symmetric(
                          horizontal: 40.w,
                          //vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                      ),
                      onPressed: () {
                        if (messageController.text.isNotEmpty || selectedFiles.isNotEmpty) {
                          onSubmit(messageController.text, selectedFiles);
                          Navigator.pop(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please add a message or files to submit proof."),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.send, color: Colors.white),
                      label: const Text(
                        "Submit Proof",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    SizedBox(height: 12.h),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // void showSubmitProofSheet(
  //     BuildContext context,
  //     Function(String msg, List<XFile> files) onSubmit, {
  //       String? initialMessage,
  //       List<XFile>? initialFiles,
  //     }) {
  //   final TextEditingController messageController =
  //   TextEditingController(text: initialMessage);
  //
  //   List<XFile> selectedFiles =
  //   initialFiles != null ? List<XFile>.from(initialFiles) : [];
  //
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     shape: const RoundedRectangleBorder(
  //         borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
  //     builder: (context) {
  //       return StatefulBuilder(
  //         builder: (context, setState) {
  //           return Padding(
  //             padding: EdgeInsets.only(
  //                 bottom: MediaQuery.of(context).viewInsets.bottom,
  //                 left: 16,
  //                 right: 16,
  //                 top: 16),
  //             child: SingleChildScrollView(
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 children: [
  //                   const Text(
  //                     "Submit Proof",
  //                     style: TextStyle(
  //                         fontSize: 18,
  //                         fontWeight: FontWeight.bold,
  //                         color: primaryColor),
  //                   ),
  //                   const SizedBox(height: 12),
  //
  //                   TextField(
  //                     controller: messageController,
  //                     maxLines: 3,
  //                     decoration: const InputDecoration(
  //                         labelText: "Message", border: OutlineInputBorder()),
  //                   ),
  //                   const SizedBox(height: 12),
  //
  //                   ElevatedButton.icon(
  //                     style: ElevatedButton.styleFrom(
  //                       foregroundColor: Colors.white,
  //                       backgroundColor: primaryColor,
  //                       shape: RoundedRectangleBorder(
  //                         borderRadius: BorderRadius.circular(8),
  //                       ),
  //                     ),
  //                     onPressed: () async {
  //                       final ImagePicker picker = ImagePicker();
  //                       showModalBottomSheet(
  //                         context: context,
  //                         builder: (ctx) {
  //                           return Wrap(
  //                             children: [
  //                               ListTile(
  //                                 leading: const Icon(Icons.image,
  //                                     color: primaryColor),
  //                                 title: const Text("Pick Image from Gallery",
  //                                     style: TextStyle(color: primaryColor)),
  //                                 onTap: () async {
  //                                   final files = await picker.pickMultiImage();
  //                                   if (files.isNotEmpty) {
  //                                     setState(() {
  //                                       selectedFiles.addAll(files);
  //                                     });
  //                                   }
  //                                   Navigator.pop(ctx);
  //                                 },
  //                               ),
  //                               ListTile(
  //                                 leading: const Icon(Icons.camera_alt,
  //                                     color: primaryColor),
  //                                 title: const Text("Capture Image",
  //                                     style: TextStyle(color: primaryColor)),
  //                                 onTap: () async {
  //                                   final file =
  //                                   await picker.pickImage(source: ImageSource.camera);
  //                                   if (file != null) {
  //                                     setState(() {
  //                                       selectedFiles.add(file);
  //                                     });
  //                                   }
  //                                   Navigator.pop(ctx);
  //                                 },
  //                               ),
  //                               ListTile(
  //                                 leading:
  //                                 const Icon(Icons.videocam, color: primaryColor),
  //                                 title: const Text("Pick Video from Gallery",
  //                                     style: TextStyle(color: primaryColor)),
  //                                 onTap: () async {
  //                                   final file =
  //                                   await picker.pickVideo(source: ImageSource.gallery);
  //                                   if (file != null) {
  //                                     final cacheDir = await getTemporaryDirectory();
  //                                     final newPath =
  //                                         '${cacheDir.path}/${DateTime.now().millisecondsSinceEpoch}.mp4';
  //                                     final newFile = await File(file.path).copy(newPath);
  //
  //                                     setState(() {
  //                                       selectedFiles.add(XFile(newFile.path));
  //                                     });
  //                                   }
  //                                   Navigator.pop(ctx);
  //                                 },
  //                               ),
  //                               ListTile(
  //                                 leading: const Icon(Icons.videocam_outlined,
  //                                     color: primaryColor),
  //                                 title: const Text("Record Video",
  //                                     style: TextStyle(color: primaryColor)),
  //                                 onTap: () async {
  //                                   final file =
  //                                   await picker.pickVideo(source: ImageSource.camera);
  //                                   if (file != null) {
  //                                     final cacheDir = await getTemporaryDirectory();
  //                                     final newPath =
  //                                         '${cacheDir.path}/${DateTime.now().millisecondsSinceEpoch}.mp4';
  //                                     final newFile = await File(file.path).copy(newPath);
  //
  //                                     setState(() {
  //                                       selectedFiles.add(XFile(newFile.path));
  //                                     });
  //                                   }
  //                                   Navigator.pop(ctx);
  //                                 },
  //                               ),
  //                             ],
  //                           );
  //                         },
  //                       );
  //                     },
  //                     icon: const Icon(Icons.add_a_photo, color: Colors.white),
  //                     label: Text(
  //                       selectedFiles.isEmpty
  //                           ? "Add Images/Videos"
  //                           : "Add More (${selectedFiles.length} currently)",
  //                       style: const TextStyle(color: Colors.white),
  //                     ),
  //                   ),
  //
  //                   const SizedBox(height: 12),
  //
  //                   if (selectedFiles.isNotEmpty)
  //                     Wrap(
  //                       spacing: 8,
  //                       runSpacing: 8,
  //                       children: selectedFiles.asMap().entries.map((entry) {
  //                         final index = entry.key;
  //                         final file = entry.value;
  //
  //                         final Widget contentWidget;
  //                         if (file.path.endsWith(".mp4")) {
  //                           contentWidget = IconButton(
  //                             icon: const Icon(Icons.play_circle_fill,
  //                                 size: 80, color: primaryColor),
  //                             onPressed: () {
  //                               // Navigator.push(
  //                               //   context,
  //                               //   MaterialPageRoute(
  //                               //     builder: (_) =>
  //                               //         VideoPreviewPage(videoFile: File(file.path)),
  //                               //   ),
  //                               // );
  //                             },
  //                           );
  //                         } else {
  //                           contentWidget = ClipRRect(
  //                             borderRadius: BorderRadius.circular(8),
  //                             child: Image.file(File(file.path),
  //                                 width: 80, height: 80, fit: BoxFit.cover),
  //                           );
  //                         }
  //
  //                         return Stack(
  //                           children: [
  //                             SizedBox(
  //                                 width: 80, height: 80, child: Center(child: contentWidget)),
  //                             Positioned(
  //                               top: -10,
  //                               right: -10,
  //                               child: IconButton(
  //                                 icon:
  //                                 const Icon(Icons.cancel, color: Colors.red, size: 24),
  //                                 style: IconButton.styleFrom(
  //                                     minimumSize: Size.zero, padding: EdgeInsets.zero),
  //                                 onPressed: () {
  //                                   setState(() {
  //                                     selectedFiles.removeAt(index);
  //                                   });
  //                                 },
  //                               ),
  //                             ),
  //                           ],
  //                         );
  //                       }).toList(),
  //                     ),
  //
  //                   const SizedBox(height: 12),
  //
  //                   ElevatedButton.icon(
  //                     style: ElevatedButton.styleFrom(
  //                       backgroundColor: primaryColor,
  //                       padding: const EdgeInsets.symmetric(horizontal: 40),
  //                       shape: RoundedRectangleBorder(
  //                           borderRadius: BorderRadius.circular(8)),
  //                     ),
  //                     onPressed: () {
  //                       if (messageController.text.isNotEmpty ||
  //                           selectedFiles.isNotEmpty) {
  //                         onSubmit(messageController.text, selectedFiles);
  //                         Navigator.pop(context);
  //                       } else {
  //                         ScaffoldMessenger.of(context).showSnackBar(
  //                           const SnackBar(
  //                             content: Text(
  //                                 "Please add a message or files to submit proof."),
  //                             backgroundColor: Colors.redAccent,
  //                           ),
  //                         );
  //                       }
  //                     },
  //                     icon: const Icon(Icons.send, color: Colors.white),
  //                     label: const Text(
  //                       "Submit Proof",
  //                       style:
  //                       TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
  //                     ),
  //                   ),
  //                   const SizedBox(height: 12),
  //                 ],
  //               ),
  //             ),
  //           );
  //         },
  //       );
  //     },
  //   );
  // }

  // void showSubmitProofSheet(
  //     BuildContext context,
  //     Function(String msg, List<XFile> files) onSubmit, {
  //       String? initialMessage,
  //       List<XFile>? initialFiles,
  //     }) {
  //   final TextEditingController messageController =
  //   TextEditingController(text: initialMessage);
  //
  //   List<XFile> selectedFiles =
  //   initialFiles != null ? List<XFile>.from(initialFiles) : [];
  //
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     shape: const RoundedRectangleBorder(
  //         borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
  //     builder: (context) {
  //       return StatefulBuilder(
  //         builder: (context, setState) {
  //           return Padding(
  //             padding: EdgeInsets.only(
  //                 bottom: MediaQuery.of(context).viewInsets.bottom,
  //                 left: 16,
  //                 right: 16,
  //                 top: 16),
  //             child: SingleChildScrollView(
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 children: [
  //                   const Text(
  //                     "Submit Proof",
  //                     style: TextStyle(
  //                         fontSize: 18,
  //                         fontWeight: FontWeight.bold,
  //                         color: primaryColor),
  //                   ),
  //                   const SizedBox(height: 12),
  //
  //                   TextField(
  //                     controller: messageController,
  //                     maxLines: 3,
  //                     decoration: const InputDecoration(
  //                         labelText: "Message", border: OutlineInputBorder()),
  //                   ),
  //                   const SizedBox(height: 12),
  //
  //                   ElevatedButton.icon(
  //                     style: ElevatedButton.styleFrom(
  //                       foregroundColor: Colors.white,
  //                       backgroundColor: primaryColor,
  //                       shape: RoundedRectangleBorder(
  //                         borderRadius: BorderRadius.circular(8),
  //                       ),
  //                     ),
  //                     onPressed: () async {
  //                       showModalBottomSheet(
  //                         context: context,
  //                         builder: (ctx) {
  //                           return Wrap(
  //                             children: [
  //                               ListTile(
  //                                 leading:
  //                                 const Icon(Icons.image, color: primaryColor),
  //                                 title: const Text(
  //                                   "Pick from Gallery",
  //                                   style: TextStyle(color: primaryColor),
  //                                 ),
  //                                 onTap: () async {
  //                                   final path = await MediaChannel.pickFromGallery();
  //                                   if (path != null) {
  //                                     setState(() {
  //                                       selectedFiles.add(XFile(path));
  //                                     });
  //                                   }
  //                                   Navigator.pop(ctx);
  //                                 },
  //                               ),
  //                               ListTile(
  //                                 leading:
  //                                 const Icon(Icons.camera_alt, color: primaryColor),
  //                                 title: const Text(
  //                                   "Capture Image",
  //                                   style: TextStyle(color: primaryColor),
  //                                 ),
  //                                 onTap: () async {
  //                                   final path = await MediaChannel.captureImage();
  //                                   if (path != null) {
  //                                     setState(() {
  //                                       selectedFiles.add(XFile(path));
  //                                     });
  //                                   }
  //                                   Navigator.pop(ctx);
  //                                 },
  //                               ),
  //                               ListTile(
  //                                 leading:
  //                                 const Icon(Icons.videocam, color: primaryColor),
  //                                 title: const Text(
  //                                   "Record Video",
  //                                   style: TextStyle(color: primaryColor),
  //                                 ),
  //                                 onTap: () async {
  //                                   final path = await MediaChannel.recordVideo();
  //                                   if (path != null) {
  //                                     setState(() {
  //                                       selectedFiles.add(XFile(path));
  //                                     });
  //                                   }
  //                                   Navigator.pop(ctx);
  //                                 },
  //                               ),
  //                             ],
  //                           );
  //                         },
  //                       );
  //                     },
  //                     icon: const Icon(Icons.add_a_photo, color: Colors.white),
  //                     label: Text(
  //                       selectedFiles.isEmpty
  //                           ? "Add Images/Videos"
  //                           : "Add More (${selectedFiles.length} currently)",
  //                       style: const TextStyle(color: Colors.white),
  //                     ),
  //                   ),
  //
  //                   const SizedBox(height: 12),
  //
  //                   if (selectedFiles.isNotEmpty)
  //                     Wrap(
  //                       spacing: 8,
  //                       runSpacing: 8,
  //                       children: selectedFiles.asMap().entries.map((entry) {
  //                         final index = entry.key;
  //                         final file = entry.value;
  //
  //                         final Widget contentWidget;
  //                         if (file.path.endsWith(".mp4")) {
  //                           contentWidget = IconButton(
  //                             icon: const Icon(Icons.play_circle_fill,
  //                                 size: 80, color: primaryColor),
  //                             onPressed: () {
  //                               // Video preview logic
  //                             },
  //                           );
  //                         } else {
  //                           contentWidget = ClipRRect(
  //                             borderRadius: BorderRadius.circular(8),
  //                             child: Image.file(File(file.path),
  //                                 width: 80, height: 80, fit: BoxFit.cover),
  //                           );
  //                         }
  //
  //                         return Stack(
  //                           children: [
  //                             SizedBox(
  //                                 width: 80,
  //                                 height: 80,
  //                                 child: Center(child: contentWidget)),
  //                             Positioned(
  //                               top: -10,
  //                               right: -10,
  //                               child: IconButton(
  //                                 icon: const Icon(Icons.cancel,
  //                                     color: Colors.red, size: 24),
  //                                 style: IconButton.styleFrom(
  //                                     minimumSize: Size.zero, padding: EdgeInsets.zero),
  //                                 onPressed: () {
  //                                   setState(() {
  //                                     selectedFiles.removeAt(index);
  //                                   });
  //                                 },
  //                               ),
  //                             ),
  //                           ],
  //                         );
  //                       }).toList(),
  //                     ),
  //
  //                   const SizedBox(height: 12),
  //
  //                   ElevatedButton.icon(
  //                     style: ElevatedButton.styleFrom(
  //                       backgroundColor: primaryColor,
  //                       padding: const EdgeInsets.symmetric(horizontal: 40),
  //                       shape: RoundedRectangleBorder(
  //                           borderRadius: BorderRadius.circular(8)),
  //                     ),
  //                     onPressed: () {
  //                       if (messageController.text.isNotEmpty ||
  //                           selectedFiles.isNotEmpty) {
  //                         onSubmit(messageController.text, selectedFiles);
  //                         Navigator.pop(context);
  //                       } else {
  //                         ScaffoldMessenger.of(context).showSnackBar(
  //                           const SnackBar(
  //                             content: Text(
  //                                 "Please add a message or files to submit proof."),
  //                             backgroundColor: Colors.redAccent,
  //                           ),
  //                         );
  //                       }
  //                     },
  //                     icon: const Icon(Icons.send, color: Colors.white),
  //                     label: const Text(
  //                       "Submit Proof",
  //                       style: TextStyle(
  //                           color: Colors.white, fontWeight: FontWeight.bold),
  //                     ),
  //                   ),
  //                   const SizedBox(height: 12),
  //                 ],
  //               ),
  //             ),
  //           );
  //         },
  //       );
  //     },
  //   );
  // }

  void showProofViewer(BuildContext context, List<Proof> proofs) {
    if (proofs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No proofs available.")));
      return;
    }

    final allMedia = proofs.expand((p) => p.mediaPaths).toList();
    // final allMessages = proofs.expand((p) => List.filled(p.mediaPaths.length, p.message)).toList();

    showDialog(
      context: context,
      builder: (context) {
        PageController controller = PageController();
        // ValueNotifier<int> indexNotifier = ValueNotifier<int>(0);

        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          backgroundColor: Colors.black38,
          insetPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 60.h),
          child: SizedBox(
            width: double.infinity,
            height: 500.h,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PageView.builder(
                  controller: controller,
                  itemCount: allMedia.length,
                  //onPageChanged: (index) => indexNotifier.value = index,
                  itemBuilder: (context, index) {
                    final path = allMedia[index];
                    // final msg = allMessages[index];

                    return Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: path.endsWith('.mp4')
                                ? VideoProofPlayer(path: ApiConfig.resolveMediaUrl(path))
                                : path.startsWith('http')
                                    ? Image.network(ApiConfig.resolveMediaUrl(path), fit: BoxFit.contain)
                                    : Image.file(File(path), fit: BoxFit.contain),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                Positioned(
                  left: 8,
                  child: IconButton(
                    icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 28.r),
                    onPressed: () {
                      if (controller.page! > 0) {
                        controller.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                      }
                    },
                  ),
                ),

                Positioned(
                  right: 8,
                  child: IconButton(
                    icon: Icon(Icons.arrow_forward_ios, color: Colors.white, size: 28.r),
                    onPressed: () {
                      if (controller.page! < allMedia.length - 1) {
                        controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                      }
                    },
                  ),
                ),

                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    icon: Icon(Icons.close, color: Colors.white, size: 30.r),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),

                // Positioned(
                //   bottom: 10,
                //   child: ValueListenableBuilder<int>(
                //     valueListenable: indexNotifier,
                //     builder: (_, i, __) => Text(
                //       "${i + 1}/${allMedia.length}",
                //       style: const TextStyle(color: Colors.white, fontSize: 16),
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    context.read<VolunteerBloc>().add(FetchMyTasksEvent(taskIds: widget.userDetails.taskIds));
    debugPrint("User Details: ${widget.userDetails.inTask}");
    debugPrint("My Tasks: ${widget.userDetails.taskIds}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.assignment, color: Colors.white, size: 24.r),
            SizedBox(width: 8.w),
            const Text("My Tasks", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 1000.w),
          child: Center(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(12.0.r),
                  child: StatusFilterSegment(
                    selectedStatus: _selectedStatus,
                    onStatusChanged: (value) {
                      setState(() {
                        _selectedStatus = value;
                      });
                    },
                  ),
                ),

                Expanded(
                  child: BlocConsumer<VolunteerBloc, VolunteerState>(
                    listener: (context, state) {
                      if (state is SubmissionSuccess) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Proof submitted successfully!"), backgroundColor: Colors.green),
                        );

                        context.read<VolunteerBloc>().add(FetchMyTasksEvent(taskIds: widget.userDetails.taskIds));
                        setState(() {});
                      }
                    },
                    builder: (context, state) {
                      if (state is VolunteerLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is VolunteerSuccess) {
                        final filteredTasks = state.tasks.where((task) {
                          if (_selectedStatus == "All") return true;
                          return task.status == _selectedStatus;
                        }).toList();

                        debugPrint("Filtered Tasks: $filteredTasks");
                        if (filteredTasks.isEmpty) {
                          return const Center(child: Text("No tasks found."));
                        }

                        return ListView.builder(
                          itemCount: filteredTasks.length,
                          itemBuilder: (context, index) {
                            final task = filteredTasks[index];
                            return MyTaskCard(
                              key: ValueKey(task.id),
                              task: task,
                              onSubmitProof: () async {
                                showSubmitProofSheet(context, (msg, files) {
                                  context.read<VolunteerBloc>().add(
                                    SubmitProofEvent(
                                      taskId: task.id,
                                      message: msg,
                                      files: files.map((f) => f.path).toList(),
                                    ),
                                  );
                                });
                              },

                              onUpdateProof: () {
                                debugPrint("Update");
                              },
                              onViewSubmission: () {
                                showProofViewer(context, task.proofs);
                              },
                            );
                          },
                        );
                      } else if (state is VolunteerFailure) {
                        return Center(child: Text(state.error));
                      }

                      return const SizedBox();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
