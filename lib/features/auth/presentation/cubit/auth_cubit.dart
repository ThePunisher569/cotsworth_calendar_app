import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/auth_repository.dart';
import '../../domain/auth_user.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
    this._repo, {
    this.messageAutoHideDuration = const Duration(seconds: 4),
    this.verificationPollInterval = const Duration(seconds: 4),
    this.maxVerificationPolls = 75,
  }) : super(_initialState(_repo)) {
    _authSub = _repo.authStateChanges().listen(_onFirebaseAuthChanged);
  }

  final AuthRepository _repo;
  final Duration messageAutoHideDuration;
  final Duration verificationPollInterval;
  final int maxVerificationPolls;
  late final StreamSubscription<AuthUser?> _authSub;
  Timer? _messageTimer;
  Timer? _verificationPollTimer;
  int _verificationPollCount = 0;
  bool _checkingVerification = false;
  bool _suppressAuthStream = false;

  @override
  void emit(AuthState state) {
    _messageTimer?.cancel();
    final hasMessage = switch (state) {
      AuthUnauthenticated(:final infoMessage, :final errorMessage) =>
        infoMessage != null || errorMessage != null,
      AuthAuthenticated(:final infoMessage, :final errorMessage) =>
        infoMessage != null || errorMessage != null,
    };
    super.emit(state);
    if (hasMessage && messageAutoHideDuration > Duration.zero) {
      _messageTimer = Timer(messageAutoHideDuration, () {
        if (!isClosed) clearMessages();
      });
    }
  }

  static AuthState _initialState(AuthRepository repo) {
    final current = repo.getCurrentUser();
    return current != null
        ? AuthAuthenticated(current)
        : const AuthUnauthenticated();
  }

  bool get isFirebaseAvailable => _repo.isFirebaseAvailable;

  void _onFirebaseAuthChanged(AuthUser? firebaseUser) {
    if (_suppressAuthStream) return;
    if (firebaseUser != null) {
      final current = state;
      if (current is AuthAuthenticated && current.user == firebaseUser) {
        return;
      }
      emit(AuthAuthenticated(firebaseUser));
      return;
    }
    // Keep active local Temp Guest session intact when Firebase emits null.
    final current = state;
    if (current is AuthAuthenticated && !current.user.isGuest) {
      _stopVerificationListener();
      emit(const AuthUnauthenticated());
    }
  }

  void clearMessages() {
    final current = state;
    if (current is AuthUnauthenticated) {
      emit(AuthUnauthenticated(isLoading: current.isLoading));
    } else if (current is AuthAuthenticated) {
      emit(
        AuthAuthenticated(
          current.user,
          isLoading: current.isLoading,
          isVerifyingEmail: current.isVerifyingEmail,
        ),
      );
    }
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (username.trim().isEmpty || password.isEmpty) {
      emit(
        const AuthUnauthenticated(
          errorMessage: 'Please enter both username/email and password.',
        ),
      );
      return;
    }

    emit(const AuthUnauthenticated(isLoading: true));
    try {
      final user = await _repo.signIn(username: username, password: password);
      if (user == null) {
        emit(
          const AuthUnauthenticated(
            errorMessage: 'Invalid credentials. Use: Guest / guest',
          ),
        );
        return;
      }
      emit(AuthAuthenticated(user));
    } on AuthException catch (e) {
      emit(AuthUnauthenticated(errorMessage: e.message));
    } catch (_) {
      emit(
        const AuthUnauthenticated(
          errorMessage: 'Sign-in failed. Please try again.',
        ),
      );
    }
  }

  Future<bool> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    emit(const AuthUnauthenticated(isLoading: true));
    _suppressAuthStream = true;
    try {
      final user = await _repo.registerWithEmail(
        displayName: displayName,
        email: email,
        password: password,
      );
      emit(AuthAuthenticated(user));
      return true;
    } on AuthException catch (e) {
      emit(AuthUnauthenticated(errorMessage: e.message));
      return false;
    } catch (_) {
      emit(
        const AuthUnauthenticated(
          errorMessage: 'Could not create account. Please try again.',
        ),
      );
      return false;
    } finally {
      _suppressAuthStream = false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    emit(const AuthUnauthenticated(isLoading: true));
    try {
      await _repo.sendPasswordResetEmail(email);
      emit(
        AuthUnauthenticated(
          infoMessage:
              'Password reset email sent to ${email.trim()}. Check your inbox.',
        ),
      );
      return true;
    } on AuthException catch (e) {
      emit(AuthUnauthenticated(errorMessage: e.message));
      return false;
    } catch (_) {
      emit(
        const AuthUnauthenticated(
          errorMessage: 'Failed to send password reset email.',
        ),
      );
      return false;
    }
  }

  Future<void> sendVerificationEmail() async {
    final current = state;
    if (current is! AuthAuthenticated || current.user.isGuest) return;
    emit(
      AuthAuthenticated(
        current.user,
        isLoading: true,
        isVerifyingEmail: current.isVerifyingEmail,
      ),
    );
    try {
      await _repo.sendEmailVerification();
      if (isClosed) return;
      final latest = state;
      final activeUser = latest is AuthAuthenticated
          ? latest.user
          : current.user;
      emit(
        AuthAuthenticated(
          activeUser,
          isVerifyingEmail: !activeUser.emailVerified,
          infoMessage: activeUser.emailVerified
              ? 'Email is already verified.'
              : 'Verification email sent to ${activeUser.email}. Listening for confirmation...',
        ),
      );
      if (!activeUser.emailVerified) {
        _startVerificationListener();
      }
    } on AuthException catch (e) {
      emit(
        AuthAuthenticated(
          current.user,
          isVerifyingEmail: current.isVerifyingEmail,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        AuthAuthenticated(
          current.user,
          isVerifyingEmail: current.isVerifyingEmail,
          errorMessage: 'Could not send verification email.',
        ),
      );
    }
  }

  void _startVerificationListener() {
    _verificationPollTimer?.cancel();
    _verificationPollCount = 0;
    if (verificationPollInterval <= Duration.zero) return;
    _verificationPollTimer = Timer.periodic(
      verificationPollInterval,
      (_) => checkEmailVerificationNow(),
    );
  }

  void _stopVerificationListener() {
    _verificationPollTimer?.cancel();
    _verificationPollTimer = null;
    _verificationPollCount = 0;
  }

  /// Checks Firebase in the background for email verification confirmation and
  /// updates state + stops the listener once verified.
  Future<void> checkEmailVerificationNow() async {
    if (isClosed || _checkingVerification) return;
    final current = state;
    if (current is! AuthAuthenticated ||
        current.user.isGuest ||
        current.user.emailVerified) {
      _stopVerificationListener();
      return;
    }

    _checkingVerification = true;
    _verificationPollCount++;
    try {
      final refreshed = await _repo.reloadUser();
      if (isClosed) return;
      final latest = state;
      if (latest is! AuthAuthenticated || latest.user.isGuest) {
        _stopVerificationListener();
        return;
      }

      if (refreshed == null) {
        _stopVerificationListener();
        emit(const AuthUnauthenticated());
        return;
      }

      if (refreshed.emailVerified) {
        _stopVerificationListener();
        emit(
          AuthAuthenticated(
            refreshed,
            isVerifyingEmail: false,
            infoMessage: 'Email verified! Your account status is now Verified.',
          ),
        );
        return;
      }

      if (_verificationPollCount >= maxVerificationPolls) {
        _stopVerificationListener();
        if (latest.isVerifyingEmail) {
          emit(
            AuthAuthenticated(
              latest.user,
              isLoading: latest.isLoading,
              isVerifyingEmail: false,
            ),
          );
        }
      }
    } catch (_) {
      // Transient offline / network errors should not break background polling.
    } finally {
      _checkingVerification = false;
    }
  }

  Future<bool> updateDisplayName(String displayName) async {
    final current = state;
    if (current is! AuthAuthenticated) return false;
    emit(AuthAuthenticated(current.user, isLoading: true));
    _suppressAuthStream = true;
    try {
      final updated = await _repo.updateProfile(displayName: displayName);
      emit(
        AuthAuthenticated(
          updated,
          infoMessage: 'Profile updated successfully.',
        ),
      );
      return true;
    } on AuthException catch (e) {
      emit(AuthAuthenticated(current.user, errorMessage: e.message));
      return false;
    } catch (_) {
      emit(
        AuthAuthenticated(
          current.user,
          errorMessage: 'Could not update profile.',
        ),
      );
      return false;
    } finally {
      _suppressAuthStream = false;
    }
  }

  Future<void> refreshProfile() async {
    final current = state;
    if (current is! AuthAuthenticated || current.user.isGuest) return;
    emit(AuthAuthenticated(current.user, isLoading: true));
    try {
      final refreshed = await _repo.reloadUser();
      if (refreshed != null) {
        emit(
          AuthAuthenticated(
            refreshed,
            infoMessage: refreshed.emailVerified
                ? 'Account verification confirmed.'
                : 'Account synced.',
          ),
        );
      } else {
        emit(const AuthUnauthenticated());
      }
    } on AuthException catch (e) {
      emit(AuthAuthenticated(current.user, errorMessage: e.message));
    } catch (_) {
      emit(
        AuthAuthenticated(
          current.user,
          errorMessage: 'Could not refresh account status.',
        ),
      );
    }
  }

  Future<void> sendPasswordResetForCurrentUser() async {
    final current = state;
    if (current is! AuthAuthenticated || current.user.email == null) return;
    emit(AuthAuthenticated(current.user, isLoading: true));
    try {
      await _repo.sendPasswordResetEmail(current.user.email!);
      emit(
        AuthAuthenticated(
          current.user,
          infoMessage: 'Password reset link sent to ${current.user.email}.',
        ),
      );
    } on AuthException catch (e) {
      emit(AuthAuthenticated(current.user, errorMessage: e.message));
    } catch (_) {
      emit(
        AuthAuthenticated(
          current.user,
          errorMessage: 'Could not send password reset link.',
        ),
      );
    }
  }

  Future<bool> deleteAccount({String? currentPassword}) async {
    final current = state;
    if (current is! AuthAuthenticated) return false;
    _stopVerificationListener();
    emit(AuthAuthenticated(current.user, isLoading: true));
    _suppressAuthStream = true;
    try {
      await _repo.deleteAccount(currentPassword: currentPassword);
      emit(
        const AuthUnauthenticated(
          infoMessage: 'Your account has been permanently deleted.',
        ),
      );
      return true;
    } on AuthException catch (e) {
      emit(AuthAuthenticated(current.user, errorMessage: e.message));
      return false;
    } catch (_) {
      emit(
        AuthAuthenticated(
          current.user,
          errorMessage: 'Failed to delete account. Please try again.',
        ),
      );
      return false;
    } finally {
      _suppressAuthStream = false;
    }
  }

  Future<void> loginAsGuest() async {
    await login(
      username: AuthRepository.tempGuestUsername,
      password: AuthRepository.tempGuestPassword,
    );
  }

  Future<void> logout() async {
    _stopVerificationListener();
    await _repo.signOut();
    emit(const AuthUnauthenticated());
  }

  @override
  Future<void> close() async {
    _stopVerificationListener();
    _messageTimer?.cancel();
    await _authSub.cancel();
    return super.close();
  }
}
