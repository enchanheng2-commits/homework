// To parse this JSON data, do
//
//     final peopleDetailModel = peopleDetailModelFromJson(jsonString);

import 'dart:convert';

PeopleDetailModel peopleDetailModelFromJson(String str) =>
    PeopleDetailModel.fromJson(json.decode(str));

String peopleDetailModelToJson(PeopleDetailModel data) =>
    json.encode(data.toJson());

class PeopleDetailModel {
  bool adult;
  List<String> alsoKnownAs;
  String biography;
  DateTime? birthday;
  DateTime? deathday;
  int gender;
  String? homepage;
  int id;
  String? imdbId;
  String knownForDepartment;
  String name;
  String? placeOfBirth;
  double popularity;
  String? profilePath;

  PeopleDetailModel({
    required this.adult,
    required this.alsoKnownAs,
    required this.biography,
    required this.birthday,
    required this.deathday,
    required this.gender,
    required this.homepage,
    required this.id,
    required this.imdbId,
    required this.knownForDepartment,
    required this.name,
    required this.placeOfBirth,
    required this.popularity,
    required this.profilePath,
  });

  factory PeopleDetailModel.fromJson(Map<String, dynamic> json) =>
      PeopleDetailModel(
        adult: json["adult"],
        alsoKnownAs: json["also_known_as"] == null
            ? []
            : List<String>.from(json["also_known_as"].map((x) => x)),
        biography: json["biography"] ?? "",
        birthday: _parseDate(json["birthday"]),
        deathday: _parseDate(json["deathday"]),
        gender: json["gender"],
        homepage: json["homepage"],
        id: json["id"],
        imdbId: json["imdb_id"],
        knownForDepartment: json["known_for_department"] ?? "",
        name: json["name"] ?? "",
        placeOfBirth: json["place_of_birth"],
        popularity: json["popularity"]?.toDouble() ?? 0.0,
        profilePath: json["profile_path"],
      );

  Map<String, dynamic> toJson() => {
    "adult": adult,
    "also_known_as": List<dynamic>.from(alsoKnownAs.map((x) => x)),
    "biography": biography,
    "birthday": _formatDate(birthday),
    "deathday": _formatDate(deathday),
    "gender": gender,
    "homepage": homepage,
    "id": id,
    "imdb_id": imdbId,
    "known_for_department": knownForDepartment,
    "name": name,
    "place_of_birth": placeOfBirth,
    "popularity": popularity,
    "profile_path": profilePath,
  };
}

DateTime? _parseDate(dynamic value) {
  if (value == null || value.toString().isEmpty) {
    return null;
  }

  return DateTime.tryParse(value.toString());
}

String? _formatDate(DateTime? date) {
  if (date == null) {
    return null;
  }

  return "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
}
