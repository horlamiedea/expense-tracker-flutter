import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import '../screens/auth_screen.dart';
import '../theme/theme_notifier.dart';
import '../models/user_model.dart'; // Import the User model

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService _apiService = ApiService();
  Future<User>? _userDetailsFuture;

  @override
  void initState() {
    super.initState();
    _userDetailsFuture = _fetchUserDetails();
  }

  Future<User> _fetchUserDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? '';
    final response = await _apiService.getUserDetails(token);
    return User.fromJson(response);
  }

  // Handles user logout by removing the token and navigating to the AuthScreen.
  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('accessToken');
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AuthScreen()),
        (Route<dynamic> route) => false, // This removes all previous routes.
      );
    }
  }

  // Initiates the Gmail authorization flow by opening the URL from the backend.
  Future<void> _authorizeGmail(BuildContext context) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? '';

    try {
      final response = await _apiService.authorizeGmail(token);
      final authUrl = Uri.parse(response['authorization_url']);
      if (await canLaunchUrl(authUrl)) {
        await launchUrl(authUrl, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Could not launch $authUrl');
      }
    } on ApiException catch (e) {
      scaffoldMessenger.showSnackBar(SnackBar(content: Text('API Error: ${e.message}'), backgroundColor: Colors.red));
    } catch (e) {
      scaffoldMessenger.showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Access the ThemeNotifier to control dark/light mode.
    final themeNotifier = Provider.of<ThemeNotifier>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // User details card
          FutureBuilder<User>(
            future: _userDetailsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasData) {
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(snapshot.data!.username.substring(0, 1).toUpperCase()),
                    ),
                    title: Text(snapshot.data!.username, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(snapshot.data!.email),
                  ),
                );
              }
              return const SizedBox.shrink(); // Hide if there's an error or no data
            },
          ),
          const SizedBox(height: 24),

          // Settings Section
          Text('Settings', style: Theme.of(context).textTheme.titleMedium),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  value: themeNotifier.themeMode == ThemeMode.dark,
                  onChanged: (value) {
                    themeNotifier.toggleTheme();
                  },
                  secondary: Icon(
                    themeNotifier.themeMode == ThemeMode.dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.sync),
                  title: const Text('Authorize Gmail'),
                  onTap: () => _authorizeGmail(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Logout Button
          Card(
            color: Colors.red.withOpacity(0.1),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              onTap: () => _logout(context),
            ),
          ),
        ],
      ),
    );
  }
}
