import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:omra_track/models/group_model.dart';
import 'package:omra_track/models/user_model.dart';
import 'dart:math';

class GroupProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  GroupModel? _currentGroup;
  List<UserModel> _groupMembers = [];
  List<GroupModel> _groups = [];
  UserModel? _groupAdmin;
  bool _isLoading = false;

  GroupModel? get currentGroup => _currentGroup;
  List<UserModel> get groupMembers => _groupMembers;
  List<GroupModel> get groups => _groups;
  UserModel? get groupAdmin => _groupAdmin;
  bool get isLoading => _isLoading;

  Future<void> loadGroupData(String groupId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Charger les données du groupe
      final DocumentSnapshot groupDoc = await _firestore
          .collection('groups')
          .doc(groupId)
          .get();

      if (groupDoc.exists) {
        _currentGroup = GroupModel.fromMap(groupDoc.data() as Map<String, dynamic>);
        
        // Charger les membres du groupe
        await _loadGroupMembers();
        
        // Charger l'admin du groupe
        await _loadGroupAdmin();
      }
    } catch (e) {
      debugPrint('Erreur lors du chargement du groupe: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadGroupMembers() async {
    if (_currentGroup == null) return;

    try {
      _groupMembers.clear();
      
      for (String memberId in _currentGroup!.memberIds) {
        final DocumentSnapshot memberDoc = await _firestore
            .collection('users')
            .doc(memberId)
            .get();
        
        if (memberDoc.exists) {
          _groupMembers.add(UserModel.fromMap(memberDoc.data() as Map<String, dynamic>));
        }
      }
    } catch (e) {
      debugPrint('Erreur lors du chargement des membres: $e');
    }
  }

  Future<void> _loadGroupAdmin() async {
    if (_currentGroup == null) return;

    try {
      final DocumentSnapshot adminDoc = await _firestore
          .collection('users')
          .doc(_currentGroup!.adminId)
          .get();
      
      if (adminDoc.exists) {
        _groupAdmin = UserModel.fromMap(adminDoc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('Erreur lors du chargement de l\'admin: $e');
    }
  }

  Stream<List<UserModel>> getGroupMembersStream(String groupId) {
    return _firestore
        .collection('groups')
        .doc(groupId)
        .snapshots()
        .asyncMap((groupSnapshot) async {
      if (!groupSnapshot.exists) return <UserModel>[];
      
      final group = GroupModel.fromMap(groupSnapshot.data() as Map<String, dynamic>);
      final List<UserModel> members = [];
      
      for (String memberId in group.memberIds) {
        final memberDoc = await _firestore
            .collection('users')
            .doc(memberId)
            .get();
        
        if (memberDoc.exists) {
          members.add(UserModel.fromMap(memberDoc.data() as Map<String, dynamic>));
        }
      }
      
      return members;
    });
  }

  Future<String> createGroup({
    required String name,
    required String description,
    required String adminId,
  }) async {
    try {
      // Générer un code QR unique
      String qrCode = _generateQRCode();
      
      final GroupModel newGroup = GroupModel(
        id: '',
        name: name,
        description: description,
        adminId: adminId,
        qrCode: qrCode,
        memberIds: [adminId],
        createdAt: DateTime.now(),
      );

      final DocumentReference groupRef = await _firestore
          .collection('groups')
          .add(newGroup.toMap());

      // Mettre à jour l'ID du groupe
      await groupRef.update({'id': groupRef.id});

      // Mettre à jour l'utilisateur admin
      await _firestore
          .collection('users')
          .doc(adminId)
          .update({
        'groupId': groupRef.id,
        'isAdmin': true,
      });

      return groupRef.id;
    } catch (e) {
      debugPrint('Erreur lors de la création du groupe: $e');
      throw e;
    }
  }

  Future<bool> addMemberToGroup(String groupId, String userId) async {
    try {
      await _firestore.collection('groups').doc(groupId).update({
        'memberIds': FieldValue.arrayUnion([userId]),
      });

      await _firestore
          .collection('users')
          .doc(userId)
          .update({'groupId': groupId});

      // Recharger les membres
      await _loadGroupMembers();
      return true;
    } catch (e) {
      debugPrint('Erreur lors de l\'ajout du membre: $e');
      return false;
    }
  }

  Future<bool> removeMemberFromGroup(String groupId, String userId) async {
    try {
      await _firestore.collection('groups').doc(groupId).update({
        'memberIds': FieldValue.arrayRemove([userId]),
      });

      await _firestore
          .collection('users')
          .doc(userId)
          .update({'groupId': ''});

      // Recharger les membres
      await _loadGroupMembers();
      return true;
    } catch (e) {
      debugPrint('Erreur lors de la suppression du membre: $e');
      return false;
    }
  }

  String _generateQRCode() {
    const String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    Random random = Random();
    return String.fromCharCodes(Iterable.generate(
      8, (_) => chars.codeUnitAt(random.nextInt(chars.length))
    ));
  }

  void clearGroupData() {
    _currentGroup = null;
    _groupMembers.clear();
    _groupAdmin = null;
    notifyListeners();
  }
}

