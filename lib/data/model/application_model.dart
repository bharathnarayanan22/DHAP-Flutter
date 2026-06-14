import 'package:dhap_flutter_project/core/util/json_mappers.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class CoordinatorApplication {
  final String id;
  final String email;
  final String message;
  final String status;
  final DateTime submittedAt;

  /// Server id of the applying user.
  final String userId;

  CoordinatorApplication({
    String? id,
    required this.email,
    required this.message,
    this.status = 'pending',
    DateTime? submittedAt,
    this.userId = '',
  }) : submittedAt = submittedAt ?? DateTime.now(),
       id = id ?? uuid.v4();

  /// Maps the backend `ApplicationResponse` (SCREAMING status) onto the
  /// local representation (lowercase status, as the UI compares).
  factory CoordinatorApplication.fromJson(Map<String, dynamic> json) =>
      CoordinatorApplication(
        id: (json['id'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        message: (json['message'] ?? '') as String,
        status:
            applicationStatusFromApi((json['status'] ?? 'PENDING') as String),
        submittedAt:
            DateTime.tryParse((json['submittedAt'] ?? '') as String) ??
                DateTime.now(),
        userId: (json['userId'] ?? '') as String,
      );

  /// Body for `POST /applications` — identity comes from the JWT.
  Map<String, dynamic> toCreateJson() => {'message': message};
}
