class Client {
  final int? id;
  final String name;
  final String email;

  Client({this.id, required this.name, required this.email});

  factory Client.fromJson(Map<String, dynamic> json) {
    String name = json['nombre'] ?? json['name'] ?? '';
    if (name.isEmpty) {
      String first = json['firstname'] ?? '';
      String last = json['lastname'] ?? '';
      if (first.isNotEmpty || last.isNotEmpty) {
        name = '$first $last'.trim();
      }
    }
    return Client(
      id: json['id'],
      name: name,
      email: json['email'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': name,
      'email': email,
    };
  }
}
