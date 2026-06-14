import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/request_model.dart';
import 'package:dhap_flutter_project/features/donor/bloc/donor_bloc.dart';
import 'package:dhap_flutter_project/features/donor/bloc/donor_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

const Color primaryColor = AppColors.primary;

class DonorLocationData {
  final LatLng location;
  final String address;
  DonorLocationData({required this.location, required this.address});
}

class RequestsCard extends StatelessWidget {
  final Request request;
  final String user;
  final String email;
  const RequestsCard({super.key, required this.request, required this.user, required this.email});

  Future<void> _openMap(double lat, double lng) async {
    final Uri url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
    );
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Could not launch $url: $e');
    }
  }

  Future<DonorLocationData?> _getCurrentLocation(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled. Please enable them.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
          throw Exception('Location permissions are required.');
        }
      }
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      Placemark place = placemarks.first;
      final addressString = '${place.street}, ${place.locality}, ${place.country}';

      messenger.showSnackBar(
        const SnackBar(content: Text('Location retrieved successfully!'), backgroundColor: Colors.green),
      );

      return DonorLocationData(
        location: LatLng(position.latitude, position.longitude),
        address: addressString,
      );

    } catch (e) {
      debugPrint('Location error: $e');
      messenger.showSnackBar(
        SnackBar(content: Text('Error getting location: ${e.toString()}'), backgroundColor: Colors.red),
      );
      return null;
    }
  }


  void _showRespondDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final messageController = TextEditingController();
    final quantityController = TextEditingController();

    final locationDataNotifier = ValueNotifier<DonorLocationData?>(null);
    final isLocatingNotifier = ValueNotifier<bool>(false);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
          title: const Text('Response: ', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: messageController,
                    decoration: const InputDecoration(
                      labelText: 'Your Message/Details',
                      hintText: 'e.g., I have 10 units available now.',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'A message is required.';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16.h),
                  TextFormField(
                    controller: quantityController,
                    decoration: const InputDecoration(
                      labelText: 'Quantity You Can Provide',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final quantity = int.tryParse(value ?? '');
                      if (quantity == null || quantity <= 0) {
                        return 'Please enter a valid quantity (> 0).';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 24.h),

                  ValueListenableBuilder<DonorLocationData?>(
                    valueListenable: locationDataNotifier,
                    builder: (context, locationData, child) {
                      return Container(
                        padding: EdgeInsets.all(12.r),
                        decoration: BoxDecoration(
                          color: locationData != null ? primaryColor.withAlpha((0.05 * 255).round()) : Colors.red.withAlpha((0.05 * 255).round()),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: locationData != null ? primaryColor : Colors.red,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              locationData == null
                                  ? '⚠️ Location Not Set'
                                  : 'Selected Location:',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: locationData == null ? Colors.red : primaryColor
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              locationData?.address ?? 'Click the button below to retrieve your current location.',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: locationData == null ? Colors.black54 : Colors.black,
                                fontStyle: locationData == null ? FontStyle.italic : FontStyle.normal,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 12.h),

                            ValueListenableBuilder<bool>(
                              valueListenable: isLocatingNotifier,
                              builder: (context, isLocating, child) {
                                return Center(
                                  child: ElevatedButton.icon(
                                    onPressed: isLocating ? null : () async {
                                      isLocatingNotifier.value = true;
                                      final newLocationData = await _getCurrentLocation(context);
                                      locationDataNotifier.value = newLocationData;
                                      isLocatingNotifier.value = false;
                                    },
                                    icon: isLocating
                                        ? SizedBox(width: 16.w, height: 16.h, child: const CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                                        : Icon(Icons.my_location, size: 18.r),
                                    label: Text(isLocating ? 'Getting Location...' : 'Get My Location'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryColor,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            ValueListenableBuilder<DonorLocationData?>(
              valueListenable: locationDataNotifier,
              builder: (innerContext, locationData, child) {
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: (locationData == null || isLocatingNotifier.value) ? null : () {
                    if (formKey.currentState!.validate()) {
                      context.read<DonorBloc>().add(
                        RespondEvent(
                          requestId: request.id,
                          message: messageController.text,
                          quantityProvided: int.parse(quantityController.text),
                          address: locationData.address,
                          location: locationData.location,
                          user: user,
                          userEmail: email,
                        ),
                      );
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: const Text('Submit Response'),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withAlpha((0.2 * 255).round()),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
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
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          request.resource,
                          style: TextStyle(
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      ActionChip(
                        avatar: Padding(
                          padding: EdgeInsets.only(right: 0.0.w),
                          child: const Icon(
                            Icons.location_on,
                            color: primaryColor,
                          ),
                        ),

                        label: Text(
                          'View Location',
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12.sp,
                          ),
                        ),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          side: BorderSide.none,
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 0.h,
                        ),
                        onPressed: () {
                          _openMap(
                            request.location.latitude,
                            request.location.longitude,
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.white, size: 20.r),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          'Address: ${request.address}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Description:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                      fontSize: 14.sp,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    request.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black87),
                  ),

                  Divider(
                    height: 30.h,
                    color: Colors.black12,
                    thickness: 2,
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _showRespondDialog(context),
                        icon: Icon(Icons.edit, size: 18.r),
                        label: const Text('Respond'),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
