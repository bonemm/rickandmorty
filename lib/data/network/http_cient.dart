import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:rickandmorty_test/data/network/models/characters_response.dart';

class CharacterHttpClient {
  final String _baseUrl = 'rickandmortyapi.com';
  final http.Client _client = http.Client();

  Future<CharactersResponse> getCharacters(int page) async {
    try {
      final response = await _client
          .get(Uri.https(_baseUrl, '/api/character', {'page': page.toString()}))
          .timeout(Duration(seconds: 5));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        return CharactersResponse.fromJson(jsonResponse);
      } else {
        throw HttpException(
          'Failed to load characters. Status code: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e.message}');
    } on FormatException catch (e) {
      throw HttpException('Invalid response format: ${e.message}');
    } catch (e) {
      throw HttpException('Unexpected error: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}

class HttpException implements Exception {
  final String message;
  final int? statusCode;

  HttpException(this.message, {this.statusCode});

  @override
  String toString() {
    return statusCode != null ? 'HttpException: $message (Status: $statusCode)' : 'HttpException: $message';
  }
}
