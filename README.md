# Gestão de Escala de Plantões — Frontend Flutter

## Tecnologias utilizadas

- **Flutter 3.44** (Web)
- **Dart**
- **HTTP** para integração com a API REST

## Pré-requisitos

- Flutter 3.44+
- Backend rodando em `http://localhost:8080`

## Como executar

```bash
flutter pub get
flutter run -d chrome
```

## Estrutura do projeto

lib/
├── main.dart              # Ponto de entrada e navegação
├── models/
│   └── models.dart        # Entidades e enums (Profissional, Plantao, Turno, Categoria)
├── services/
│   └── api_service.dart   # Comunicação com a API REST
└── screens/
├── profissionais_screen.dart  # Listagem e CRUD de profissionais
└── escala_screen.dart         # Grade semanal de plantões

## Funcionalidades

- Cadastro, edição e exclusão de profissionais
- Filtro de profissionais por categoria
- Grade semanal de plantões (Seg–Dom)
- Criação e exclusão de plantões clicando na grade
- Destaque visual para profissionais que atingiram o limite de horas
- Navegação entre semanas
- Integração completa com a API REST

## Observações

- O frontend consome a API em `http://localhost:8080`
- Para produção, a URL base deve ser configurada em `lib/services/api_service.dart`