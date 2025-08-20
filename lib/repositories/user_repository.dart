import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';

class UserRepository {
  final _usersRef = FirebaseFirestore.instance.collection('users');
  final _auth = FirebaseAuth.instance;

  Future<void> createUserProfile(UserProfile profile) async {
    await _usersRef.doc(profile.id).set(profile.toMap());
  }

  Future<UserProfile?> getUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _usersRef.doc(user.uid).get();
    if (!doc.exists) return null;

    return UserProfile.fromMap(doc.id, doc.data()!);
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    await _usersRef.doc(profile.id).update(profile.toMap());
  }

  Stream<UserProfile?> getUserProfileStream() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);

    return _usersRef.doc(user.uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserProfile.fromMap(doc.id, doc.data()!);
    });
  }
}
