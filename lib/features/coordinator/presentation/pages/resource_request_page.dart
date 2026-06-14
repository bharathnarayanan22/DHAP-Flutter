import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_bloc.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_event.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_state.dart';
// import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_bloc.dart';
// import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_state.dart';
// import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_event.dart';
import 'package:dhap_flutter_project/features/coordinator/presentation/widgets/location_input_section.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';


const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;
const Color inputFillColor = Colors.white;

class ResourceRequestPage extends StatefulWidget {
  const ResourceRequestPage({super.key});

  @override
  State<ResourceRequestPage> createState() => _ResourceRequestPageState();
}

class _ResourceRequestPageState extends State<ResourceRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  final TextEditingController _resourceController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  late CommonBloc _commonBloc;

  LatLng? _location;

  @override
  void initState() {
    super.initState();
    _commonBloc = context.read<CommonBloc>();
  }

  @override
  void dispose() {
    _resourceController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  InputDecoration _getInputDecoration({required String label, required IconData icon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: primaryColor, fontWeight: FontWeight.w500),
      // Don't float the label — on this white-field/dark-form layout it lands on
      // the fill/background seam and gets clipped. Keep it as an in-field
      // placeholder (dark on white) that hides once the user types.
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
    return ScaffoldMessenger(
      key: _scaffoldMessengerKey,
      child: BlocConsumer<CommonBloc, CommonState>(
        bloc: _commonBloc,
        listener: (context, state) {
          if(state is RequestSuccess){
            _scaffoldMessengerKey.currentState?.showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
                duration: const Duration(seconds: 3),
              ),
            );
            // Future.delayed(const Duration(seconds: 2), () {
            //   if (!mounted) return;
            //
            //   Navigator.pop(context, true);
            //   _formKey.currentState?.reset();
            //   _resourceController.clear();
            //   _quantityController.clear();
            //   _descriptionController.clear();
            //   _addressController.clear();
            //   setState(() {
            //     _location = null;
            //   });
           // });
          } else if(state is CommonFailure){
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
                  Icon(Icons.request_page, color: Colors.white,
                      size: 24.r),
                  SizedBox(width: 8.w),
                  const Text(
                    "Request Resources",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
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
                        TextFormField(
                          controller: _descriptionController,
                          decoration: _getInputDecoration(label: 'Description', icon: Icons.description),
                          maxLines: 3,
                          validator: (value) => value!.isEmpty ? 'Please enter a Description' : null,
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
                              state is CommonLoading ? "Requesting..." : "Send Request",
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor: Colors.white,
                              minimumSize: Size(double.infinity, 50.h),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                              elevation: 5,
                            ),
                            onPressed: state is CommonLoading ? null : () {
                              if (_formKey.currentState!.validate() && _location != null) {
                                _commonBloc.add(
                                CreateResourceRequestEvent(
                                    resource: _resourceController.text,
                                    description: _descriptionController.text,
                                    quantity: int.parse(_quantityController.text),
                                    location: _location!,
                                    address: _addressController.text,
                                  ),
                                );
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
    );
  }
}