import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class ApiService {

  static Future<List<UserModel>> fetchUsers() async {
    final url = Uri.parse(
      'https://jsonplaceholder.typicode.com/users',
    );

    final response = await http.get(url);

    print("Status Code: ${response.statusCode}");
    print(response.body);

    if (response.statusCode == 200) {
      List data = json.decode(response.body);

      return data
          .map((user) => UserModel.fromJson(user))
          .toList();
    } else {
      throw Exception(
        'Failed to load users ${response.statusCode}',
      );
    }
  }
}