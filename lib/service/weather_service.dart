import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherAPIService {
  static const String _apiKey = '';
  static const String _baseUrl = 'https://api.hgbrasil.com/weather';

  Future<Map<String, dynamic>> buscaPrevisao(String cidade) async {
    final url = Uri.parse(
      '$_baseUrl?key=$_apiKey&city_name=${Uri.encodeComponent(cidade)}&fields=only_results',
    );
    try {
      final response = await http.get(url);
      print (url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data == null) {
          throw Exception('Cidade não encontrada.');
        }
        return data as Map<String, dynamic>;
      } else {
        throw Exception('Erro HTTP: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro ao buscar previsão: $e');
    }
  }
}
