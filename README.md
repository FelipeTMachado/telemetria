# Dashboard Mobile - Monitoramento SaaS

Este repositorio contem o aplicativo de controle voltado ao usuario final, desenvolvido no framework Flutter. O aplicativo proporciona a visualizacao em tempo real da saude dos servidores de infraestrutura conectados.

## Padroes de Projeto

O App foi construindo separando claramente suas responsabilidades:
- Autenticacao Baseada em Token: Comunicacao protegida via JWT com interceptacao assincrona.
- Ponto Unico de Acesso (Singleton): Toda as chamadas HTTP (POST/GET) sao concentradas na classe `ApiService`, injetando tokens em cabecalhos dinamicamente e centralizando tratamentos de erros.
- Clean UI: Separacao do componente de "Visao" (Widgets e Telas) e Logica (Controllers e Services).

## Testes Automatizados

O aplicativo e garantido por duas camadas de testes desenvolvidas nativamente com a biblioteca padrao do Flutter:
- Testes Unitarios (Unit Testing): Validacao extensiva do `ApiService` com "Mocking" completo do cliente HTTP (`http/testing`), garantindo simulacao de rede e cache de sessoes (via `SharedPreferences` em memoria).
- Testes de Interface (Widget Testing): As telas vitais (Login e Cadastro) possuem testes que avaliam a presenca correta de campos e fluxos inter-telas de forma puramente isolada de backend.

## Principais Telas

1. Splash & Auth Screen: Login e processo de criacao de contas atraves de codigos de convites gerados via API.
2. Dashboard do Usuario: Painel grafico iterando sobre as estatisticas (RAM, CPU, Rede) das maquinas autorizadas.
3. Painel Administrativo: Liberado apenas para papeis `admin` ou `super_admin`, responsavel pelo controle das contas.

## Compilacao

Verifique as dependencias:
```bash
flutter pub get
```

Execute as rotinas de seguranca (Testes):
```bash
flutter test
```

Execute no ambiente de simulacao:
```bash
flutter run
```
