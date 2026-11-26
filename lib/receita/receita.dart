import 'package:flutter/material.dart';

/// Modelo de uma receita recebida da API.
///
/// Todos os campos opcionais são tratados com cuidado: a API pode mandar
/// um campo ausente, nulo ou com tipo diferente do esperado.
class Receita {
  const Receita({
    required this.id,
    required this.nome,
    this.categoria,
    this.descricao,
    this.ingredientes = const [],
    this.instrucoes = const [],
    this.tempoPreparo,
    this.tempoCozimento,
    this.porcoes,
    this.dificuldade,
    this.avaliacao,
    this.tiposRefeicao = const [],
    this.tags = const [],
    this.imagem,
  });

  final int id;
  final String nome;
  final String? categoria;
  final String? descricao;
  final List<String> ingredientes;
  final List<String> instrucoes;
  final int? tempoPreparo;
  final int? tempoCozimento;
  final int? porcoes;
  final String? dificuldade;
  final double? avaliacao;
  final List<String> tiposRefeicao;
  final List<String> tags;
  final String? imagem;

  /// Converte o JSON da API em [Receita].
  /// Lança [FormatException] se o objeto não tiver o mínimo necessário (id).
  ///
  /// [baseUrl]: se a imagem vier como caminho relativo ("/images/x.jpg"),
  /// ela é completada com o endereço da API ("http://10.0.2.2:3000/images/x.jpg").
  factory Receita.fromJson(Map<String, dynamic> json, {String? baseUrl}) {
    final id = _paraInt(json['id']);
    if (id == null) {
      throw const FormatException('Receita sem "id" válido.');
    }

    final nome = _paraTexto(json['name']);

    return Receita(
      id: id,
      nome: nome ?? 'Receita sem nome',
      categoria: _paraTexto(json['category']),
      descricao: _paraTexto(json['description']),
      ingredientes: _paraListaTexto(json['ingredients']),
      instrucoes: _paraListaTexto(json['instructions']),
      tempoPreparo: _paraInt(json['prepTimeMinutes']),
      tempoCozimento: _paraInt(json['cookTimeMinutes']),
      porcoes: _paraPositivo(json['servings']),
      dificuldade: _paraTexto(json['difficulty']),
      // rating pode vir como int (5) ou double (4.8): tratamos como num.
      avaliacao: json['rating'] is num ? (json['rating'] as num).toDouble() : null,
      tiposRefeicao: _paraListaTexto(json['mealType']),
      tags: _paraListaTexto(json['tags']),
      imagem: _resolverImagem(_paraTexto(json['image']), baseUrl),
    );
  }

  /// URL completa (http/https) é usada como está; caminho relativo é
  /// resolvido a partir do endereço da API. Qualquer outra coisa vira null.
  static String? _resolverImagem(String? imagem, String? baseUrl) {
    if (imagem == null) return null;
    final uri = Uri.tryParse(imagem);
    if (uri == null) return null;
    if (uri.hasScheme) {
      return (uri.scheme == 'http' || uri.scheme == 'https') ? imagem : null;
    }
    if (baseUrl == null) return null;
    return Uri.parse(baseUrl).resolveUri(uri).toString();
  }

  // ---------- Dados calculados para a interface ----------

  /// Tempo total só existe quando os DOIS tempos são conhecidos.
  /// Se faltar algum, não inventamos zero.
  int? get tempoTotal => (tempoPreparo != null && tempoCozimento != null)
      ? tempoPreparo! + tempoCozimento!
      : null;

  /// Texto curto de tempo para cards e cabeçalhos.
  String get tempoResumo {
    if (tempoTotal != null) return formatarMinutos(tempoTotal!);
    if (tempoPreparo != null) return '${formatarMinutos(tempoPreparo!)} (preparo)';
    if (tempoCozimento != null) return '${formatarMinutos(tempoCozimento!)} (cozimento)';
    return 'Tempo não informado';
  }

  /// Avaliação no formato brasileiro: 4,8 / 5
  String? get avaliacaoTexto => avaliacao == null
      ? null
      : '${avaliacao!.toStringAsFixed(1).replaceAll('.', ',')} / 5';

  /// Ícone que representa a categoria (usado quando não há imagem).
  IconData get icone {
    final c = (categoria ?? '').toLowerCase();
    if (c.contains('hamb') || c.contains('burger')) return Icons.lunch_dining;
    if (c.contains('churr') || c.contains('carne')) return Icons.outdoor_grill;
    if (c.contains('lanch') || c.contains('sandu')) return Icons.fastfood;
    return Icons.restaurant_menu;
  }

  // ---------- Conversões seguras ----------

  static int? _paraInt(dynamic valor) {
    if (valor is int) return valor;
    if (valor is num) return valor.toInt();
    if (valor is String) return int.tryParse(valor.trim());
    return null;
  }

  static int? _paraPositivo(dynamic valor) {
    final n = _paraInt(valor);
    return (n != null && n > 0) ? n : null;
  }

  static String? _paraTexto(dynamic valor) {
    if (valor is! String) return null;
    final texto = valor.trim();
    return texto.isEmpty ? null : texto;
  }

  /// Aceita lista de textos ou um texto único (ex.: mealType: "Dinner").
  static List<String> _paraListaTexto(dynamic valor) {
    if (valor is List) {
      return valor
          .whereType<Object>()
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    final texto = _paraTexto(valor);
    return texto == null ? const [] : [texto];
  }
}

/// 75 -> "1h 15min", 40 -> "40 min", 120 -> "2h"
String formatarMinutos(int minutos) {
  final h = minutos ~/ 60;
  final m = minutos % 60;
  if (h == 0) return '$m min';
  if (m == 0) return '${h}h';
  return '${h}h ${m}min';
}
