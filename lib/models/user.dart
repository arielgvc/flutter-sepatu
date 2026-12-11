/// Data pengguna dari tabel `users` di database (password tidak pernah
/// dikirim ke aplikasi).
class AppUser {
  final int id;
  final String name;
  final String email;
  final String phone;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '-',
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as int,
        name: json['nama'] as String,
        email: json['email'] as String,
        phone: (json['phone'] as String?) ?? '-',
      );
}

/// Angka ringkasan di halaman Profil (dihitung server dari database).
class ProfileStats {
  final int cart;
  final int favorites;
  final int days;

  const ProfileStats({
    required this.cart,
    required this.favorites,
    required this.days,
  });

  factory ProfileStats.fromJson(Map<String, dynamic> json) => ProfileStats(
        cart: json['keranjang'] as int,
        favorites: json['favorit'] as int,
        days: json['hari_bergabung'] as int,
      );
}
