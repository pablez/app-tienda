import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile.dart';
import '../repositories/user_repository.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

final userProfileStreamProvider = StreamProvider<UserProfile?>((ref) {
  final repo = ref.watch(userRepositoryProvider);
  return repo.getUserProfileStream();
});

final userProfileProvider = FutureProvider<UserProfile?>((ref) {
  final repo = ref.watch(userRepositoryProvider);
  return repo.getUserProfile();
});
