import 'package:dhap_flutter_project/core/theme/app_colors.dart';
import 'package:dhap_flutter_project/data/model/task_model.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_bloc.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_event.dart';
import 'package:dhap_flutter_project/features/common/bloc/common_state.dart';
import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_bloc.dart';
import 'package:dhap_flutter_project/features/coordinator/bloc/coordinator_event.dart';
import 'package:dhap_flutter_project/features/coordinator/presentation/widgets/location_input_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../bloc/coordinator_bloc.dart';
// import '../../bloc/coordinator_event.dart';
// import '../../bloc/coordinator_state.dart';
import 'package:geocoding/geocoding.dart';


const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;
const Color inputFillColor = Colors.white;

class CreateTasksPage extends StatefulWidget {
  final Task? existingTask;
  const CreateTasksPage({super.key, this.existingTask});

  @override
  State<CreateTasksPage> createState() => _CreateTasksPageState();
}

class _CreateTasksPageState extends State<CreateTasksPage> {
  final _formKey = GlobalKey<FormState>();
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _volunteerController = TextEditingController();

  final TextEditingController _startAddressController = TextEditingController();
  final TextEditingController _deliveryAddressController = TextEditingController();

  late CommonBloc _commonBloc;

  LatLng? _startLocation;
  LatLng? _deliveryLocation;

  @override
  void initState() {
    super.initState();
    _commonBloc = context.read<CommonBloc>();
    final task = widget.existingTask;
    if (task != null) {
      _titleController.text = task.title;
      _descriptionController.text = task.description;
      _volunteerController.text = task.volunteer.toString();
      _startAddressController.text = task.startAddress;
      _deliveryAddressController.text = task.endAddress;
      _startLocation = LatLng(task.startLocation.latitude, task.startLocation.longitude);
      _deliveryLocation = LatLng(task.endLocation.latitude, task.endLocation.longitude);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _volunteerController.dispose();
    _startAddressController.dispose();
    _deliveryAddressController.dispose();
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
        setState(() {
          if (isStart) {
            _startLocation = newLocation;
          } else {
            _deliveryLocation = newLocation;
          }
        });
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

 // bool _shouldRefreshOnPop = true;

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      key: _scaffoldMessengerKey,
      child: BlocConsumer<CommonBloc, CommonState>(
        bloc: _commonBloc,
        listener: (context, state) {
          if (state is TaskCreationSuccess) {
            _scaffoldMessengerKey.currentState?.showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
                duration: const Duration(seconds: 3),
              ),
            );
            // Future.delayed(const Duration(milliseconds: 800), () {
            //   if (!mounted) return;
            //
            //   Navigator.pop(context, true);
            //
            //   if (widget.existingTask == null) {
            //     _formKey.currentState?.reset();
            //     _titleController.clear();
            //     _descriptionController.clear();
            //     _volunteerController.clear();
            //     _startAddressController.clear();
            //     _deliveryAddressController.clear();
            //     setState(() {
            //       _startLocation = null;
            //       _deliveryLocation = null;
            //     });
            //   }
            // });
            // //Navigator.pop(context, true);
          } else if (state is CommonFailure) {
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
            backgroundColor: Colors.grey[200],
            appBar: AppBar(
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(widget.existingTask != null ? Icons.edit : Icons.add_task, color: Colors.white),
                  SizedBox(width: 8.w),
                  Text(
                    widget.existingTask != null ? "Edit Task" : "Create New Task",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              backgroundColor: primaryColor,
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
                          controller: _titleController,
                          decoration: _getInputDecoration(label: 'Task Title', icon: Icons.title),
                          validator: (value) => value!.isEmpty ? 'Please enter a task title' : null,
                        ),
                        SizedBox(height: 16.h),
                        TextFormField(
                          controller: _descriptionController,
                          decoration: _getInputDecoration(label: 'Detailed Description', icon: Icons.description),
                          maxLines: 3,
                          validator: (value) => value!.isEmpty ? 'Please enter a description' : null,
                        ),
                        SizedBox(height: 16.h),
                        TextFormField(
                          controller: _volunteerController,
                          decoration: _getInputDecoration(label: 'Volunteers Needed', icon: Icons.people_alt_outlined),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty || int.tryParse(value) == null || int.parse(value) <= 0) {
                              return 'Must be a positive whole number';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 24.h),

                        LocationInputSection(
                          title: "1. Start Location ",
                          icon: Icons.upload_file,
                          addressController: _startAddressController,
                          currentLocation: _startLocation,
                          onAddressSubmitted: (address) => _setLocationFromAddress(address, true),
                          onMapTap: (point) => setState(() => _startLocation = point),
                          mapColor: Colors.lightGreen,
                          mapIcon: Icons.location_on,
                        ),
                        SizedBox(height: 24.h),

                        LocationInputSection(
                          title: "2. Delivery Location ",
                          icon: Icons.download_done,
                          addressController: _deliveryAddressController,
                          currentLocation: _deliveryLocation,
                          onAddressSubmitted: (address) => _setLocationFromAddress(address, false),
                          onMapTap: (point) => setState(() => _deliveryLocation = point),
                          mapColor: accentColor,
                          mapIcon: Icons.local_shipping,
                        ),

                        SizedBox(height: 30.h),

                        Center(
                          child: ElevatedButton.icon(
                            icon: Icon(widget.existingTask != null ? Icons.update : Icons.send),
                            label: Text(
                              widget.existingTask != null
                                  ? (state is CommonLoading ? "Updating Task..." : "Update Task")
                                  : (state is CommonLoading ? "Creating Task..." : "Create Task"),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor: Colors.white,
                              minimumSize: Size(double.infinity, 50.h),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                              elevation: 5,
                            ),
                            onPressed: state is CommonLoading
                                ? null
                                : () {
                              if (_formKey.currentState!.validate() &&
                                  _startLocation != null &&
                                  _deliveryLocation != null) {
                                if (widget.existingTask != null) {
                                  final updatedTask = Task(
                                    id: widget.existingTask!.id,
                                    title: _titleController.text,
                                    description: _descriptionController.text,
                                    volunteer: int.parse(_volunteerController.text),
                                    volunteersAccepted: widget.existingTask!.volunteersAccepted,
                                    startAddress: _startAddressController.text,
                                    endAddress: _deliveryAddressController.text,
                                    startLocation: _startLocation!,
                                    endLocation: _deliveryLocation!,
                                    status: widget.existingTask!.status,
                                  );
                                  BlocProvider.of<CoordinatorBloc>(context).add(
                                    UpdateTaskEvent(updatedTask: updatedTask),
                                  );
                                  // Navigator.pop(context, true);
                                } else {
                                  _commonBloc.add(
                                    CreateTaskEvent(
                                      title: _titleController.text,
                                      description: _descriptionController.text,
                                      volunteer: int.parse(_volunteerController.text),
                                      startLocation: _startLocation!,
                                      endLocation: _deliveryLocation!,
                                      startAddress: _startAddressController.text,
                                      endAddress: _deliveryAddressController.text,
                                    ),
                                  );
                                }
                              } else {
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

