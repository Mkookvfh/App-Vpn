import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_wireguard_tunnel/flutter_wireguard_tunnel.dart';

void main() => runApp(const Cart3rApp());

const red = Color(0xFFFF334B);
const bg = Color(0xFF08090C);
const panel = Color(0xFF14151B);
const tunnel = WireGuardTunnel();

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
  String message = 'Add a WireGuard .conf profile to connect to your server.';
  String? config;
  bool connected = false;
  bool connecting = false;

  Future<void> addConfig() async {
    if (connected || connecting) {
      setState(() => message = 'Disconnect the tunnel before changing profiles.');
      return;
    }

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

    if (accepted != true || !mounted) return;
    final text = configController.text.trim();
    try {
      final parsed = WireGuardConfig.parse(text);
      final problem = parsed.validate();
      if (problem != null) throw FormatException(problem);
      setState(() {
        config = text;
        configName = 'WireGuard profile (memory only)';
        message = 'Profile ready. Tap Connect and approve the Android VPN prompt.';
      });
    } on FormatException catch (error) {
      setState(() => message = 'Config not ready: ${error.message}');
    }
  }

  Future<void> importConfig() async {
    if (connected || connecting) {
      setState(() => message = 'Disconnect the tunnel before changing profiles.');
      return;
    }
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['conf'],
        withData: true,
      );
      if (result == null || result.files.isEmpty || !mounted) return;
      final file = result.files.single;
      if (file.size > 64 * 1024) {
        setState(() => message = 'Config file is too large (maximum 64 KB).');
        return;
      }
      final bytes = file.bytes;
      if (bytes == null) {
        setState(() => message = 'Could not read the selected config file.');
        return;
      }
      final text = utf8.decode(bytes).replaceFirst('\uFEFF', '').trim();
      final parsed = WireGuardConfig.parse(text);
      final problem = parsed.validate();
      if (problem != null) throw FormatException(problem);
      setState(() {
        config = text;
        configName = file.name;
        message = 'Profile imported. Tap Connect and approve the Android VPN prompt.';
      });
    } on FormatException catch (error) {
      if (mounted) setState(() => message = 'Config not ready: \${error.message}');
    } catch (_) {
      if (mounted) setState(() => message = 'Could not import that .conf file.');
    }
  }

  Future<void> toggleConnection() async {
    if (connecting) return;
    if (!connected && config == null) {
      setState(() => message = 'Add an authorized WireGuard .conf profile first.');
      return;
    }

    setState(() {
      connecting = true;
      message = connected ? 'Stopping the VPN tunnel…' : 'Preparing the VPN tunnel…';
    });

    try {
      if (connected) {
        await tunnel.stop();
        if (mounted) {
          setState(() {
            connected = false;
            message = 'VPN tunnel disconnected.';
          });
        }
      } else {
        final profile = WireGuardConfig.parse(config!);
        final permitted = await tunnel.prepare();
        if (!permitted) {
          if (mounted) {
            setState(() => message = 'VPN permission was not approved.');
          }
          return;
        }

        await tunnel.start(profile);
        final state = await tunnel.state();
        if (state != WireGuardState.up) {
          throw const WireGuardException('failed', 'The tunnel did not start.');
        }
        if (mounted) {
          setState(() {
            connected = true;
            message =
                'Tunnel started. The server must accept this profile for traffic to pass.';
          });
        }
      }
    } on WireGuardException catch (error) {
      if (mounted) setState(() => message = 'VPN error: ${error.message}');
    } on FormatException catch (error) {
      if (mounted) setState(() => message = 'Config error: ${error.message}');
    } catch (_) {
      if (mounted) {
        setState(() => message = 'Could not change the VPN tunnel. Check the profile and try again.');
      }
    } finally {
      if (mounted) setState(() => connecting = false);
    }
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
                    'This Android app can start a WireGuard tunnel from a valid .conf profile. You need an authorized VPN server. A started tunnel does not by itself confirm that the server is reachable or that internet traffic is routed.',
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
                  border: Border.all(
                    color: connected ? Colors.greenAccent : red.withOpacity(.55),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (connected ? Colors.greenAccent : red).withOpacity(.08),
                        border: Border.all(
                          color: connected ? Colors.greenAccent : red,
                        ),
                      ),
                      child: Icon(
                        connected ? Icons.shield : Icons.lock_outline,
                        size: 48,
                        color: connected ? Colors.greenAccent : red,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      connecting
                          ? 'CONNECTING'
                          : connected
                              ? 'TUNNEL ACTIVE'
                              : 'NOT CONNECTED',
                      style: TextStyle(
                        color: connected ? Colors.greenAccent : red,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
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
                        onPressed: connecting ? null : toggleConnection,
                        style: FilledButton.styleFrom(
                          backgroundColor: connected ? Colors.green.shade700 : red,
                        ),
                        child: connecting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(connected ? 'DISCONNECT' : 'CONNECT'),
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
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: connecting ? null : importConfig,
                            icon: const Icon(Icons.folder_open),
                            label: const Text('IMPORT .CONF'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 48),
                              side: const BorderSide(color: red),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: connecting ? null : addConfig,
                            icon: const Icon(Icons.paste),
                            label: const Text('PASTE'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 48),
                              side: const BorderSide(color: red),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'A .conf file can contain private keys. It stays in memory only in this app. Do not share it.',
                      style: TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'CART3R VPN • ANDROID',
                  style: TextStyle(
                      color: Colors.white30, fontSize: 10, letterSpacing: 1),
                ),
              ),
            ],
          ),
        ),
      );
}
