class User {
  const User({required this.id, required this.name, required this.username,
    required this.email, required this.phone, required this.website,
    required this.address});
  final int id;
  final String name, username, email, phone, website;
  final UserAddress address;

  factory User.fromJson(Map<String, dynamic> json) {
    final address = json['address'];
    if (json['id'] is! num || json['name'] is! String ||
        json['username'] is! String || json['email'] is! String ||
        address is! Map<String, dynamic>) {
      throw const FormatException('Некоректні дані користувача.');
    }
    return User(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      phone: json['phone'] is String ? json['phone'] as String : '',
      website: json['website'] is String ? json['website'] as String : '',
      address: UserAddress.fromJson(address),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'username': username, 'email': email,
    'phone': phone, 'website': website, 'address': address.toJson(),
  };
}

class UserAddress {
  const UserAddress({required this.street, required this.suite,
    required this.city, required this.zipcode});
  final String street, suite, city, zipcode;

  factory UserAddress.fromJson(Map<String, dynamic> json) => UserAddress(
    street: json['street'] is String ? json['street'] as String : '',
    suite: json['suite'] is String ? json['suite'] as String : '',
    city: json['city'] is String ? json['city'] as String : '',
    zipcode: json['zipcode'] is String ? json['zipcode'] as String : '',
  );

  Map<String, dynamic> toJson() =>
      {'street': street, 'suite': suite, 'city': city, 'zipcode': zipcode};

  String get formatted =>
      [street, suite, city, zipcode].where((s) => s.isNotEmpty).join(', ');
}
