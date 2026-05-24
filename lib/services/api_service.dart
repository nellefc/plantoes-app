import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8080/api';

  // ---- Profissionais ----

  Future<List<Profissional>> listarProfissionais({Categoria? categoria}) async {
    final uri = Uri.parse('$baseUrl/profissionais').replace(
      queryParameters: categoria != null ? {'categoria': categoria.name} : null,
    );
    final response = await http.get(uri);
    _checarResposta(response);
    final List data = jsonDecode(utf8.decode(response.bodyBytes));
    return data.map((j) => Profissional.fromJson(j)).toList();
  }

  Future<Profissional> criarProfissional(Map<String, dynamic> dados) async {
    final response = await http.post(
      Uri.parse('$baseUrl/profissionais'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(dados),
    );
    _checarResposta(response);
    return Profissional.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
  }

  Future<Profissional> atualizarProfissional(
    int id,
    Map<String, dynamic> dados,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/profissionais/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(dados),
    );
    _checarResposta(response);
    return Profissional.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
  }

  Future<void> excluirProfissional(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/profissionais/$id'));
    _checarResposta(response);
  }

  // ---- Plantões ----

  Future<void> criarPlantao(
    int profissionalId,
    String data,
    String turno,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/plantoes'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'profissionalId': profissionalId,
        'data': data,
        'turno': turno,
      }),
    );
    _checarResposta(response);
  }

  Future<void> excluirPlantao(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/plantoes/$id'));
    _checarResposta(response);
  }

  Future<EscalaSemanal> buscarEscalaSemanal(String dataInicio) async {
    final response = await http.get(
      Uri.parse('$baseUrl/plantoes/escala?dataInicio=$dataInicio'),
    );
    _checarResposta(response);
    return EscalaSemanal.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
  }

  void _checarResposta(http.Response response) {
    if (response.statusCode >= 400) {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      throw ApiException(body['message'] ?? 'Erro desconhecido');
    }
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}
