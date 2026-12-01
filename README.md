# Trabalhaki — Aplicativo Mobile (Candidatos)

Aplicativo mobile em **Flutter & Dart** voltado para candidatos da plataforma **Trabalhaki**, oferecendo descoberta transparente de vagas com salário aberto, pontuação de compatibilidade explicada (0–100), registro de interesse, match recíproco e chat pós-match integrado à API oficial (`trabalhaki-backend`).

[![Flutter](https://img.shields.io/badge/Flutter-3.x-393BE7?style=flat-square)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-12152E?style=flat-square)](https://dart.dev/)
[![Tests](https://img.shields.io/badge/Flutter%20Test-47%20testes%20aprovados-0F6B3A?style=flat-square)](https://docs.flutter.dev/testing)

---

## Repositórios do Ecossistema Trabalhaki

| Módulo | Tecnologia | Repositório |
|---|---|---|
| **Aplicativo Mobile (Candidatos)** | Flutter + Dart | [`layono0/trabalhaki-frontend`](https://github.com/layono0/trabalhaki-frontend) |
| **Portal Web (Empresas)** | React 19 + TypeScript + Vite | [`layono0/trabalhaki-web`](https://github.com/layono0/trabalhaki-web) |
| **API REST e Regras de Negócio** | Java 21 + Spring Boot 4.1 | [`layono0/trabalhaki-backend`](https://github.com/layono0/trabalhaki-backend) |

---

## Principais Funcionalidades

- **Boas-Vindas e Identidade Unificada:** tela de apresentação com a marca oficial Trabalhaki e prévia real de cartão de vaga destacando salário aberto e compatibilidade.
- **Cadastro Ágil e Login Autenticado:** criação de conta de candidato com poucos campos obrigatórios, login via JWT + Refresh Token armazenados com segurança em `flutter_secure_storage`, cache de imagens com `cached_network_image`, alternância de visibilidade de senha e redirecionamento orientativo caso uma empresa tente acessar o app mobile.
- **Descoberta de Vagas por Swipe (`VagasTab`):** cartões interativos com gestos de arrastar (`Passar` / `Tenho interesse`), botão de desfazer último descarte, filtros combináveis (modalidade, estado/UF e salário mínimo) e recuperação resiliente de falhas de rede.
- **Detalhes Transparentes e Compatibilidade Explicada (`JobDetailModal`):** faixa salarial em destaque sem truncamento, requisitos, benefícios e detalhamento ponto a ponto dos 5 critérios da pontuação (habilidades, experiência, salário, modalidade e localização).
- **Aba de Curtidas (`CurtidasTab`):** acompanhamento das vagas em que o candidato demonstrou interesse unilateral (vagas encerradas pela empresa são removidas automaticamente).
- **Modo Escuro Nativo (`ThemeController` + `AppPalette`):** alternância instantânea entre **Sistema**, **Claro** e **Escuro** persistida em `SharedPreferences`, com `ThemeExtension<AppPalette>` aplicada em todas as telas/modais, ajuste automático de ícones da barra de status, botão rápido nas telas de entrada/perfil e cartão **Aparência** na aba Perfil.
- **Matches e Chat Pós-Match (`MatchesTab` & `ChatView`):** modal de celebração sincronizado com o portal web, chat em tempo real via STOMP/WebSocket + chamadas WebRTC de voz/vídeo, bloqueio de envio até a primeira mensagem da empresa e **exclusão de conversas encerradas**.
- **Perfil Estruturado Reutilizável (`ProfileTab`):** visualização da completude do perfil, foto, preferências, verificador antifraude de certificados e editor completo em tela cheia modal com `SmartSkillInput` (commit automático de skills pendentes ao salvar) e seleção de UF via ViaCEP.

---

## Arquitetura e Estrutura de Pastas

```text
trabalhaki-frontend/
├── pubspec.yaml                       # Dependências (http, google_fonts, lucide_icons_flutter, shared_preferences, intl)
├── lib/
│   ├── main.dart                      # Entrypoint, gerenciamento de estado de autenticação e tema reativo
│   ├── theme/app_theme.dart           # Paletas WCAG AA (claro/escuro), AppPalette (ThemeExtension) e AppRadii
│   ├── models/                        # Modelos tipados (AuthUser, CandidateProfile, Job, MatchItem, ChatMessage)
│   ├── services/
│   │   ├── api_service.dart           # Integração REST com /api/v1 e renovação automática de token
│   │   └── theme_controller.dart      # Controlador persistente de ThemeMode (Sistema / Claro / Escuro)
│   ├── utils/error_messages.dart      # Tradução de erros técnicos em mensagens humanas
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── auth_screen.dart           # Boas-vindas com prévia real de cartão de vaga e ThemeToggleButton
│   │   ├── login_screen.dart          # Login alinhado ao Design System (atalho demo apenas em kDebugMode)
│   │   ├── signup_screen.dart         # Cadastro ágil de candidato
│   │   ├── main_screen.dart           # Shell de navegação (Vagas, Curtidas, Matches, Perfil)
│   │   └── tabs/                      # VagasTab, CurtidasTab, MatchesTab, ChatView, ProfileTab
│   └── widgets/
│       ├── brand_mark.dart            # Marca geométrica Trabalhaki (CustomPainter)
│       ├── job_card.dart              # Cartão de swipe com borda, elevação e carimbos WCAG AA
│       ├── job_detail_modal.dart      # Detalhes da vaga e explicação de compatibilidade
│       ├── match_modal.dart           # Modal tátil de match (cartões se encontrando)
│       ├── opportunity_tile.dart      # Item reutilizável de listas
│       ├── smart_skill_input.dart     # Input inteligente de skills com sinônimos e commit pendente
│       ├── status_view.dart           # Estados vazios e recuperação de erro
│       └── theme_toggle_button.dart   # Botão compacto Sol/Lua para alternar tema
└── test/                              # 47 testes unitários e de widget
```

---

## Como Executar Localmente

### Pré-requisitos
- Flutter SDK 3.x (Dart 3.x)
- Back-end `trabalhaki-backend` em execução na porta `8080` (`http://10.0.2.2:8080/api/v1` no emulador Android ou `http://localhost:8080/api/v1` em Web/Desktop)

### Comandos

```bash
# 1. Instalar pacotes Dart/Flutter
flutter pub get

# 2. Executar o aplicativo
flutter run

# 3. Análise estática de código
flutter analyze

# 4. Executar a suíte completa de testes automatizados (47 testes)
flutter test
```

> Em modo debug (`kDebugMode`), a tela de login disponibiliza configuração da URL do servidor e botão de preenchimento rápido da conta de demonstração (`candidato@trabalhaki.com`). Em builds de produção (`release`), ambos ficam ocultos automaticamente.

---

## Qualidade e Testes Automatizados

- **Análise Estática:** `flutter analyze --no-fatal-infos` com 0 erros e 0 alertas.
- **Testes Automatizados (47/47 aprovados):** inclui `dark_mode_test.dart`, `closed_conversation_test.dart`, `api_service_test.dart`, `vagas_swipe_test.dart`, `match_modal_test.dart`, `job_detail_modal_test.dart`, `discovery_recovery_test.dart`, `smart_skill_input_test.dart`, `profanity_filter_test.dart`, `realtime_call_test.dart`, `phase4_quality_test.dart` e `widget_test.dart`.

### Como Testar Localmente (Tags, Moderação, ViaCEP e WebRTC)

1. **Tag Input & ViaCEP:** em **Editar Perfil Profissional**, digite um CEP válido (ex.: `01001-000`) para preencher Cidade/UF via ViaCEP e digite `JS` ou `ReactJS` no campo de competências para ver a sugestão semântica.
2. **Filtro Anti-Xingamento:** digite `p.u.t.a` ou `c@r@lh0` no cadastro, perfil ou chat para ver o `errorText` imediato sem apagar o rascunho.
3. **Chat Tempo Real & Chamada WebRTC:** abra uma conversa em que a empresa já enviou a primeira mensagem e toque nos ícones de voz ou vídeo no topo do chat para iniciar ou receber chamadas Web ↔ Flutter.
