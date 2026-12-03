/// Akun demo untuk pengembangan. Dibuat oleh `tools/seed_accounts.js`.
/// Hanya dipakai di mode debug (lihat LoginPage). HAPUS akun ini di Firebase
/// sebelum aplikasi dirilis.
class DevAccount {
  const DevAccount(this.label, this.email, this.password);
  final String label;
  final String email;
  final String password;
}

const devAccounts = <DevAccount>[
  DevAccount('Mahasiswa', 'mahasiswa@enesa.test', 'Mahasiswa123'),
  DevAccount('Penyelenggara', 'penyelenggara@enesa.test', 'Penyelenggara123'),
  DevAccount('Admin', 'admin@enesa.test', 'Admin12345'),
];
