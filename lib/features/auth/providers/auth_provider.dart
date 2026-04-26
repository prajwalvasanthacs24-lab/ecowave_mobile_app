import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';

/// Authentication state manager.
class AuthProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get error => _error;

  AuthProvider() {
    _initAuthListener();
  }

  void _initAuthListener() {
    _supabase.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      if (session != null && session.user != null) {
        final user = session.user!;
        _currentUser = UserModel(
          id: user.id,
          name: user.userMetadata?['name'] as String? ?? 'Eco User',
          email: user.email ?? '',
          photoUrl: user.userMetadata?['photo_url'] as String?,
          location: 'Earth', 
        );
        _isLoggedIn = true;
      } else {
        _currentUser = null;
        _isLoggedIn = false;
      }
      notifyListeners();
    });
  }

  /// Sign in with email and password
  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (email.isEmpty || password.isEmpty) {
        _error = 'Please fill in all fields';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'An unexpected error occurred';
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// Sign up with email and password
  Future<bool> signUp(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (name.isEmpty || email.isEmpty || password.isEmpty) {
        _error = 'Please fill in all fields';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'photo_url': 'https://picsum.photos/seed/${name.hashCode}/200/200',
        },
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'An unexpected error occurred';
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// Google Sign In
  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      const webClientId = '942375534483-2ga5mrld1pkav7706q3m297t1lofvv5d.apps.googleusercontent.com';
      const iosClientId = '942375534483-tmtibrsosprm4049dij2v0o5jvnnoql0.apps.googleusercontent.com';
      
      final googleSignIn = GoogleSignIn(
        clientId: iosClientId,
        serverClientId: webClientId,
      );
      
      final googleUser = await googleSignIn.signIn();
      
      if (googleUser == null) {
        _error = 'Google Sign-In aborted by user';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        _error = 'No ID Token found';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      _isLoading = false;
      notifyListeners();
      return true;

    } on AuthException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Google Sign-In failed: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// Update user profile.
  void updateProfile({String? name, String? location, String? photoUrl}) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        name: name,
        location: location,
        photoUrl: photoUrl,
      );
      notifyListeners();
    }
  }

  /// Sign out.
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
