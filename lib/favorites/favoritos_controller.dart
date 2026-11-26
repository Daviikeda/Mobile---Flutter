import 'package:flutter/material.dart';

import '../receita/receita.dart';

/// Fonte única de verdade dos favoritos (mantidos em memória na sessão).
///
/// Usa o [id] da receita como chave do Map, o que impede duplicatas.
class FavoritosController extends ChangeNotifier {
  final Map<int, Receita> _itens = {};

  /// Lista na ordem em que foram favoritadas.
  List<Receita> get itens => List.unmodifiable(_itens.values);

  int get quantidade => _itens.length;

  bool contem(int id) => _itens.containsKey(id);

  void alternar(Receita receita) {
    if (_itens.containsKey(receita.id)) {
      _itens.remove(receita.id);
    } else {
      _itens[receita.id] = receita;
    }
    notifyListeners();
  }

  void remover(int id) {
    if (_itens.remove(id) != null) notifyListeners();
  }
}

/// Disponibiliza o [FavoritosController] para toda a árvore de widgets.
/// Qualquer tela que chame `FavoritosScope.of(context)` é reconstruída
/// automaticamente quando os favoritos mudam.
class FavoritosScope extends InheritedNotifier<FavoritosController> {
  const FavoritosScope({
    super.key,
    required FavoritosController controller,
    required super.child,
  }) : super(notifier: controller);

  static FavoritosController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FavoritosScope>();
    assert(scope != null, 'FavoritosScope não encontrado na árvore.');
    return scope!.notifier!;
  }
}
