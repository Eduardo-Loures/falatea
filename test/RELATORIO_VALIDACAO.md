# Relatório de verificação técnica do FalaTEA

Execução: 03/11/2026. Etapas sem participação de terceiros: testes automatizados, inspeção de acessibilidade e medições de desempenho.

As seções 2 a 7 registram o estado **antes das correções**. O resultado depois de corrigir os defeitos de alta severidade está na seção 11.

**Atualização de 24/11/2026.** O app mudou depois das rodadas descritas abaixo: novo vocabulário fixo (6 categorias, 38 botões), layout de tablet, modo seguro (cadeado com PIN) e remoção do jogo "Cores". As seções 2 a 12 continuam descrevendo o estado de cada rodada, quando o app tinha 5 categorias, 20 botões e 4 jogos. O estado daquele momento está na seção 13.

**Atualização de 26/11/2026.** Nova rodada de mudanças no app: fixação de tela no modo seguro, toques repetidos, montagem de frases, jogos sem fala na entrada, fotos menores, conta mantida conectada e rota da seta de voltar. Depois, a fonte sem uso foi retirada do pacote (D16). O estado daquele momento está na seção 14.

**Atualização de 29/11/2026.** Cores pela chave de Fitzgerald, fila de fala, nova tela de criar botão, guia de pictogramas e jogos ajustados à altura do tablet. **O estado atual e os números vigentes estão na seção 15.**

**Alcance.** Este relatório mostra se o app funciona como especificado e o que as diretrizes técnicas apontam. Ele não mostra que o app é adequado ou eficaz para pessoas com TEA. Isso depende de avaliação com especialistas e usuários.

**Autoria.** Os testes, as medições e os checklists foram produzidos com assistência de IA (Claude Code). As avaliações das seções 5 a 7 vêm de leitura de código e de testes, sem especialista em acessibilidade. A equipe deve revisá-las e declarar essa assistência conforme as regras da instituição.

## 1. Ambiente

| Item | Valor |
|---|---|
| Sistema | Windows 10 Pro 19045 |
| Flutter / Dart | 3.38.3 / 3.10.1 |
| Backend nos testes de tela | Em memória (`fake_cloud_firestore`, `firebase_auth_mocks`) |
| Regras do Firestore | Emulador local, projeto `demo-falatea` |
| Dispositivo Android | **Nenhum** na época: o emulador não iniciava com a virtualização desligada na BIOS. Hoje o emulador funciona (seção 13), mas **nenhum celular real foi usado** |

Nenhum teste acessou o Firebase real.

## 2. Resultado geral

| Conjunto | Testes | Passaram | Falharam | Pulados |
|---|---:|---:|---:|---:|
| Modelos de dados | 10 | 10 | 0 | 0 |
| Serviço de perfis, categorias e botões | 23 | 23 | 0 | 0 |
| Autenticação | 14 | 14 | 0 | 0 |
| Voz e preferências de acessibilidade | 16 | 15 | 1 | 0 |
| Imagens e fontes empacotadas | 5 | 4 | 1 | 0 |
| Cores: contraste e daltonismo simulado | 18 | 10 | 8 | 0 |
| Jogos | 29 | 29 | 0 | 0 |
| Prancha de comunicação | 19 | 15 | 4 | 0 |
| Login, cadastro e avisos | 23 | 19 | 4 | 0 |
| Diretrizes de acessibilidade por tela | 71 | 56 | 14 | 1 |
| Layout (17 telas, 6 tamanhos, 2 escalas de fonte) | 204 | 138 | 66 | 0 |
| **Subtotal Flutter** | **432** | **333** | **98** | **1** |
| Regras do Firestore | 30 | 30 | 0 | 0 |
| **Total** | **462** | **363** | **98** | **1** |

- **98 testes reprovados não são 98 defeitos.** Eles se agrupam nos defeitos da seção 4; só o layout responde por 66.
- **Repetibilidade:** a suíte Flutter rodou duas vezes com a mesma lista de reprovações. Após o último ajuste de um teste, uma terceira execução deu o resultado acima.
- **Análise estática (`flutter analyze`):** 2 avisos, ambos sobre a API depreciada `fetchSignInMethodsForEmail`.
- **Teste pulado:** o contraste da tela de comunicação, por falso positivo (seção 8). O contraste dos títulos foi medido pela cor em outro teste, que passou.

## 3. O que foi confirmado como funcionando

- **Jogos (29 de 29):** nos 4 jogos, acerto, erro, pontuação, dica, repetição da palavra e ciclo completo sem repetir fases. As 5 rotinas podem ser concluídas na ordem correta.
- **Comunicação:** as 5 categorias e os 20 botões fixos da época (hoje 6 e 38, ver seção 13) aparecem, e cada botão fala a própria palavra. Criar, salvar e excluir botões personalizados funciona.
- **Perfis (23 de 23):** criar, editar, excluir, selecionar, isolamento entre perfis e entre contas, e migração de dados locais antigos.
- **Segurança das regras (30 de 30):** cada conta só acessa os próprios dados. Sem login, ou em caminhos não previstos, o acesso é negado.
- **Imagens:** toda imagem usada existe com a grafia exata do nome, e toda imagem das pastas de assets é usada.
- **Modo daltonismo:** troca as cores dos botões fixos na hora, persiste a escolha e distingue as categorias melhor que a paleta padrão nos 3 tipos de daltonismo simulados.
- **Layout:** com fonte padrão, nenhum estouro no Pixel 5 em pé (393x851) e no tablet (800x1280), em nenhuma das 17 telas.

## 4. Defeitos encontrados

Severidade atribuída pelo avaliador, considerando o impacto no uso principal.

### Alta

| ID | Defeito | Evidência |
|---|---|---|
| D1 | `flutter build apk --release` falha. Só compila com `--no-tree-shake-icons`. | `IconData` não constante em `botao_aac_model.dart:38` e `perfil_model.dart:40` |
| D2 | O menu de jogos não tem rolagem: com fonte padrão, o conteúdo excede a tela em 58 dp a 360x640 e em 285 a 318 dp na horizontal, deixando jogos total ou parcialmente inalcançáveis. | `jogos_page.dart`, 8 cenários |
| D3 | Na prancha de comunicação, o conteúdo dos botões estoura em 10 dp a 360 de largura e em 23 dp a 320. O texto pode ser cortado. | `home_page.dart:1461`, 6 cenários |
| D4 | Texto preto com pouco contraste em botões: 1,00:1 na cor preta do seletor (texto invisível), 3,74:1 em "Pessoas" no modo daltonismo, e de 2,69 a 3,12:1 em roxo, índigo e marrom. Mínimo: 4,5:1. | `test/unit/cores_acessiveis_test.dart` |
| D5 | Sem a voz de rede no aparelho, o fallback para voz instalada nunca roda: o plugin devolve 0 em vez de lançar exceção. A troca de voz pode não ter efeito. | `tts_service.dart:132-152`; `FlutterTtsPlugin.kt:514-526` |
| D6 | Categoria com `/` no nome (ex.: "Comida/Bebida") forma um caminho inválido no Firestore e não é salva, sem aviso. O teste com banco falso confirmou que nada é gravado. | `perfil_service.dart`, `doc(nome)`; o SDK web recusa o caminho (no Android, ainda não executado) |
| D7 | Privacidade: não há opção de apagar a conta na interface nem política de privacidade, e as fotos de perfil vão para o Cloudinary por upload sem assinatura. Confirmar se as URLs ficam públicas e avaliar em relação à LGPD, sobretudo para dados de crianças. | Inspeção de código; `cloudinary_service.dart` |

### Média

| ID | Defeito | Evidência |
|---|---|---|
| D8 | Categoria excluída continua na prancha já aberta. | `_carregarConfigsSalvas` só adiciona categorias |
| D9 | Não há recuperação de senha na interface; `resetarSenha` existe, mas nenhuma tela o usa. | `login_page.dart` |
| D10 | Emails válidos são recusados: `nome+escola@gmail.com`, `contato@clinica.online`, `contato@terapia.saude`. | `login_page.dart:151` |
| D11 | O modo daltonismo não recolore botões personalizados, embora a tela de configurações prometa "categorias e botões". Botões novos também podem usar a cor padrão já salva. | 2 testes em `comunicacao_test.dart` |
| D12 | Controles sem nome para leitor de tela: chave de dica nos 4 jogos, mostrar senha, limpar barra de fala, seletores de cor e ícone. | Diretriz `labeledTapTargetGuideline`, 8 telas ou estados |
| D13 | Outros estouros de layout: jogos na horizontal e em telas pequenas, gerenciar perfis e seleção de perfil vazia. | `build/medicoes_layout.txt` |
| D14 | Selo branco "EM USO" e marca de seleção com pouco contraste: 1,32:1 sobre amarelo e 1,51:1 sobre lima. | `cores_acessiveis_test.dart` |
| D15 | Alvos de toque de 42 e 44 dp nos seletores, abaixo dos 48 dp do Android. | Diálogos de novo perfil e nova categoria |
| D16 | APK de 86 MB. Cinco fotos somam 24,8 MB, e a fonte sem uso `WDXLLubrifontTC`, 10,3 MB. | Seção 7 |

### Baixa

| ID | Defeito | Evidência |
|---|---|---|
| D17 | Textos secundários pouco abaixo de 4,5:1: "Entre para continuar" 4,18, "Crie perfis..." 4,38, "Nova" 4,12, alternar login 3,86. | Diretriz de contraste |
| D18 | No modo daltonismo, os pares mais próximos ficam em Delta E 17,0 (deuteranopia e tritanopia), abaixo do critério de 20 definido neste trabalho. Mesmo assim, supera a paleta padrão, e os botões também têm texto e pictograma. | `cores_acessiveis_test.dart` |
| D19 | Só para publicação: `applicationId` provisório (`com.example.projeto_temp`) e release assinado com chave de debug. | `android/app/build.gradle.kts` |
| D20 | Código sem uso: `limpar_dados` e `logout` no menu da prancha, `AuthCheck` e a API depreciada. | Inspeção de código |

### Pontos para discutir com especialistas (não são defeitos técnicos)

- A barra de fala mostra só a última palavra, então não é possível montar uma frase como "quero água".
- O retorno dos jogos ("Muito bem!", "Quase lá!") é visual; na maioria dos casos não é falado, o que pode limitar quem ainda não lê.
- Configurações e troca de perfil ficam acessíveis à criança, sem nenhum bloqueio. *(Tratado depois pelo modo seguro, seção 13.)*

## 5. Inspeção: WCAG 2.2 (critérios selecionados, adaptados a app móvel)

| Critério | Resultado | Observação |
|---|---|---|
| 1.1.1 Conteúdo não textual | Parcial | Botões têm texto, mas as 21 ocorrências de imagem no código não têm `semanticLabel`; a foto ou cor perguntada nos jogos não é descrita |
| 1.3.4 Orientação | Parcial | Em pé e deitado são permitidos, mas vários layouts quebram deitados (D2, D13) |
| 1.4.1 Uso de cor | Parcial | Categorias têm texto e pictograma; a dica dos jogos é só um brilho verde |
| 1.4.3 Contraste mínimo | Não atende | D4, D14, D17 |
| 1.4.4 Redimensionar texto | Parcial | A fonte é limitada a 130% em `main.dart`; o critério pede 200% |
| 1.4.10 Reflow | Não atende | D2, D3, D13 |
| 1.4.11 Contraste não textual | Parcial | D14 |
| 2.2.2 Pausar, parar, ocultar | Atende | O brilho animado só aparece se a dica for ligada |
| 2.5.8 Tamanho mínimo do alvo (24 px) | Atende | O menor alvo encontrado tem 42 dp; ver D15 para a meta do Android |
| 3.3.1 Identificação de erros | Atende | Mensagens em português nos formulários |
| 3.3.3 Sugestão de erro | Atende | Ex.: "Use pelo menos 6 caracteres" |
| 4.1.2 Nome, função, valor | Não atende | D12 |

## 6. Inspeção: heurísticas de Nielsen e categorias do GAIA

### Heurísticas de Nielsen

| Heurística | Resultado | Observação |
|---|---|---|
| 1. Visibilidade do estado | Atende | Barra de fala, pontuação, "EM USO", progresso da rotina |
| 2. Correspondência com o mundo real | Atende | Pictogramas e fotos reais em português |
| 3. Controle e liberdade | Parcial | Confirmação antes de excluir e botão voltar, mas sem desfazer; barra de fala não acumula palavras |
| 4. Consistência e padrões | Parcial | Diálogos padronizados; a barra superior muda de estilo entre telas |
| 5. Prevenção de erros | Parcial | Confirmações e nomes repetidos recusados, mas D6 e D10 |
| 6. Reconhecer em vez de lembrar | Parcial | Boa nos botões; excluir por pressão longa não tem indicação visível |
| 7. Flexibilidade e eficiência | Atende | Perfis, botões, categorias e voz personalizáveis |
| 8. Estética e minimalismo | Atende | Telas de jogo focadas na tarefa |
| 9. Recuperação de erros | Parcial | Boas mensagens, mas sem recuperação de senha (D9) e erro silencioso em D6 |
| 10. Ajuda e documentação | Parcial | Dica nos jogos, sem ajuda na comunicação |

### GAIA (Britto e Pizzolato, 2018)

Avaliação por categoria. **Recomendação:** antes de citar no TCC, revisar item a item com as 28 recomendações do [repositório do GAIA](http://github.com/talitapagani/gaia/).

| Categoria | Resultado | Observação |
|---|---|---|
| G01 Vocabulário visual e textual | Atende | Pictogramas ARASAAC e palavras curtas |
| G02 Customização | Atende | Voz, velocidade, tom, perfis, botões, categorias e paleta |
| G03 Engajamento | Parcial | Estrelas e feedback positivo; sem anúncios; adequação depende de usuários |
| G04 Representações redundantes | Atende | Imagem, texto e fala nos botões |
| G05 Multimídia | Parcial | Fala presente; resultado dos jogos sem áudio na maioria dos casos |
| G06 Resposta às ações | Atende | Fala imediata no código, diálogos e avisos; latência real não medida |
| G07 Affordance | Parcial | Botões claros; chave de dica sem rótulo; pressão longa oculta |
| G08 Navegabilidade | Parcial | Fluxo simples; D2 impede o acesso a jogos em algumas telas |
| G09 Estado do sistema | Atende | Perfil ativo, pontuação e carregamento visíveis |
| G10 Interação com tela sensível ao toque | Parcial | Botões principais grandes; D3, D13 e D15 |

## 7. Desempenho

Medições estáticas, sem dispositivo.

| Medida | Valor |
|---|---|
| APK release universal | 86,0 MB (com `--no-tree-shake-icons`) |
| Assets dentro do APK | 40,3 MB |
| Bibliotecas nativas | arm64 17,3 MB; armv7 14,9 MB; x86_64 18,7 MB |
| Tempo de build do APK | 186 s nesta máquina (com outros processos ativos) |
| Tela de abertura | Espera fixa de 1.500 ms em `splash_page.dart` |

Maiores imagens, sem `cacheWidth` em nenhuma ocorrência no código. Memória ocupada ao decodificar, por cálculo (largura x altura x 4 bytes):

| Imagem | Arquivo | Dimensões | Memória decodificada |
|---|---:|---:|---:|
| `caneta_real.jpg` | 2,7 MB | 6090x4305 | 104,9 MB |
| `suco_real.jpg` | 8,8 MB | 5910x3940 | 93,1 MB |
| `maca_real.jpg` | 7,2 MB | 5472x3289 | 72,0 MB |
| `leite_real.png` | 3,1 MB | 4096x4096 | 67,1 MB |
| `feliz_real.png` | 3,0 MB | 2500x2500 | 25,0 MB |

Essas fotos aparecem com 150 a 170 dp de altura. Em aparelhos simples, há risco de travamentos ou falta de memória, a confirmar no celular.

## 8. Limitações

- **Sem dispositivo:** nada aqui mede tempo de abertura, latência da fala, fluidez, consumo de memória real, TalkBack, sotaque ou qualidade da voz, nem funcionamento sem internet.
- **Backend falso:** os testes de tela usam Firebase em memória. Comportamentos específicos do serviço real, como cache offline, não foram exercitados.
- **Layout:** as telas foram montadas sem barra de status e com imagens não decodificadas em tamanho fixo. Em um aparelho real a área útil é um pouco menor. Em release, o estouro corta o conteúdo, sem a faixa amarela de debug.
- **Falsos positivos do verificador de contraste:** ele lê pixels e pode incluir elementos vizinhos.
  - Títulos "Pessoas" (2,05:1) e "Objetos" (2,97:1): o valor coincide com fundo x botão logo acima. A cor do texto dá 16,23:1. Esse teste foi pulado e substituído por medição direta.
  - "Mínimo 6 caracteres" (2,42:1 na tela de login): a cor do texto dá 9,34:1. O teste da tela segue reprovado pelos outros dois textos, que são reais.
- **Daltonismo:** é simulação matemática (Machado et al., 2009), não teste com pessoas. O critério Delta E de 20 foi definido neste trabalho, antes da medição, sem ser uma norma.
- **Alteração para testar:** `AuthService` e `PerfilService` ganharam parâmetros opcionais para injetar o Firebase falso. Sem eles, o comportamento é o de sempre.

## 9. Roteiro para o celular da equipe

Sem terceiros. Use contas e perfis fictícios. Registre aparelho, versão do Android e data.

1. Instale o Android Debug Bridge e gere o APK:
   ```powershell
   flutter build apk --release
   adb install -r build\app\outputs\flutter-apk\app-release.apk
   powershell -ExecutionPolicy Bypass -File tool\medir_desempenho.ps1
   ```
   O script mede 10 aberturas a frio e a memória em uso.
2. Preencha:

| Verificação | Como fazer | Resultado |
|---|---|---|
| Accessibility Scanner | Instale pela Play Store e analise cada tela | |
| TalkBack | Percorra login, prancha e um jogo só por áudio | |
| Simulação de cor | Opções do desenvolvedor > Simular espaço de cor | |
| Latência da fala | Grave em câmera lenta do toque até o som, 10 vezes por botão | |
| Sem internet, sessão aberta | Modo avião: abra a prancha, toque em botões e jogue | |
| Sem internet, troca de voz | Em Configurações, alterne a voz e use Testar Voz | |
| Fotos pesadas | No aparelho mais simples disponível, jogue "Qual é?" até o fim | |
| Pictogramas em fundo escuro | No modo daltonismo, veja se os pictogramas de "Pessoas" (fundo azul) continuam nítidos | |
| Prancha a 360 dp | Em um celular estreito, confira se os botões e pictogramas continuam legíveis | |
| Recuperar senha | Com uma conta de teste, peça o link, confira a chegada do email (e o spam) e entre com a nova senha | |
| Excluir conta | Com uma conta de teste: senha errada, depois senha certa; confira no console do Firebase que os dados sumiram | |
| Fluidez | Use por 1 minuto e rode `adb shell dumpsys gfxinfo <pacote>` | |

## 10. Como reproduzir

```powershell
# Testes do app (o build/ recebe medicoes_cores.txt e medicoes_layout.txt)
flutter test

# Regras do Firestore: requer Java 21 (o do Android Studio serve)
cd test_firestore
npm install
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
npm test
```

## 11. Correções dos defeitos de alta severidade

| ID | Antes | Depois | Situação |
|---|---|---|---|
| D1 | Release não compilava sem `--no-tree-shake-icons` | `flutter build apk --release` conclui; a fonte de ícones caiu de 1.645 KB para 12 KB | Corrigido |
| D2 | Menu de jogos sem rolagem: 8 cenários com estouro | Tela rolável: 0 cenários com estouro | Corrigido |
| D3 | Prancha: 6 cenários com estouro, 10 dp a 360 de largura | Imagem e texto encolhem com o botão: 0 cenários | Corrigido |
| D4 | Pior contraste dos botões: 1,00:1; 10 combinações abaixo de 4,5:1 | Texto e ícone em preto ou branco, conforme o fundo. Pior caso: 4,63:1; nenhuma abaixo do mínimo | Corrigido |
| D5 | Fallback de voz nunca rodava; o filtro de voz masculina aceitava "female" | Resultado de `setVoice` é verificado e o filtro foi corrigido | Corrigido no código; confirmar no celular |
| D6 | Categoria com `/` não era salva, sem aviso | O nome é recusado com mensagem, assim como `.`, `..` e `__x__` | Corrigido |
| D7 | Sem exclusão de conta | "Excluir Conta" em Configurações pede a senha e apaga dados e conta | **Parcial** |

**O que falta no D7, por depender de decisões da equipe:**

- **Política de privacidade:** não foi redigida, pois precisa indicar responsáveis, finalidade e contato definidos por vocês.
- **Fotos no Cloudinary:** continuam com upload sem assinatura e não são apagadas com a conta, porque isso exige um servidor ou outro serviço de armazenamento. O diálogo de exclusão avisa isso à pessoa.

**Efeitos colaterais a conferir:**

- Texto e ícones dos botões passam a usar preto puro ou branco, em vez de `black87`.
- Pictogramas são imagens e não mudam de cor. Em fundos escuros, sua nitidez precisa de avaliação visual (seção 9).
- Ícones salvos fora das listas do app aparecem como o ícone padrão (estrela nos botões, pessoa nos perfis). Todos os ícones oferecidos hoje foram testados.
- A exclusão de conta só foi testada com Firebase simulado. Faça o teste real com uma conta de teste antes da apresentação.
- Se a rede falhar logo após a confirmação da senha, os dados podem ser apagados com a conta ainda ativa. Repetir a exclusão conclui o processo.

### Resultado depois das correções

| Medida | Antes | Depois |
|---|---:|---:|
| Testes Flutter | 432 | 452 |
| Passaram | 333 | 382 |
| Falharam | 98 | 69 |
| Pulados | 1 | 1 |
| Regras do Firestore (não alteradas, não reexecutadas) | 30 de 30 | 30 de 30 |
| Cenários de layout com estouro | 66 de 204 | 42 de 204 |
| Build de release sem flag | Falha | Conclui |
| APK release | 86,0 MB | 85,6 MB |

Os 20 testes novos cobrem os ícones, a escolha de voz, o contraste dos botões, a exclusão de dados e de conta e os nomes de categoria. A suíte final rodou duas vezes com a mesma lista de reprovações.

**As 69 reprovações restantes** são dos defeitos de severidade média ou baixa, ainda não corrigidos:

| Defeito | Reprovações |
|---|---:|
| D13 Estouros de layout | 42 |
| D12 Controles sem nome | 8 |
| D10 Emails recusados | 3 |
| D14 Selo e marca de seleção | 3 |
| D15 Alvos de toque | 3 |
| D17 Textos secundários | 3 |
| D11 Modo daltonismo em botões personalizados | 2 |
| D18 Delta E abaixo do critério | 2 |
| D8 Categoria excluída na prancha aberta | 1 |
| D9 Recuperação de senha | 1 |
| D16 Fonte sem uso | 1 |

Com fonte padrão, ainda há estouros em 3 cenários a 360x640, 4 a 320x568 e 10 na horizontal.

### Segunda rodada: layout e leitor de tela

| ID | Antes | Depois | Situação |
|---|---|---|---|
| D13 | Estouros nos 4 jogos, em gerenciar perfis, na seleção de perfil vazia e no diálogo de novo botão | Nenhum estouro nas 18 telas, 6 tamanhos e 2 escalas de fonte | Corrigido |
| D12 | Chave de dica, mostrar senha, limpar barra de fala e seletores de cor e ícone sem nome | Todos têm nome; os seletores também anunciam qual opção está selecionada | Corrigido |

**Mudanças visíveis nos jogos**, que passam a usar um layout comum (`lib/widgets/layout_jogo.dart`):

- **Em pé:** a tela inteira rola. Antes, só as alternativas rolavam, e o cabeçalho ficava fixo. Em telas pequenas, a pergunta pode sair de vista enquanto a pessoa rola até as últimas alternativas.
- **Deitado:** a pergunta fica à esquerda e as alternativas, à direita, com rolagem própria.
- **Cartões:** nos jogos "Qual é?" e "Emoções", a imagem se ajusta ao tamanho do cartão, em vez de ter altura fixa.

As telas foram renderizadas com fontes e imagens reais para inspeção visual, em ambiente de teste. Essa renderização troca sombras por contornos pretos, então a aparência final deve ser confirmada no celular.

| Medida | Após a 1ª rodada | Após a 2ª rodada |
|---|---:|---:|
| Testes Flutter | 452 | 482 |
| Passaram | 382 | 461 |
| Falharam | 69 | 20 |
| Pulados | 1 | 1 |
| Cenários de layout com estouro | 42 de 204 | 0 de 216 |
| Build de release sem flag | Conclui | Conclui |

Os testes novos incluem a tela de gerenciar perfis vazia (12 de layout e 4 de acessibilidade) e 14 que conferem os nomes anunciados pelo leitor de tela. A suíte final rodou duas vezes com a mesma lista de reprovações.

**As 20 reprovações restantes:**

| Defeito | Reprovações |
|---|---:|
| D17 Textos secundários (inclui "Crie um perfil diferente...", 2,55:1, encontrado pelo teste novo) | 4 |
| D10 Emails recusados | 3 |
| D14 Selo e marca de seleção | 3 |
| D15 Alvos de toque | 3 |
| D11 Modo daltonismo em botões personalizados | 2 |
| D18 Delta E abaixo do critério | 2 |
| D8 Categoria excluída na prancha aberta | 1 |
| D9 Recuperação de senha | 1 |
| D16 Fonte sem uso | 1 |

**Reavaliação da WCAG (seção 5) após as correções:**

| Critério | Antes | Depois | Observação |
|---|---|---|---|
| 1.3.4 Orientação | Parcial | Atende | Em pé e deitado funcionam nas telas testadas |
| 1.4.3 Contraste mínimo | Não atende | Parcial | Botões de comunicação corrigidos; faltam D14 e D17 |
| 1.4.10 Reflow | Não atende | Parcial | Sem estouros até 130% de fonte, o limite do app; o critério considera ampliação maior |
| 4.1.2 Nome, função, valor | Não atende | Atende nas telas testadas | Confirmar com TalkBack |

O critério 1.1.1 segue parcial: a foto do jogo "Qual é?", a foto de "Emoções" e o círculo de "Cores" (jogo depois retirado) não são descritos ao leitor de tela. Descrevê-los exige decidir como não entregar a resposta do jogo.

**Depende de confirmação manual:** os testes automáticos só garantem que os nomes existem. Se o TalkBack os lê bem e se a navegação faz sentido só por áudio, só o roteiro da seção 9 mostra.

### Terceira rodada: fluxos de conta e personalização

| ID | Antes | Depois | Situação |
|---|---|---|---|
| D8 | Categoria excluída continuava na prancha aberta | Some da lista e das abas assim que é excluída | Corrigido |
| D9 | Sem recuperação de senha na interface | "Esqueci minha senha" no login envia o link por email | Corrigido; confirmar o recebimento no celular |
| D10 | Recusava `nome+escola@gmail.com`, `contato@clinica.online` e `contato@terapia.saude` | Aceitos, inclusive com espaço no fim, comum em teclados de celular | Corrigido |
| D11 | Modo daltonismo não alcançava botões personalizados | Botões em categorias fixas seguem a paleta; em categorias personalizadas, usam uma cor equivalente, e a cor salva não muda | Corrigido |

**Decisões de comportamento a conhecer:**

- **Recuperação de senha:** a resposta não informa se o email tem conta ("Se houver uma conta com esse email..."). Isso evita revelar quem está cadastrado e dispensa a consulta depreciada `fetchSignInMethodsForEmail`, que a proteção contra enumeração de emails do Firebase pode deixar sem resposta útil.
- **Email:** a validação do app ficou propositalmente ampla, e quem confirma a existência é o Firebase, no login.
- **Cor dos botões:** em categorias fixas, o botão personalizado usa a cor da categoria, mesmo que tenha outra cor salva.
- **Cor do perfil:** não muda no modo daltonismo, porque a tela de configurações promete adaptar "categorias e botões".

| Medida | Após a 2ª rodada | Após a 3ª rodada |
|---|---:|---:|
| Testes Flutter | 482 | 501 |
| Passaram | 461 | 487 |
| Falharam | 20 | 13 |
| Pulados | 1 | 1 |
| Cenários de layout com estouro | 0 de 216 | 0 de 216 |
| Build de release sem flag | Conclui | Conclui |

A suíte final rodou duas vezes com a mesma lista de reprovações. As regras do Firestore não foram alteradas nem reexecutadas nestas rodadas.

**As 13 reprovações restantes**, todas de acabamento ou de critério próprio:

| Defeito | Reprovações |
|---|---:|
| D17 Textos secundários | 4 |
| D14 Selo e marca de seleção | 3 |
| D15 Alvos de toque | 3 |
| D18 Delta E abaixo do critério definido neste trabalho | 2 |
| D16 Fonte sem uso | 1 |

## 13. Estado em 24/11/2026

### O que mudou no app depois das rodadas anteriores

| Mudança | Detalhe |
|---|---|
| Vocabulário fixo novo | **38 botões em 6 categorias**: Núcleo (12), Pessoas (5), Necessidades (6), Sentimentos (4), Coisas e lugares (6), Social (5). Substitui as 5 categorias e 20 botões. Pictogramas ARASAAC |
| Migração de categorias | Botões personalizados de perfis antigos vão para a categoria nova equivalente (Ações → Necessidades, Objetos → Coisas e lugares, Emoções → Sentimentos, Negação → Núcleo). **Ainda não testada com um perfil antigo real** |
| Layout de tablet | Categorias em blocos coloridos lado a lado, distribuídos em linhas que fecham exatamente (células de 120 a 200 dp). Telas de login, modo, jogos, perfis e configurações têm largura máxima |
| Modo seguro (cadeado) | PIN de 4 dígitos guardado no aparelho. Com o cadeado ligado, a comunicação esconde voltar, "+" e menu e bloqueia a exclusão por pressão longa; os jogos não voltam ao menu. "Esqueci o PIN" pede a senha da conta. Responde ao ponto de discussão da seção 4 sobre configurações acessíveis à criança |
| Excluir conta | Passou a exigir a palavra EXCLUIR, além da senha |
| Celular deitado | Na comunicação, sem barra superior: só as abas de categoria e botões mais densos |
| Jogo "Cores" retirado | Restam 3 jogos: Qual é?, Emoções e Minha Rotina |

### Resultado da suíte em 24/11/2026

Executada em 24/11/2026 com `flutter test`, sem alteração nos arquivos de teste desde o último commit.

| Medida | Rodada 3 (seção 11) | 24/11/2026 |
|---|---:|---:|
| Testes Flutter | 501 | **476** |
| Passaram | 487 | **462** |
| Falharam | 13 | **13** |
| Pulados | 1 | 1 |

**Por que o total caiu de 501 para 476:** a remoção do jogo "Cores" tirou os testes dele (25 testes a menos, a maioria em `jogos_test.dart`, mais os cenários de layout e de rótulos do jogo). Nenhum teste novo falhou e nenhum defeito foi reaberto. **Qualquer menção a 501 testes no texto do TCC deve ser trocada por 476.**

As 13 reprovações são as mesmas da seção 11, todas de acabamento ou de critério definido pelo próprio trabalho:

| Defeito | Reprovações |
|---|---:|
| D17 Textos secundários | 4 |
| D14 Selo e marca de seleção | 3 |
| D15 Alvos de toque | 3 |
| D18 Delta E abaixo do critério definido neste trabalho | 2 |
| D16 Fonte sem uso | 1 |

As regras do Firestore (30 de 30) não foram alteradas nem reexecutadas desde a primeira rodada.

### Ambiente e lacunas

- **Emulador:** o Android Studio passou a executar um emulador (Android 16, API 36) e há um dispositivo virtual de tablet. O app roda neles, e o fluxo de recuperação de senha e de exclusão de conta foi confirmado no emulador. Números de desempenho do emulador não representam um celular real.
- **Modo seguro:** não tem testes automatizados. Incluí-los mudaria o total de testes acima.
- **Ainda sem execução em celular real:** TalkBack, voz sem internet, troca de voz sem rede, latência da fala, desempenho (`tool/medir_desempenho.ps1`) e a migração de um perfil antigo com botões personalizados. O roteiro está na seção 9; acrescente a ele: ligar e desligar o cadeado, recuperar o acesso pelo "Esqueci o PIN", e conferir o tablet em pé e deitado.
- **Avaliação por especialistas e usuários:** não realizada. O vocabulário novo ainda precisa de revisão por especialista.
- **Logo da abertura:** a tela de abertura ainda usa tamanho fixo de 320.

## 14. Estado em 26/11/2026

### O que mudou

| Mudança | Detalhe |
|---|---|
| Fixação de tela | Com o cadeado ligado, o app usa a fixação de tela do Android e volta a se fixar quando é reaberto. Solta ao desativar o cadeado |
| Toques repetidos | Toques na palavra que está sendo falada são ignorados. Outro botão interrompe e fala a nova palavra |
| Montagem de frases | A caixa de fala acumula as palavras, fica fixa no topo, limpa sozinha 15 s após a última palavra e tem botão de limpar. Responde ao primeiro ponto de discussão da seção 4 e à observação sobre a barra de fala na heurística 3 (seção 6) |
| Jogos | "Qual é?" e "Emoções" não falam ao entrar. Os três jogos carregam as figuras ao abrir. *(Em 01/12/2026: nos três jogos, tocar numa opção fala o nome dela; a troca de fase não fala sozinha.)* |
| Fotos menores | 8 fotos reduzidas para no máximo 900 px: de cerca de 24 MB para 1,5 MB |
| Conta mantida conectada | **Defeito corrigido:** a tela de abertura pedia login a cada abertura, mesmo com a conta conectada |
| Seta de voltar | Na comunicação, volta para "Escolha um modo", e não mais para a seleção de perfil |
| Fonte sem uso | **D16 corrigido:** `WDXLLubrifontTC` (10,3 MB) saiu do `pubspec.yaml` e não vai mais no APK |

### Resultado da suíte

Executada em 26/11/2026 com `flutter test` (Flutter 3.38.3).

| Medida | 24/11/2026 | 26/11/2026 |
|---|---:|---:|
| Testes Flutter | 476 | **484** |
| Passaram | 462 | **471** |
| Falharam | 13 | **12** |
| Pulados | 1 | 1 |
| Regras do Firestore (reexecutadas em 26/11) | não reexecutadas | **30 de 30** |
| Total com as regras | 506 | **514** (501 passaram, 12 falharam, 1 pulado) |

| Conjunto | Testes | Passaram | Falharam | Pulados |
|---|---:|---:|---:|---:|
| Modelos de dados | 13 | 13 | 0 | 0 |
| Serviço de perfis, categorias e botões | 29 | 29 | 0 | 0 |
| Autenticação | 17 | 17 | 0 | 0 |
| Voz e preferências de acessibilidade | 21 | 21 | 0 | 0 |
| Modo seguro (fixação de tela) | 2 | 2 | 0 | 0 |
| Imagens e fontes empacotadas | 6 | 6 | 0 | 0 |
| Cores: contraste e daltonismo simulado | 18 | 13 | 5 | 0 |
| Jogos | 21 | 21 | 0 | 0 |
| Prancha de comunicação | 22 | 22 | 0 | 0 |
| Categorias e daltonismo | 9 | 9 | 0 | 0 |
| Abertura do app | 2 | 2 | 0 | 0 |
| Login, cadastro e avisos | 30 | 30 | 0 | 0 |
| Exclusão de conta | 6 | 6 | 0 | 0 |
| Diretrizes de acessibilidade por tela | 71 | 63 | 7 | 1 |
| Rótulos para leitor de tela | 13 | 13 | 0 | 0 |
| Layout (tamanhos de tela e escalas de fonte) | 204 | 204 | 0 | 0 |
| **Subtotal Flutter** | **484** | **471** | **12** | **1** |
| Regras do Firestore | 30 | 30 | 0 | 0 |
| **Total** | **514** | **501** | **12** | **1** |

**Os 8 testes novos** cobrem os toques repetidos (2), a frase acumulada e a limpeza automática (1), a seta de voltar (1), a fixação de tela (2) e a abertura com e sem conta conectada (2). Os testes dos jogos foram ajustados para não esperar fala na entrada. **Qualquer menção a 476 ou 501 testes no texto do TCC deve ser trocada por 484.**

As 12 reprovações restantes já constavam nas seções 11 e 13: D17 (4), D14 (3), D15 (3) e D18 (2). A do D16 deixou de ocorrer.

### Outras medidas

| Medida | Antes | 26/11/2026 |
|---|---:|---:|
| APK release universal | 85,6 MB (após a 1ª rodada de correções) | **55,8 MB** |
| `flutter analyze` | 2 avisos (primeira rodada) | 1 aviso, sobre a API depreciada `fetchSignInMethodsForEmail` |

O defeito D16 está **corrigido**: as fotos foram reduzidas (a tabela de memória da seção 7 descreve as imagens antigas) e a fonte sem uso saiu do pacote. O arquivo segue em `assets/fonts/`, fora do APK.

### Verificado no emulador (Pixel 5)

- **Fixação de tela:** o app ficou fixo ao ligar o cadeado, os gestos de início e de apps recentes não saíram dele, e a fixação voltou ao reabrir.
- **Toques repetidos:** 6 toques seguidos geraram uma fala (conferida nos registros do app) e uma palavra na caixa.
- **Frase:** acumulou, permaneceu visível ao rolar e limpou sozinha.
- **Jogos:** "Qual é?" e "Emoções" abriram sem fala, com as figuras visíveis cerca de 1 segundo depois.
- **Login:** o app reabriu na escolha de modo, sem pedir senha.

### Limites e lacunas

- **Fixação de tela:** o Android pede confirmação e permite soltar o app pelo gesto do sistema. Exigir o bloqueio de tela ao soltar depende de uma configuração do aparelho. Um bloqueio total exigiria um dispositivo gerenciado.
- **Não conferidos no emulador:** soltar a tela ao digitar o PIN, a seta de voltar (coberta por teste automatizado), "Minha Rotina", tablet e tela deitada.
- **Áudio:** ninguém ouviu a fala nesta rodada.
- **Celular real:** segue sem execução. Acrescente ao roteiro da seção 9: soltar a fixação pelo gesto do aparelho e pelo PIN, tocar várias vezes no mesmo botão ouvindo o resultado e conferir se 15 s é um tempo adequado para a limpeza.
- **Versão do Flutter:** com a 3.50.1, o build Android falha, porque ela exige um Gradle mais novo que o do projeto.

## 15. Estado atual (29/11/2026)

### O que mudou

| Mudança | Detalhe |
|---|---|
| Cores dos botões | A cor passou a seguir a classe da palavra (chave de Fitzgerald adaptada), com variante para o modo daltonismo. "cansado" e "com dor" passaram para Sentimentos |
| Grade de botões | Os botões preenchem os blocos, sem espaços vazios; tablet pequeno deitado usa o layout de tablet |
| Criar botão | Nova tela, com prévia e escolha do tipo de palavra, sem seletor de ícones |
| Guia de pictogramas | Passo a passo com botão que abre a pesquisa do ARASAAC em português do Brasil |
| Fala | A voz é preparada na abertura do app. Palavras tocadas em sequência entram em uma fila (até 4 esperando), sem cortar a anterior; o toque repetido é ignorado. Substitui a interrupção descrita na seção 14 |
| Voz nas configurações | Tipo de voz em seletor; a voz só toca em "Testar Voz" |
| Jogos | Não falam ao trocar de fase. No tablet em pé, os cartões se ajustam à altura da tela (antes, a última fileira só aparecia com rolagem) |
| Abertura | O modo comunicação abre sem esperar o banco |
| Ícone | Ícone do app com as crianças do logo |

### Resultado da suíte

Executada em 29/11/2026 com `flutter test` (Flutter 3.38.3).

| Medida | 26/11/2026 | 28/11/2026 | 29/11/2026 |
|---|---:|---:|---:|
| Testes Flutter | 484 | 506 | **513** |
| Passaram | 471 | 496 | **503** |
| Falharam | 12 | 9 | **9** |
| Pulados | 1 | 1 | 1 |

| Conjunto | Testes | Passaram | Falharam | Pulados |
|---|---:|---:|---:|---:|
| Modelos de dados | 13 | 13 | 0 | 0 |
| Serviço de perfis, categorias e botões | 29 | 29 | 0 | 0 |
| Autenticação | 17 | 17 | 0 | 0 |
| Voz e preferências de acessibilidade | 25 | 25 | 0 | 0 |
| Modo seguro (fixação de tela) | 2 | 2 | 0 | 0 |
| Imagens e fontes empacotadas | 6 | 6 | 0 | 0 |
| Cores: contraste e daltonismo simulado | 18 | 15 | 3 | 0 |
| Jogos | 23 | 23 | 0 | 0 |
| Jogos no tablet em pé | 3 | 3 | 0 | 0 |
| Prancha de comunicação | 24 | 24 | 0 | 0 |
| Categorias e daltonismo | 9 | 9 | 0 | 0 |
| Guia de pictogramas | 2 | 2 | 0 | 0 |
| Abertura do app | 2 | 2 | 0 | 0 |
| Login, cadastro e avisos | 30 | 30 | 0 | 0 |
| Exclusão de conta | 6 | 6 | 0 | 0 |
| Diretrizes de acessibilidade por tela | 75 | 68 | 6 | 1 |
| Rótulos para leitor de tela | 13 | 13 | 0 | 0 |
| Layout (tamanhos de tela e escalas de fonte) | 216 | 216 | 0 | 0 |
| **Total Flutter** | **513** | **503** | **9** | **1** |

As regras do Firestore (30 de 30) foram executadas pela última vez em 26/11/2026 e não entram no total acima.

As 9 reprovações são de acabamento visual:

| Defeito | Reprovações |
|---|---:|
| D14 Selo e marca de seleção com pouco contraste | 3 |
| D15 Alvos de toque abaixo do mínimo, em dois diálogos | 3 |
| D17 Textos secundários pouco abaixo de 4,5:1 | 3 |

**D18 corrigido:** com a nova paleta, a menor diferença entre as cores de duas classes passou o critério de 20.

### Cores dos botões

| Medida | Resultado |
|---|---|
| Menor contraste entre texto e fundo, paleta padrão | 5,90:1 (pergunta) |
| Menor contraste entre texto e fundo, modo daltonismo | 4,99:1 (pergunta) |
| Menor Delta E com daltonismo simulado, variante para daltonismo | 27,9 |
| Menor Delta E com daltonismo simulado, paleta padrão | 10,0 (substantivo e social, tritanopia) |

A classificação das palavras não foi validada por profissional. Em relação ao tutorial do ARASAAC, "acabou" é tratada como verbo (no ARASAAC, expressão social) e as palavras que nomeiam pessoas, como "mamãe" e "professor", usam amarelo (no ARASAAC, substantivos são laranja).

### Outras medidas

| Medida | 29/11/2026 |
|---|---:|
| APK release universal | 56,2 MB |
| `flutter analyze` | 1 aviso, sobre a API depreciada `fetchSignInMethodsForEmail` |

### Verificado em tablet (Lenovo Tab M9, Android 13)

Conferido em 29/11/2026, com o APK release, por capturas e gravações de tela:

- **Jogos em pé:** os três jogos abriram com todos os cartões visíveis; "Emoções" (com dica) e "Minha Rotina" foram concluídos.
- **Comunicação:** montagem de frase em pé e deitado.
- **Botão personalizado:** criação com foto do aparelho e exclusão por toque longo.
- **Modo seguro:** com o cadeado ligado, o app ficou fixado, o toque em uma palavra a levou à caixa de fala e o PIN liberou o aparelho. O primeiro toque fora do aviso do Android apenas o fecha.

### Limites e lacunas

- **Áudio:** a qualidade da fala não foi avaliada nesta rodada.
- **Celular físico:** não há neste relatório registro de execução.
- **Ainda sem verificação:** TalkBack, voz sem internet, latência da fala, desempenho (`tool/medir_desempenho.ps1`), migração de um perfil antigo com botões personalizados e uso de um pictograma baixado do ARASAAC.
- **Avaliação por especialistas e usuários:** não realizada.

## 16. Referências

BRITTO, T. C. P.; PIZZOLATO, E. B. GAIA: uma proposta de um guia de recomendações de acessibilidade de interfaces Web com foco em aspectos do Autismo. **Revista Brasileira de Informática na Educação**, v. 26, n. 2, 2018.

MACHADO, G. M.; OLIVEIRA, M. M.; FERNANDES, L. A. F. A physiologically-based model for simulation of color vision deficiency. **IEEE Transactions on Visualization and Computer Graphics**, v. 15, n. 6, p. 1291-1298, 2009.

NIELSEN, J. **10 Usability Heuristics for User Interface Design**. Nielsen Norman Group, 1994.

W3C. **Web Content Accessibility Guidelines (WCAG) 2.2**. 2023.

Conferir os dados de cada referência na fonte original antes de usar no TCC, e adequar à versão da ABNT exigida.
