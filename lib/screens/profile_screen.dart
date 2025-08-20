import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';
import '../providers/user_provider.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfileAsync = ref.watch(userProfileStreamProvider);
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Mi Perfil', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Editar perfil',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => const EditProfileScreen(),
              ));
            },
          ),
        ],
      ),
      body: userProfileAsync.when(
        data: (profile) {
          // Si no existe perfil, crear uno básico con datos de Firebase Auth
          if (profile == null && currentUser != null) {
            final basicProfile = UserProfile(
              id: currentUser.uid,
              nombre: currentUser.displayName?.split(' ').first ?? 'Usuario',
              apellido: currentUser.displayName?.split(' ').skip(1).join(' ') ?? '',
              email: currentUser.email ?? '',
              fechaRegistro: currentUser.metadata.creationTime ?? DateTime.now(),
            );
            
            // Crear perfil en Firestore
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(userRepositoryProvider).createUserProfile(basicProfile);
            });
            
            return _buildProfileContent(basicProfile);
          }
          
          return profile != null 
              ? _buildProfileContent(profile)
              : const Center(child: Text('No se pudo cargar el perfil'));
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildProfileContent(UserProfile profile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con avatar
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.blueAccent,
                    child: Text(
                      '${profile.nombre.isNotEmpty ? profile.nombre[0] : 'U'}${profile.apellido.isNotEmpty ? profile.apellido[0] : ''}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${profile.nombre} ${profile.apellido}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          profile.email,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Información personal
          const Text(
            'Información Personal',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          _buildInfoCard(Icons.person, 'Nombre completo', '${profile.nombre} ${profile.apellido}'),
          _buildInfoCard(Icons.email, 'Correo electrónico', profile.email),
          _buildInfoCard(Icons.phone, 'Teléfono', profile.telefono ?? 'No especificado'),
          _buildInfoCard(Icons.location_on, 'Dirección', profile.direccion ?? 'No especificado'),
          _buildInfoCard(Icons.location_city, 'Ciudad', profile.ciudad ?? 'No especificado'),
          _buildInfoCard(
            Icons.calendar_today, 
            'Miembro desde', 
            '${profile.fechaRegistro.day}/${profile.fechaRegistro.month}/${profile.fechaRegistro.year}'
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String title, String value) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: Colors.blueAccent),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(value),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
