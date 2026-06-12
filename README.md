Freaky

App de academia feito em Flutter para consultar exercícios por grupo muscular.

O que o app faz


Lista exercícios buscados de uma API pública
Filtra por categoria (Peito, Costas, Pernas, Braços, Ombros, Abdômen)
Abre a tela de detalhes com imagem e descrição do exercício
Tem botão de favoritar na tela de detalhes


Tecnologias


Flutter + Dart
Pacote http para chamadas na API
Pacote cached_network_image para carregar as imagens


API

Wger — https://wger.de/api/v2/

API gratuita de exercícios físicos, sem precisar de cadastro ou chave de acesso.

Requisitos atendidos


Navegação entre telas com passagem de parâmetros
Consumo de API REST
StatefulWidget
BottomNavigationBar
Biblioteca do pub.dev (cached_network_image)
Componentes em arquivos separados


Estrutura

lib/
  models/
    exercicio.dart
  services/
    api_exercicios.dart
  screens/
    tela_principal.dart
    tela_exercicios.dart
    tela_categorias.dart
    tela_detalhes.dart
  widgets/
    card_exercicio.dart
  main.dart

Como rodar

flutter pub get
flutter run

Precisa de internet para carregar os dados da API.
