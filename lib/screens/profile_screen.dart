import 'package:flutter/material.dart';

import '../main.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../widgets/blob.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  static const routeName = '/profile';
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Statistik dihitung server dari database (keranjang, favorit, lama bergabung).
  late final Future<ProfileStats> _stats = AuthService.instance.fetchStats();

  void _soon(BuildContext context, String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label (segera hadir)')));
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil Saya')),
        body: const Center(child: Text('Belum login')),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(40)),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(gradient: MyApp.heroGradient),
                child: Stack(
                  children: [
                    Positioned(
                      right: -40,
                      top: -40,
                      child: Blob(
                          size: 190, color: Colors.white.withOpacity(0.10)),
                    ),
                    Positioned(
                      left: -30,
                      bottom: -50,
                      child: Blob(
                          size: 150, color: Colors.white.withOpacity(0.08)),
                    ),
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 4, 8, 28),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () =>
                                      Navigator.pop(context), // kembali
                                  icon: const Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      color: Colors.white),
                                ),
                                const Text('Profil Saya',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.5),
                                    width: 5),
                              ),
                              child: Center(
                                child: Text(
                                  user.name.isNotEmpty
                                      ? user.name[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                      fontSize: 42,
                                      fontWeight: FontWeight.w800,
                                      color: MyApp.primary),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(user.name,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 2),
                            Text(user.email,
                                style: TextStyle(
                                    color: Colors.white.withOpacity(0.9))),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.22),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text('Member Aktif',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Statistik dari database
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 12,
                            offset: Offset(0, 5)),
                      ],
                    ),
                    child: FutureBuilder<ProfileStats>(
                      future: _stats,
                      builder: (context, snap) {
                        final s = snap.data;
                        String v(int? n) => n == null ? '-' : '$n';
                        return Row(
                          children: [
                            Expanded(
                                child: _Stat(
                                    value: v(s?.cart), label: 'Keranjang')),
                            Container(
                                width: 1,
                                height: 32,
                                color: Colors.grey.shade300),
                            Expanded(
                                child: _Stat(
                                    value: v(s?.favorites), label: 'Favorit')),
                            Container(
                                width: 1,
                                height: 32,
                                color: Colors.grey.shade300),
                            Expanded(
                                child: _Stat(
                                    value: v(s?.days), label: 'Hari Member')),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Info akun
                  _Section(children: [
                    _InfoRow(
                        icon: Icons.person_outline,
                        label: 'Nama',
                        value: user.name),
                    _InfoRow(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: user.email),
                    _InfoRow(
                        icon: Icons.phone_outlined,
                        label: 'No. HP',
                        value: user.phone),
                  ]),
                  const SizedBox(height: 16),
                  // Menu
                  _Section(children: [
                    _MenuRow(
                        icon: Icons.receipt_long_outlined,
                        label: 'Pesanan Saya',
                        onTap: () => _soon(context, 'Pesanan Saya')),
                    _MenuRow(
                        icon: Icons.location_on_outlined,
                        label: 'Alamat Pengiriman',
                        onTap: () => _soon(context, 'Alamat Pengiriman')),
                    _MenuRow(
                        icon: Icons.credit_card_outlined,
                        label: 'Metode Pembayaran',
                        onTap: () => _soon(context, 'Metode Pembayaran')),
                    _MenuRow(
                        icon: Icons.help_outline_rounded,
                        label: 'Bantuan',
                        onTap: () => _soon(context, 'Bantuan')),
                  ]),
                  const SizedBox(height: 22),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      foregroundColor: Colors.red.shade700,
                      side: BorderSide(color: Colors.red.shade300),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Logout',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    onPressed: () {
                      AuthService.instance.logout();
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        LoginScreen.routeName,
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: MyApp.primary)),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final List<Widget> children;
  const _Section({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i != children.length - 1)
              Divider(height: 1, indent: 56, color: Colors.grey.shade200),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: MyApp.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: MyApp.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                Text(value,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuRow(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: MyApp.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: MyApp.primary, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey.shade500),
          ],
        ),
      ),
    );
  }
}
