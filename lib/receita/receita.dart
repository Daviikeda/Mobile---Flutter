import 'package:flutter/material.dart';

/// Modelo de uma receita recebida da API DummyJSON Recipes.
///
/// Todos os campos opcionais são tratados com cuidado: a API pode mandar
/// um campo ausente, nulo ou com tipo diferente do esperado.
class Receita {
  const Receita({
    required this.id,
    required this.nome,
    this.cozinha,
    this.ingredientes = const [],
    this.instrucoes = const [],
    this.tempoPreparo,
    this.tempoCozimento,
    this.porcoes,
    this.dificuldade,
    this.calorias,
    this.avaliacao,
    this.numeroAvaliacoes,
    this.tiposRefeicao = const [],
    this.tags = const [],
    this.imagem,
  });

  final int id;
  final String nome;

  /// Origem do prato (campo "cuisine"), ex.: Italian, Brazilian.
  final String? cozinha;
  final List<String> ingredientes;
  final List<String> instrucoes;
  final int? tempoPreparo;
  final int? tempoCozimento;
  final int? porcoes;
  final String? dificuldade;

  /// Calorias por porção (campo "caloriesPerServing").
  final int? calorias;
  final double? avaliacao;

  /// Quantidade de avaliações (campo "reviewCount").
  final int? numeroAvaliacoes;
  final List<String> tiposRefeicao;
  final List<String> tags;
  final String? imagem;

  /// Converte o JSON da API em [Receita].
  /// Lança [FormatException] se o objeto não tiver o mínimo necessário (id).
  factory Receita.fromJson(Map<String, dynamic> json) {
    final id = _paraInt(json['id']);
    if (id == null) {
      throw const FormatException('Receita sem "id" válido.');
    }

    final nome = _paraTexto(json['name']);

    return Receita(
      id: id,
      nome: nome ?? 'Receita sem nome',
      cozinha: _paraTexto(json['cuisine']),
      ingredientes: _paraListaTexto(json['ingredients']),
      instrucoes: _paraListaTexto(json['instructions']),
      tempoPreparo: _paraInt(json['prepTimeMinutes']),
      tempoCozimento: _paraInt(json['cookTimeMinutes']),
      porcoes: _paraPositivo(json['servings']),
      dificuldade: _paraTexto(json['difficulty']),
      calorias: _paraPositivo(json['caloriesPerServing']),
      // rating pode vir como int (5) ou double (4.8): tratamos como num.
      avaliacao: json['rating'] is num ? (json['rating'] as num).toDouble() : null,
      numeroAvaliacoes: _paraInt(json['reviewCount']),
      // mealType é uma lista; se vier um texto único, vira lista de 1 item.
      tiposRefeicao: _paraListaTexto(json['mealType']),
      tags: _paraListaTexto(json['tags']),
      imagem: _validarImagem(_paraTexto(json['image'])),
    );
  }

  /// Só aceita endereços http/https. Qualquer outra coisa vira null
  /// e a interface mostra a alternativa visual.
  static String? _validarImagem(String? imagem) {
    if (imagem == null) return null;
    final uri = Uri.tryParse(imagem);
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
      return null;
    }
    return imagem;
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

  /// Ícone que representa o tipo de refeição (usado quando não há imagem).
  IconData get icone {
    final tipos = [...tiposRefeicao, ...tags].map((t) => t.toLowerCase()).join(' ');
    if (tipos.contains('dessert')) return Icons.cake_outlined;
    if (tipos.contains('beverage') || tipos.contains('smoothie')) return Icons.local_drink_outlined;
    if (tipos.contains('breakfast')) return Icons.free_breakfast_outlined;
    if (tipos.contains('snack') || tipos.contains('appetizer')) return Icons.fastfood_outlined;
    if (tipos.contains('pizza')) return Icons.local_pizza_outlined;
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
