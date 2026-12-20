import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'xtream_api.dart';
import 'home_page.dart';

void main() {
  runApp(const MyPlayerApp());
}

class MyPlayerApp extends StatelessWidget {
  const MyPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Player',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _server = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final p = await SharedPreferences.getInstance();
    _server.text = p.getString('server') ?? '';
    _user.text = p.getString('user') ?? '';
    _pass.text = p.getString('pass') ?? '';
  }

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    final api = XtreamApi(_server.text, _user.text, _pass.text);
    try {
      final ok = await api.login();
      if (!ok) {
        setState(() => _error = 'Login fail. Details check karo.');
      } else {
        final p = await SharedPreferences.getInstance();
        await p.setString('server', _server.text);
        await p.setString('user', _user.text);
        await p.setString('pass', _pass.text);
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => HomePage(api: api)),
        );
      }
    } catch (e) {
      setState(() => _error = 'Connect nahi hua: $e');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('My Player',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                TextField(
                  controller: _server,
                  decoration: const InputDecoration(
                    labelText: 'Server URL (http://example.com:8080)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _user,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pass,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                if (_error.isNotEmpty)
                  Text(_error, style: const TextStyle(color: Colors.redAccent)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _login,
                    child: _loading
                        ? const CircularProgressIndicator()
                        : const Text('Login'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
