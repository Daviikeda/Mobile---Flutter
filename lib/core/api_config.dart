/// Endereço da API pública DummyJSON Recipes.
/// Documentação: https://dummyjson.com/docs/recipes
class ApiConfig {
  static const String baseUrl = 'https://dummyjson.com';

  /// Tempo máximo de espera de uma requisição.
  static const Duration timeout = Duration(seconds: 15);
}
