import 'package:dhap_flutter_project/data/db/sessiondb_helper.dart';
import 'package:dhap_flutter_project/data/model/user_model.dart';
import 'package:dhap_flutter_project/data/remote/auth_api_service.dart';
import 'package:dhap_flutter_project/data/repository/user_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';

final UserRepository _userRepository = UserRepository();
final AuthApiService _authApi = AuthApiService();

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  bool _isLoginMode = true;

  AuthBloc() : super(const AuthModeState(isLogin: true)) {

    on<ToggleAuthMode>((event, emit) {
      _isLoginMode = !_isLoginMode;
      emit(AuthModeState(isLogin: _isLoginMode));
      debugPrint("Auth Mode: $_isLoginMode");
    });

    on<LoginSubmitted>((event, emit) async {
      emit(AuthLoading());

      try {
        final res = await _authApi.login(event.email, event.password);

        // Persist the session FIRST so the authenticated client can attach
        // the bearer token to the /auth/me call below.
        final sessionHelper = SessionDbHelper();
        await sessionHelper.saveSession(res.email, res.normalizedRole,
            token: res.token, refreshToken: res.refreshToken, userId: res.id);

        // Hydrate the full profile from the server. Fall back to the local
        // DB (or a minimal user) if /auth/me is unreachable, so role-based
        // routing still works.
        User user;
        try {
          user = await _authApi.me(password: event.password);
        } on ApiException {
          final existing = await _userRepository.getUserByEmail(res.email);
          user = existing != null
              ? existing.copyWith(id: res.id, role: res.normalizedRole)
              : User(
                  id: res.id,
                  name: '',
                  email: res.email,
                  password: event.password,
                  mobile: '',
                  addressLine: '',
                  city: '',
                  country: '',
                  pincode: '',
                  role: res.normalizedRole,
                );
        }

        // Keep the local Couchbase DB in sync for downstream features.
        await _userRepository.addUser(user);

        emit(AuthSuccess(message: "Login Successful", user: user));
      } on AuthApiException catch (e) {
        emit(AuthFailure(error: e.message));
      } catch (e) {
        emit(const AuthFailure(error: "Something went wrong. Please try again."));
      }
    });

    on<SignupSubmitted>((event, emit) async {
      emit(AuthLoading());

      try {
        final res = await _authApi.register(
          name: event.name,
          email: event.email,
          password: event.password,
          mobile: event.mobile,
          addressLine: event.addressLine,
          city: event.city,
          country: event.country,
          pincode: event.pincode,
          role: event.role,
        );

        // We have the full profile from the form; persist it locally and use
        // the role echoed back by the server (normalized to app casing).
        final newUser = User(
          id: res.id.isNotEmpty ? res.id : null,
          name: event.name,
          email: event.email,
          password: event.password,
          mobile: event.mobile,
          addressLine: event.addressLine,
          city: event.city,
          country: event.country,
          pincode: event.pincode,
          role: res.normalizedRole.isNotEmpty ? res.normalizedRole : event.role,
        );

        await _userRepository.addUser(newUser);

        final sessionHelper = SessionDbHelper();
        await sessionHelper.saveSession(newUser.email, newUser.role,
            token: res.token, refreshToken: res.refreshToken, userId: res.id);

        emit(AuthSuccess(message: "Signup successful", user: newUser));
      } on AuthApiException catch (e) {
        emit(AuthFailure(error: e.message));
      } catch (e) {
        emit(const AuthFailure(error: "Something went wrong. Please try again."));
      }
    });

  }
}
