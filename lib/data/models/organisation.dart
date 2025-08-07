class Organisation {
  final String id;
  final String name;
  final String address;
  final String contactEmail;

  Organisation({
    required this.id,
    required this.name,
    required this.address,
    required this.contactEmail,
  });

  factory Organisation.fromMap(Map<String, dynamic> map, String documentId) {
    return Organisation(
      id: documentId,
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      contactEmail: map['contactEmail'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'contactEmail': contactEmail,
    };
  }
}
