import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:omra_track/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final User? firebaseUser = _auth.currentUser;
      if (firebaseUser != null) {
        await _loadUserData(firebaseUser.uid);
      }
    } catch (e) {
      debugPrint('Erreur lors de la vérification du statut d\'authentification: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (result.user != null) {
        await _loadUserData(result.user!.uid);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('Erreur lors de la connexion: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (result.user != null) {
        // Créer le profil utilisateur dans Firestore
        final UserModel newUser = UserModel(
          id: result.user!.uid,
          name: name,
          email: email,
          phone: phone,
          groupId: '',
        );

        await _firestore
            .collection('users')
            .doc(result.user!.uid)
            .set(newUser.toMap());

        _currentUser = newUser;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('Erreur lors de l\'inscription: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> _loadUserData(String userId) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userId)
          .get();

      if (doc.exists) {
        _currentUser = UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('Erreur lors du chargement des données utilisateur: $e');
    }
  }

  Future<bool> updateUserLocation(double latitude, double longitude) async {
    if (_currentUser == null) return false;

    try {
      await _firestore
          .collection('users')
          .doc(_currentUser!.id)
          .update({
        'latitude': latitude,
        'longitude': longitude,
        'lastLocationUpdate': DateTime.now().millisecondsSinceEpoch,
      });

      _currentUser = _currentUser!.copyWith(
        latitude: latitude,
        longitude: longitude,
        lastLocationUpdate: DateTime.now(),
      );
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Erreur lors de la mise à jour de la localisation: $e');
      return false;
    }
  }

  Future<bool> joinGroup(String groupCode) async {
    if (_currentUser == null) return false;

    try {
      // Rechercher le groupe par code QR
      final QuerySnapshot groupQuery = await _firestore
          .collection('groups')
          .where('qrCode', isEqualTo: groupCode)
          .limit(1)
          .get();

      if (groupQuery.docs.isEmpty) {
        return false; // Groupe non trouvé
      }

      final String groupId = groupQuery.docs.first.id;

      // Ajouter l'utilisateur au groupe
      await _firestore.collection('groups').doc(groupId).update({
        'memberIds': FieldValue.arrayUnion([_currentUser!.id]),
      });

      // Mettre à jour l'utilisateur
      await _firestore
          .collection('users')
          .doc(_currentUser!.id)
          .update({'groupId': groupId});

      _currentUser = _currentUser!.copyWith(groupId: groupId);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Erreur lors de la jointure du groupe: $e');
      return false;
    }
  }
}

