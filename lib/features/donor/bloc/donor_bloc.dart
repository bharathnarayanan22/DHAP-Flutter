import 'package:dhap_flutter_project/data/model/resource_model.dart';
import 'package:dhap_flutter_project/data/model/response_model.dart';
import 'package:dhap_flutter_project/data/remote/api_exception.dart';
import 'package:dhap_flutter_project/data/repository/request_repository.dart';
import 'package:dhap_flutter_project/data/repository/resource_repository.dart';
import 'package:dhap_flutter_project/data/repository/response_repository.dart';
import 'package:dhap_flutter_project/data/repository/user_repository.dart';
import 'package:dhap_flutter_project/features/donor/bloc/donor_event.dart';
import 'package:dhap_flutter_project/features/donor/bloc/donor_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final ResourceRepository _resourceRepository = ResourceRepository();
final RequestRepository _requestRepository = RequestRepository();
final ResponseRepository _responseRepository = ResponseRepository();
final UserRepository _userRepository = UserRepository();

class DonorBloc extends Bloc<DonorEvent, DonorState> {
  DonorBloc() : super(DonorInitial()) {
    on<AddResourceEvent>((event, emit) async {
      emit(DonorLoading());
      try {
        final resource = ResourceModel(
          resource: event.resource,
          quantity: event.quantity,
          address: event.address,
          donorName: event.donorName,
          location: event.location,
          resourceType: event.resourceType
        );
        if (resource.resource.isEmpty ||
            resource.quantity == 0 ||
            resource.address.isEmpty) {
          emit(const DonorFailure(error: 'All fields are required'));
          return;
        } else {
          // Safe write: server when online (donor from JWT), outbox offline.
          final String resourceId = await _resourceRepository.addResource(resource);
          debugPrint('Resource donated successfully');
          await _userRepository.addResource(resourceId, event.userEmail);
          final updatedUser = await _userRepository.getUserByEmail(event.userEmail);

          debugPrint('Updated user after resource add: ${updatedUser?.resourceIds}');
          emit(DonorSuccess(message: 'Resource Donated successfully', user: updatedUser!));
        }
      } on ApiException catch (e) {
        emit(DonorFailure(error: e.message));
      } catch (e) {
        emit(DonorFailure(error: e.toString()));
      }
    });

    on<FetchRequestsEvent>((event, emit) async {
      emit(DonorLoading());
      try {
        // Refresh from the server (best-effort), then read the local cache.
        await _requestRepository.fetchRequests();
        final allRequests = await _requestRepository.getAllRequests();

        final pendingRequests = allRequests
            .where((req) => req.status == "Pending")
            .toList();

          emit(
            FetchRequestSuccess(
              msg: "Fetched pending requests successfully",
              requests: pendingRequests,
            ),
          );
      } catch (e) {
        emit(FetchRequestFailure(error: e.toString()));
      }
    });

    on<RespondEvent>((event, emit) async {
      emit(DonorLoading());
      try {
        final response = ResponseModel(
          requestId: event.requestId,
          responderName: event.user,
          message: event.message,
          quantityProvided: event.quantityProvided,
          address: event.address,
          location: event.location,
        );
        if (response.requestId.isEmpty ||
            response.responderName.isEmpty ||
            response.message.isEmpty ||
            response.quantityProvided == 0) {
          emit(const DonorFailure(error: 'All fields are required'));
          return;
        } else {
          // Contention-sensitive: the pledge fills the request server-side,
          // so it is online-only (throws OfflineException offline).
          await _responseRepository.addResponse(response);
          debugPrint('Response created successfully');

          // Refresh so the server-computed quantityPledged / auto-Accept
          // status is reflected locally.
          await _requestRepository.fetchRequests();
          final allRequests = await _requestRepository.getAllRequests();

          final pendingRequests = allRequests
              .where((req) => req.status == "Pending")
              .toList();

          if (pendingRequests.isEmpty) {
            emit(const FetchRequestFailure(error: "No pending requests found"));
          } else {
            emit(
              FetchRequestSuccess(
                msg: "Response Submitted successfully",
                requests: pendingRequests,
              ),
            );
          }
        }
      } on ApiException catch (e) {
        emit(DonorFailure(error: e.message));
      } catch (e) {
        emit(DonorFailure(error: e.toString()));
      }
    });
  }
}
