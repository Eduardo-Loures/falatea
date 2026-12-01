<p align="center">
  <img src="assets/logo/falatea.png" alt="Logo do FalaTEA" width="260">
</p>

<h1 align="center">FalaTEA</h1>

<p align="center">
  Aplicativo de Comunicação Aumentativa e Alternativa (CAA) para pessoas com Transtorno do Espectro Autista (TEA).
</p>

<p align="center">
  <a href="https://eduardo-loures.github.io/falatea/"><strong>Conheça o site do projeto</strong></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Firebase-Auth%20%2B%20Firestore-FFCA28?logo=firebase&logoColor=white" alt="Firebase">
  <img src="https://img.shields.io/badge/Cloudinary-Imagens-3448C5?logo=cloudinary&logoColor=white" alt="Cloudinary">
  <img src="https://img.shields.io/badge/Plataforma-Android-3DDC84?logo=android&logoColor=white" alt="Android">
</p>

---

## Sobre o projeto

**FalaTEA** é um aplicativo de CAA (Comunicação Aumentativa e Alternativa) pensado para ajudar pessoas com TEA a se comunicarem através de pictogramas falados. O app converte toques em botões de comunicação em fala, permitindo que a criança monte frases simples tocando em imagens organizadas por categoria (Núcleo, Pessoas, Necessidades, Sentimentos, Coisas e lugares, Social).

Além da comunicação, o app conta com **perfis independentes** (um por criança/usuário), **jogos educativos** para reforçar vocabulário, emoções e rotinas, um **modo daltonismo** com paleta de cores acessível e um **modo seguro** (cadeado com PIN) para a criança usar sozinha.

## Funcionalidades

### Comunicação
- **Vocabulário fixo de 38 botões** em 6 categorias (Núcleo, Pessoas, Necessidades, Sentimentos, Coisas e lugares, Social), mais categorias personalizadas criadas pelo usuário.
- **Botões personalizados** com texto, ícone ou foto da galeria.
- **Síntese de voz (TTS)** em português do Brasil, com voz masculina/feminina e ajuste de velocidade e tom.
- **Montagem de frases**: cada palavra é falada ao toque e se acumula na caixa de fala (por exemplo, "Eu quero mais"), fixa no topo da tela. A caixa limpa sozinha 15 segundos após a última palavra ou pelo botão **X**.
- **Toques repetidos**: enquanto uma palavra está sendo falada, novos toques nela são ignorados, sem recomeçar a fala nem repetir a palavra na caixa. Tocar em outro botão interrompe e fala a nova palavra.
- **Celular e tablet**, em pé ou deitado: no celular, abas de categoria; no tablet, as categorias aparecem em blocos coloridos lado a lado.
- **Modo seguro (cadeado)**: com um PIN de 4 dígitos, a criança só usa os botões de fala e os jogos, sem voltar ao menu, criar ou excluir botões nem abrir configurações. "Esqueci o PIN" pede a senha da conta.
- **App fixo na tela**: ao ligar o cadeado, o app usa a fixação de tela do Android para a criança não sair para outros aplicativos, e volta a se fixar quando é reaberto. O Android pede confirmação e permite soltar pelo gesto do sistema; para exigir o bloqueio de tela do aparelho ao soltar, ative essa opção em "Fixação de apps" nas configurações do Android.

### Perfis e conta
- **Autenticação** com e-mail e senha (Firebase Auth), incluindo recuperação de senha. A conta continua conectada ao fechar e reabrir o app.
- **Exclusão de conta** pelo app: pede a senha e a palavra EXCLUIR, e apaga perfis, categorias e botões. As fotos enviadas ao Cloudinary não são apagadas.
- **Múltiplos perfis** por conta: cada perfil tem nome, foto, cor e ícone próprios, e mantém seus próprios botões e categorias.
- **Sincronização na nuvem**: perfis, categorias e botões ficam salvos no Cloud Firestore e as fotos no Cloudinary, então nada se perde ao trocar de aparelho.

### Jogos educativos
| Jogo | Objetivo |
|------|----------|
| **Qual é?** | Associar uma foto real ao pictograma correspondente. |
| **Emoções** | Reconhecer expressões faciais (feliz, triste, bravo, cansado). |
| **Minha Rotina** | Colocar em ordem os passos de atividades do dia a dia (escovar os dentes, tomar banho, dormir…). |

Os jogos têm estrelas como recompensa e um botão de ajuda. Nos três jogos, tocar numa opção fala o nome dela. Em **Qual é?** e **Emoções**, nada é falado ao entrar: a palavra toca pelo botão de ouvir.

### Acessibilidade
- **Modo daltonismo**: troca as cores das categorias e dos jogos por uma paleta acessível (baseada em Okabe-Ito).
- **Avisos padronizados** para erros, confirmações e exclusões.
- Tamanho de fonte do sistema respeitado até um limite seguro, para não quebrar o layout.

## Tecnologias utilizadas

| Categoria         | Tecnologia                                  |
|-------------------|----------------------------------------------|
| Framework         | [Flutter](https://flutter.dev)               |
| Linguagem         | [Dart](https://dart.dev)                      |
| Autenticação      | [Firebase Auth](https://firebase.google.com/products/auth) |
| Banco de dados    | [Cloud Firestore](https://firebase.google.com/products/firestore) |
| Armazenamento de imagens | [Cloudinary](https://cloudinary.com) |
| Gerenciamento de estado | [Provider](https://pub.dev/packages/provider) |
| Persistência local| [shared_preferences](https://pub.dev/packages/shared_preferences) |
| Texto-para-fala   | [flutter_tts](https://pub.dev/packages/flutter_tts) |
| Seleção de imagens| [image_picker](https://pub.dev/packages/image_picker) |
| Requisições HTTP  | [http](https://pub.dev/packages/http) |

## Estrutura do projeto

```
lib/
├── games/          # Jogos educativos (Qual é?, Emoções, Minha Rotina)
├── models/         # Modelos de dados (Perfil, BotaoAAC)
├── pages/          # Telas do aplicativo
├── services/       # Regras de negócio (Auth, Perfis, TTS, Cloudinary, Acessibilidade, Modo seguro)
├── utils/          # Paleta de cores acessível
└── widgets/        # Componentes reutilizáveis (avisos, PIN, layout dos jogos, largura máxima)
docs/               # Site de apresentação (GitHub Pages)
firestore.rules     # Regras de segurança do Firestore
test/               # Testes automatizados (unidade, widget, layout) e relatório de validação
test_firestore/     # Testes das regras do Firestore (emulador, requer Java 21)
```

## Testes

```bash
flutter test            # testes do app, com Firebase simulado em memória

cd test_firestore       # regras do Firestore (requer Java 21)
npm install
npm test
```

O resultado e os defeitos conhecidos estão em [`test/RELATORIO_VALIDACAO.md`](test/RELATORIO_VALIDACAO.md).

## Como executar

### Pré-requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado e configurado. O projeto é compilado com o **Flutter 3.38.3**; com a 3.50.1 o build Android falha, porque ela exige um Gradle mais novo que o do projeto.
- Um projeto no [Firebase Console](https://console.firebase.google.com/) com **Authentication** (e-mail/senha) e **Cloud Firestore** habilitados.
- Uma conta no [Cloudinary](https://cloudinary.com) com um *upload preset* do tipo **unsigned**.

### Passo a passo

```bash
# Clone o repositório
git clone https://github.com/Eduardo-Loures/falatea.git
cd falatea

# Instale as dependências
flutter pub get
```

1. Adicione o arquivo `google-services.json` do seu projeto Firebase em `android/app/` (esse arquivo não é versionado, por conter credenciais do projeto).
2. Publique as regras de segurança do Firestore usando o conteúdo de `firestore.rules` (pelo Console do Firebase ou com `firebase deploy --only firestore:rules`).
3. Configure `cloudName` e `uploadPreset` em `lib/services/cloudinary_service.dart` com os dados da sua conta Cloudinary.

```bash
# Rode o app em um emulador ou dispositivo conectado
flutter run
```

## Equipe

Projeto desenvolvido pelo **Grupo FalaTEA**, do curso de Engenharia de Computação (10º semestre):

- Eduardo Henrique Piellusch Loures ([@Eduardo-Loures](https://github.com/Eduardo-Loures))
- Fábio Machado de Moraes
- Polyana Pachel Lavrador
- Vinicius Fernandes Dutra

## Créditos

Pictogramas: Sergio Palao. Origem: [ARASAAC](https://arasaac.org). Licença: CC BY-NC-SA. Propriedade: Governo de Aragão (Espanha).
