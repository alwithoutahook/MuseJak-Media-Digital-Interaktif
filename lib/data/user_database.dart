class UserAccount {
  final String email;
  final String password;
  final String name;

  const UserAccount({
    required this.email,
    required this.password,
    required this.name,
  });
}

final List<UserAccount> userDatabase = [
  const UserAccount(
    email: 'user@musejak.com',
    password: 'user123',
    name: 'Pecinta Museum',
  ),
  const UserAccount(
    email: 'admin@musejak.com',
    password: 'admin123',
    name: 'Admin MuseJak',
  ),
  const UserAccount(
    email: 'budi@musejak.com',
    password: 'budi123',
    name: 'Budi Santoso',
  ),
  const UserAccount(
    email: 'siti@musejak.com',
    password: 'siti123',
    name: 'Siti Aminah',
  ),
  const UserAccount(
    email: 'andi@musejak.com',
    password: 'andi123',
    name: 'Andi Wijaya',
  ),
  const UserAccount(
    email: 'dewi@musejak.com',
    password: 'dewi123',
    name: 'Dewi Lestari',
  ),
];
