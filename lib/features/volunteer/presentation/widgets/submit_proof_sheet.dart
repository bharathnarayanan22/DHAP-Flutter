import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;

class SubmitProofSheet extends StatefulWidget {
  final Function(String msg, List<XFile> files) onSubmit;

  const SubmitProofSheet({
    super.key,
    required this.onSubmit,
  });

  @override
  State<SubmitProofSheet> createState() => _SubmitProofSheetState();
}

class _SubmitProofSheetState extends State<SubmitProofSheet> {
  final TextEditingController messageController = TextEditingController();
  List<XFile> selectedFiles = [];
  final ImagePicker picker = ImagePicker();

  void _pickFiles(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text("Pick Images from Gallery", style: TextStyle(color: primaryColor)),
              onTap: () async {
                final files = await picker.pickMultiImage();
                if (files.isNotEmpty) {
                  setState(() {
                    selectedFiles.addAll(files);
                  });
                }
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Capture Image with Camera", style: TextStyle(color: primaryColor)),
              onTap: () async {
                final file = await picker.pickImage(source: ImageSource.camera);
                if (file != null) {
                  setState(() {
                    selectedFiles.add(file);
                  });
                }
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text("Pick Video from Gallery", style: TextStyle(color: primaryColor)),
              onTap: () async {
                final file = await picker.pickVideo(source: ImageSource.gallery);
                if (file != null) {
                  setState(() {
                    selectedFiles.add(file);
                  });
                }
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam_outlined),
              title: const Text("Record Video with Camera", style: TextStyle(color: primaryColor)),
              onTap: () async {
                final file = await picker.pickVideo(source: ImageSource.camera);
                if (file != null) {
                  setState(() {
                    selectedFiles.add(file);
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
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16.w,
        right: 16.w,
        top: 16.h,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Submit Proof",
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            SizedBox(height: 12.h),

            TextField(
              controller: messageController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Message",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12.h),

            ElevatedButton(
              onPressed: () => _pickFiles(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                elevation: 4, // Adds shadow
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              ),
              child: Text(
                "Add Images/Videos",
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),


            if (selectedFiles.isNotEmpty) ...[
              SizedBox(height: 12.h),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: selectedFiles.map((file) {
                  if (file.path.endsWith(".mp4")) {
                    return Icon(Icons.videocam, size: 48.r, color: Colors.blue);
                  } else {
                    return Image.file(
                      File(file.path),
                      width: 80.w,
                      height: 80.h,
                      fit: BoxFit.cover,
                    );
                  }
                }).toList(),
              ),
            ],

            SizedBox(height: 12.h),
            ElevatedButton(
              onPressed: () {
                if (messageController.text.isNotEmpty || selectedFiles.isNotEmpty) {
                  widget.onSubmit(messageController.text, selectedFiles);
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Add a message or files")),
                  );
                }
              },
              child: const Text("Submit", style: TextStyle(color: primaryColor)),
            ),
            SizedBox(height: 12.h),
          ],
        ),
      ),
    );
  }
}
