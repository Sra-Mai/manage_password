class Item {
  final int? id;
  final String name;
  final String username;
  final String password;
  final String status;
  final String tipe;

  Item({
    this.id,
    required this.name,
    required this.username,
    required this.password,
    this.status = 'Akun Pertama',
    this.tipe = 'Social Media',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'username': username,
        'password': password,
        'status': status,
        'tipe': tipe,
      };

  factory Item.fromMap(Map<String, dynamic> map) => Item(
        id: map['id'],
        name: map['name'],
        username: map['username'],
        password: map['password'],
        status: map['status'] ?? 'Akun Pertama',
        tipe: map['tipe'] ?? 'Social Media',
      );
}