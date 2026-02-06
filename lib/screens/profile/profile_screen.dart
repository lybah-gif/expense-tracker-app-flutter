import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../models/user_model.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';
import '../../utils/app_theme.dart';
import 'dart:developer' as developer;
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  final AuthService _authService = AuthService();
  AppUser? _user;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      developer.log("ProfileScreen: Loading user data...");
      final user = await _userService.getUserData();
      if (mounted) {
        setState(() {
          _user = user;
          _isLoading = false;
        });
        developer.log("ProfileScreen: User data loaded successfully: ${_user?.name}");
      }
    } catch (e) {
      developer.log("ProfileScreen: Error loading user data: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = "Failed to load profile. Please try again.";
        });
      }
    }
  }

  void _navigateToEditProfile() async {
    developer.log("ProfileScreen: Edit button pressed");
    
    AppUser? userToEdit = _user;
    if (userToEdit == null) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        userToEdit = AppUser(uid: currentUser.uid, email: currentUser.email ?? '');
      }
    }

    if (userToEdit != null) {
      final updated = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EditProfileScreen(user: userToEdit!),
        ),
      );
      if (updated == true) {
        _loadUserData();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.secondary,
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
            onPressed: _navigateToEditProfile,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadUserData,
        color: AppTheme.primary,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                      ),
                    
                    // Profile Header
                    Center(
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppTheme.primary, width: 2),
                            ),
                            child: const CircleAvatar(
                              radius: 50,
                              backgroundColor: AppTheme.primary,
                              child: Icon(Icons.person, size: 60, color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            (_user?.name.isEmpty ?? true) ? "No Name Set" : _user!.name,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _user?.email ?? "No Email",
                            style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 40),

                    // Information List
                    _buildInfoCard(Icons.person_outline, "Full Name", _user?.name.isEmpty ?? true ? "Not set" : _user!.name),
                    _buildInfoCard(Icons.email_outlined, "Email Address", _user?.email ?? "Not set"),
                    _buildInfoCard(Icons.phone_outlined, "Phone Number", _user?.phoneNumber.isEmpty ?? true ? "Not set" : _user!.phoneNumber),
                    
                    const SizedBox(height: 48),

                    // Logout Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF8787).withOpacity(0.1),
                          foregroundColor: const Color(0xFFFF8787),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: Color(0xFFFF8787), width: 1),
                          ),
                        ),
                        onPressed: () {
                          _authService.logout();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                            (route) => false,
                          );
                        },
                        child: const Text("Logout", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.primary, size: 22),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 15)),
            ],
          ),
        ],
      ),
    );
  }
}
