import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';

class LocationInputSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final TextEditingController addressController;
  final LatLng? currentLocation;
  final Function(String) onAddressSubmitted;
  final Function(LatLng) onMapTap;
  final Color mapColor;
  final IconData mapIcon;

  const LocationInputSection({super.key, 
    required this.title,
    required this.icon,
    required this.addressController,
    required this.currentLocation,
    required this.onAddressSubmitted,
    required this.onMapTap,
    required this.mapColor,
    required this.mapIcon,
  });

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white, size: 20.r),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),

        TextFormField(
          controller: addressController,
          decoration: InputDecoration(
            labelText: 'Location Name / Address',
            labelStyle: const TextStyle(color: primaryColor, fontWeight: FontWeight.w500),
            // Keep the label as an in-field placeholder (dark on white) instead of
            // floating it onto the fill/background seam where it gets clipped.
            floatingLabelBehavior: FloatingLabelBehavior.never,
            filled: true,
            fillColor: Colors.white,
            prefixIcon: Icon(Icons.pin_drop_outlined, color: primaryColor, size: 20.r),
            suffixIcon: IconButton(
              icon: const Icon(Icons.search, color: primaryColor),
              onPressed: () => onAddressSubmitted(addressController.text),
            ),
            // border: OutlineInputBorder(bordeTricrRadius: BorderRadius.circular(10)),
            contentPadding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 10.w),
          ),
          onFieldSubmitted: onAddressSubmitted,
          validator: (value) => (value!.isEmpty && currentLocation == null) ? 'Please enter address or tap on map' : null,
        ),
        SizedBox(height: 16.h),

        Container(
          height: 180.h,
          decoration: BoxDecoration(
            border: Border.all(
              color: currentLocation == null ? Colors.redAccent : mapColor,
              width: 3,
            ),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: FlutterMap(
              options: MapOptions(
                initialCenter: currentLocation ?? const LatLng(20.5937, 78.9629),
                initialZoom: currentLocation != null ? 10 : 4,
                onTap: (tapPosition, point) => onMapTap(point),
              ),
              children: [
                TileLayer(
                  urlTemplate: "https://cartodb-basemaps-a.global.ssl.fastly.net/light_all/{z}/{x}/{y}.png",
                  userAgentPackageName: 'com.example.app',
                ),
                if (currentLocation != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: currentLocation!,
                        width: 30.w,
                        height: 30.h,
                        child: Icon(
                          mapIcon,
                          size: 30.r,
                          color: mapColor,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),

        if (currentLocation != null)
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Text(
              "Coordinates: Lat: ${currentLocation!.latitude.toStringAsFixed(4)}, Lon: ${currentLocation!.longitude.toStringAsFixed(4)}",
              style: TextStyle(fontSize: 14.sp, color: Colors.white, fontWeight: FontWeight.w500),
            ),
          ),

        if (currentLocation == null)
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Text(
              "⚠️ Please tap the map or search the address to set the location.",
              style: TextStyle(fontSize: 14.sp, color: Colors.yellow),
            ),
          ),
      ],
    );
  }
}