import 'package:flutter/material.dart';

void main() => runApp(const Cart3rApp());

const red = Color(0xFFFF334B);
const bg = Color(0xFF08090C);
const panel = Color(0xFF14151B);

class Cart3rApp extends StatelessWidget {
  const Cart3rApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'CART3R VPN',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: bg,
          colorScheme: const ColorScheme.dark(primary: red, surface: panel),
        ),
        home: const Cart3rHome(),
      );
}

class Cart3rHome extends StatefulWidget {
  const Cart3rHome({super.key});

  @override
  State<Cart3rHome> createState() => _Cart3rHomeState();
}

class _Cart3rHomeState extends State<Cart3rHome> {
  final configController = TextEditingController();
  String configName = 'No configuration added';
  String message = 'Paste a WireGuard config to prepare your profile.';
  String? config;

  bool validateConfig(String text) {
    return text.contains('[Interface]') &&
        text.contains('[Peer]') &&
        text.contains('PrivateKey') &&
        text.contains('PublicKey') &&
        text.contains('Endpoint');
  }

  Future<void> addConfig() async {
    configController.text = config ?? '';
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: panel,
        title: const Text('Add WireGuard config'),
        content: SizedBox(
          width: double.maxFinite,
          child: TextField(
            controller: configController,
            minLines: 8,
            maxLines: 14,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(
              hintText: 'Paste your .conf content here',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('SAVE PROFILE'),
          ),
        ],
      ),
    );

    if (accepted != true) return;
    final text = configController.text.trim();
    if (!validateConfig(text)) {
      setState(() => message =
          'Config incomplete. Check [Interface], [Peer], PrivateKey, PublicKey and Endpoint.');
      return;
    }
    setState(() {
      config = text;
      configName = 'WireGuard profile (in memory)';
      message =
          'Profile prepared in memory. VPN tunnel is not enabled in this starter build.';
    });
  }

  @override
  void dispose() {
    configController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: bg,
          title: const Text(
            'CART3R VPN',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const AlertDialog(
                  title: Text('CART3R VPN'),
                  content: Text(
                    'VPN client starter. A valid VPN server and native tunnel integration are required. This build does not create free internet or establish a VPN tunnel yet.',
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'PRIVATE CONNECTION',
                style: TextStyle(
                    color: red, letterSpacing: 2, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Your network.\nYour control.',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: red.withOpacity(.55)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: red.withOpacity(.08),
                        border: Border.all(color: red),
                      ),
                      child: const Icon(Icons.lock_outline, size: 48, color: red),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'NOT CONNECTED',
                      style: TextStyle(
                          color: red,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: null,
                        style: FilledButton.styleFrom(backgroundColor: red),
                        child: const Text('CONNECT — NOT AVAILABLE YET'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                    color: panel, borderRadius: BorderRadius.circular(18)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'WIREGUARD PROFILE',
                      style: TextStyle(
                          color: red,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.4),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(Icons.description_outlined, color: red),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(configName,
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: addConfig,
                      icon: const Icon(Icons.paste),
                      label: const Text('PASTE .CONF'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        side: const BorderSide(color: red),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Config contains a private key. Keep it secret. Profile is held in memory only.',
                      style: TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'CART3R VPN • ANDROID STARTER 0.1',
                  style: TextStyle(
                      color: Colors.white30, fontSize: 10, letterSpacing: 1),
                ),
              ),
            ],
          ),
        ),
      );
}
