part of 'model.dart';

class International extends Equatable {
  final int? countryId;
  final String? countryName;

  const International({
    this.countryId,
    this.countryName,
  });

  factory International.fromJson(Map<String, dynamic> json) {
    return International(
      countryId: int.tryParse(json['country_id'].toString()),
      countryName: json['country_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'country_id': countryId,
        'country_name': countryName,
      };

  @override
  List<Object?> get props => [countryId, countryName];
}
