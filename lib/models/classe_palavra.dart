/// Classe da palavra de um botão. É ela que define a cor na chave de
/// Fitzgerald, o padrão de cores da comunicação alternativa (CAA).
enum ClassePalavra {
  pessoa('Pessoa ou pronome'),
  verbo('Ação (verbo)'),
  substantivo('Coisa ou lugar'),
  descritor('Qualidade ou sentimento'),
  social('Palavra social'),
  negacao('Negação ou alerta'),
  pergunta('Pergunta'),
  outra('Outra palavra');

  const ClassePalavra(this.rotulo);

  /// Nome mostrado a quem cria o botão
  final String rotulo;

  /// Lê o valor salvo no banco; nulo se ausente ou desconhecido
  static ClassePalavra? porNome(String? nome) => values.asNameMap()[nome];
}
