import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/features/coordinator/presentation/widgets/location_input_section.dart';
import 'package:dhap_flutter_project/features/donor/bloc/donor_bloc.dart';
import 'package:dhap_flutter_project/features/donor/bloc/donor_state.dart';
import 'package:dhap_flutter_project/features/donor/bloc/donor_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';

const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;
const Color inputFillColor = Colors.white;

class DonateResourcesPage extends StatefulWidget {
  final User userDetails;
  const DonateResourcesPage({super.key, required this.userDetails});
  @override
  State<DonateResourcesPage> createState() => _DonateResourcePageState();
}

class _DonateResourcePageState extends State<DonateResourcesPage> {
  final _formKey = GlobalKey<FormState>();
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  final TextEditingController _resourceController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  //final TextEditingController _resourceTypeController = TextEditingController();
  final List<String> _resourceTypes = [
    'Food',
    'Water',
    'Medicine',
    'Shelter',
  ];

  late User currentUser;

  String? _selectedResourceType;

  late DonorBloc _donorBloc;

  LatLng? _location;

  @override
  void initState() {
    super.initState();
    currentUser = widget.userDetails;
    _donorBloc = DonorBloc();
  }

  @override
  void dispose() {
    _resourceController.dispose();
    _quantityController.dispose();
    _addressController.dispose();

    _donorBloc.close();
    super.dispose();
  }

  InputDecoration _getInputDecoration({required String label, required IconData icon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: primaryColor, fontWeight: FontWeight.w500),
      // Keep the label as an in-field placeholder (dark on white) instead of
      // floating it onto the fill/background seam where it gets clipped.
      floatingLabelBehavior: FloatingLabelBehavior.never,
      filled: true,
      fillColor: inputFillColor,
      prefixIcon: Icon(icon, color: primaryColor, size: 20.r),
      // border: OutlineInputBorder(
      //   borderRadius: BorderRadius.circular(10),
      //   borderSide: BorderSide.none,
      // ),
      // enabledBorder: OutlineInputBorder(
      //   borderRadius: BorderRadius.circular(10),
      //   borderSide: const BorderSide(color: Colors.white, width: 1.5),
      // ),
      // focusedBorder: OutlineInputBorder(
      //   borderRadius: BorderRadius.circular(10),
      //   borderSide: const BorderSide(color: accentColor, width: 2.0),
      // ),
      contentPadding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 10.w),
    );
  }

  Future<void> _setLocationFromAddress(String address, bool isStart) async {
    if (address.isEmpty) return;
    try {
      List<Location> locations = await locationFromAddress(address)
          .timeout(const Duration(seconds: 10));
      if (locations.isNotEmpty) {
        LatLng newLocation = LatLng(locations.first.latitude, locations.first.longitude);
        setState(() => _location = newLocation);
        _scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(content: Text('Address found! Location set for ${isStart ? 'Start Point' : 'Delivery Point'}')),
        );
      } else {
        _scaffoldMessengerKey.currentState?.showSnackBar(
          const SnackBar(content: Text('Address not found. Please tap on map to set.')),
        );
      }
    } catch (e) {
      // Geocoding goes through the platform Geocoder (Play Services) which
      // times out / fails on emulators. Log the raw cause, but guide the user
      // to the always-available fallback instead of showing the exception.
      debugPrint('Geocoding failed for "$address": $e');
      _scaffoldMessengerKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text(
            "Couldn't look up that address. Please tap on the map to set the location.",
          ),
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.of(context).pop(currentUser);
      },
      child: BlocProvider.value(
        value: _donorBloc,
        child: ScaffoldMessenger(
          key: _scaffoldMessengerKey,
          child: BlocConsumer<DonorBloc, DonorState>(
            bloc: _donorBloc,
            listener: (context, state) {
              if(state is DonorSuccess){
                _scaffoldMessengerKey.currentState?.showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.success,
                    duration: const Duration(seconds: 3),
                  ),
                );
                _formKey.currentState?.reset();
                _resourceController.clear();
                _quantityController.clear();
                _addressController.clear();
                _selectedResourceType = null;
                setState(() {
                  currentUser = state.user;
                  _location = null;
                });

                Future.delayed(const Duration(seconds: 1), () {
                  if (!context.mounted) return;
                  Navigator.pop(context, state.user);
                });
              } else if(state is DonorFailure){
                _scaffoldMessengerKey.currentState?.showSnackBar(
                  SnackBar(
                    content: Text('Error: ${state.error}'),
                    backgroundColor: AppColors.danger,
                  ),
                );
              }
            },
            builder: (context, state) {
              return Scaffold(
                appBar: AppBar(
                  title: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.volunteer_activism, color: Colors.white,
                          size: 24.r),
                      SizedBox(width: 8.w),
                      const Text(
                        "Donate Resources",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      Navigator.of(context).pop(currentUser);
                    },
                  ),
                ),
                body: SingleChildScrollView(
                  padding: EdgeInsets.all(16.r),
                  child: Center(
                    child: Container(
                      constraints: BoxConstraints(maxWidth: 600.w),
                      padding: EdgeInsets.all(24.r),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black38,
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              controller: _resourceController,
                              decoration: _getInputDecoration(label: 'Resource', icon: Icons.title),
                              validator: (value) => value!.isEmpty ? 'Please enter a Resource needed' : null,
                            ),
                            SizedBox(height: 16.h),
                            TextFormField(
                              controller: _quantityController,
                              decoration: _getInputDecoration(label: 'Qunatity', icon: Icons.numbers),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty || int.tryParse(value) == null || int.parse(value) <= 0) {
                                  return 'Must be a positive whole number';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedResourceType,
                              decoration: InputDecoration(
                                labelText: 'Resource Type',
                                labelStyle: const TextStyle(color: primaryColor, fontWeight: FontWeight.w500),
                                floatingLabelBehavior: FloatingLabelBehavior.never,
                                filled: true,
                                fillColor: inputFillColor,
                                prefixIcon: Icon(Icons.category, color: primaryColor, size: 20.r),
                                contentPadding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 10.w),
                                //border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              items: _resourceTypes.map((type) {
                                return DropdownMenuItem<String>(
                                  value: type,
                                  child: Text(type),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedResourceType = value;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select a resource type';
                                }
                                return null;
                              },
                            ),


                            SizedBox(height: 24.h),

                            LocationInputSection(
                              title: "Location (Resource Needed Point)",
                              icon: Icons.upload_file,
                              addressController: _addressController,
                              currentLocation: _location,
                              onAddressSubmitted: (address) => _setLocationFromAddress(address, true),
                              onMapTap: (point) => setState(() => _location = point),
                              mapColor: Colors.lightGreen,
                              mapIcon: Icons.location_on,
                            ),

                            SizedBox(height: 30.h),

                            Center(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.send),
                                label: Text(
                                  state is DonorLoading ? "Donating Resource..." : "Donate Resource",
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: accentColor,
                                  foregroundColor: Colors.white,
                                  minimumSize: Size(double.infinity, 50.h),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                                  elevation: 5,
                                ),
                                onPressed: state is DonorLoading ? null : () {
                                  if (_formKey.currentState!.validate() && _location != null) {
                                    BlocProvider.of<DonorBloc>(context).add(
                                      AddResourceEvent(
                                        resource: _resourceController.text,
                                        quantity: int.parse(_quantityController.text),
                                        location: _location!,
                                        address: _addressController.text,
                                        resourceType: _selectedResourceType!,
                                        donorName: widget.userDetails.name,
                                        userEmail: widget.userDetails.email,
                                      ),
                                    );
                                    // _scaffoldMessengerKey.currentState?.showSnackBar(
                                    //   const SnackBar(
                                    //     content: Text('Resource added successfully!'),
                                    //     backgroundColor: Colors.green,
                                    // )
                                    // );
                                  } else if (_location == null) {
                                    _scaffoldMessengerKey.currentState?.showSnackBar(
                                      const SnackBar(
                                        content: Text('Please set both Start and Delivery locations.'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}