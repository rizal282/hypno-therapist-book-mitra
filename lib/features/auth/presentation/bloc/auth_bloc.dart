import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- Events ---
abstract class AuthEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class LogoutRequested extends AuthEvent {}

class AuthGoogleLoginRequested extends AuthEvent {}

class AuthGoogleLogoutRequested extends AuthEvent {}


// --- States ---
abstract class AuthState extends Equatable {
  @override
  List<Object> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState {
  final User user;
  AuthAuthenticated(this.user);
}
class AuthFailure extends AuthState {
  final String message;
  AuthFailure(this.message);
}

// --- BLoC ---
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthBloc() : super(AuthInitial()) {
    on<AuthCheckRequested>((event, emit) {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthInitial());
      }
    });

    on<AuthGoogleLoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        // final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

        await _googleSignIn.initialize(
          serverClientId:
              '691132595156-5ekj52hq76c1rvhhjtrc7dcbf7ugi8s8.apps.googleusercontent.com',
        );

        final completer = Completer<User?>();
        bool blocked = false;

        final sub = _googleSignIn.authenticationEvents.listen(
          (event) async {
            final user = await _handleAuthenticationEvent(event);
            if (user == null) {
              completer.complete(null);
              return;
            }

            // Cegah akun yang sudah terdaftar sebagai customer (app HypnoBook)
            // login sebagai mitra terapis.
            final customerDoc =
                await _firestore.collection('users').doc(user.uid).get();
            if (customerDoc.exists) {
              await _firebaseAuth.signOut();
              await _googleSignIn.signOut();
              blocked = true;
              emit(AuthFailure(
                'Akun ini sudah terdaftar sebagai customer di HypnoBook. '
                'Gunakan akun Google lain untuk masuk sebagai mitra terapis.',
              ));
              completer.complete(null);
              return;
            }

            // Buat profil terapis hanya sekali (saat pertama kali login),
            // dan belum ditandai lengkap — supaya tidak langsung tampil di
            // daftar terapis publik sebelum mitra mengisi profilnya sendiri.
            final therapistDocRef =
                _firestore.collection('therapists').doc(user.uid);
            final existingTherapist = await therapistDocRef.get();
            if (!existingTherapist.exists) {
              await therapistDocRef.set({
                'name': user.displayName ?? '',
                'mitraId': user.uid,
                'email': user.email ?? '',
                'isProfileComplete': false,
              });
            }

            emit(AuthAuthenticated(user));
            completer.complete(user);
          },
          onError: (err) {
            completer.complete(null);
          },
        );

        _googleSignIn.attemptLightweightAuthentication();

        final googleUser = await completer.future;
        if (googleUser == null && !blocked) {
          emit(AuthInitial());
        }
        await sub.cancel();
      } catch (e) {
        emit(AuthFailure(e.toString()));
      }
    });

    on<AuthGoogleLogoutRequested>((event, emit) async {
      emit(AuthLoading());
      await _firebaseAuth.signOut();
      await _googleSignIn.signOut();
      emit(AuthInitial());
    });

    on<LogoutRequested>((event, emit) async {
      await _firebaseAuth.signOut();
      emit(AuthInitial());
    });
  }

  Future<User?> _handleAuthenticationEvent(
    GoogleSignInAuthenticationEvent event,
  ) async {
    final GoogleSignInAccount? user = switch (event) {
      GoogleSignInAuthenticationEventSignIn() => event.user,
      GoogleSignInAuthenticationEventSignOut() => null,
    };

    // final GoogleSignInClientAuthorization? authorization = await user?.authorizationClient.authorizationForScopes(_scopes);

    if (user == null) return null;

    final GoogleSignInAuthentication googleSignInAuthentication =
        user.authentication;

    final AuthCredential authCredential = GoogleAuthProvider.credential(
      idToken: googleSignInAuthentication.idToken,
      // accessToken: authorization!.accessToken
    );

    final currentUser = await _firebaseAuth.signInWithCredential(authCredential);

    return currentUser.user;
  }
}