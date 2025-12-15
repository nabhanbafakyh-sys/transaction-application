// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  void showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text("Logout"),
          content: Text("Are you sure you want to logout?"),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.setBool("loggedIn", false);
                if (!mounted) return;
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/login');
              },
              child: Text("Yes"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: Text("Settings", style: TextStyle(color: Colors.white)),
      ),

      body: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.account_balance, color: Colors.deepPurple),
              title: Text("Bank Accounts", style: TextStyle(fontSize: 18)),
              onTap: () {},
            ),
            Divider(),

            ListTile(
              leading: Icon(Icons.payment, color: Colors.blue),
              title: Text(
                "Pay with Credit / Debit Card",
                style: TextStyle(fontSize: 18),
              ),
              onTap: () {},
            ),
            Divider(),

            ListTile(
              leading: Icon(Icons.sync, color: Colors.green),
              title: Text("Bank Sync", style: TextStyle(fontSize: 18)),
              onTap: () {},
            ),
            Divider(),

            ListTile(
              leading: Icon(Icons.autorenew, color: Colors.orange),
              title: Text("Auto Pay", style: TextStyle(fontSize: 18)),
              onTap: () {},
            ),
            Divider(),

            ListTile(
              leading: Icon(Icons.language, color: Colors.teal),
              title: Text("Language", style: TextStyle(fontSize: 18)),
              onTap: () {},
            ),
            Divider(),

            ListTile(
              leading: Icon(Icons.help_outline, color: Colors.red),
              title: Text("Get Help", style: TextStyle(fontSize: 18)),
              onTap: () {},
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.logout, color: Colors.black),
              title: Text(
                "Logout",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              onTap: showLogoutDialog,
            ),
          ],
        ),
      ),
    );
  }
}
