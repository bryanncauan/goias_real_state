# Goiás Real Estate - CRM Imobiliário

[![CI](https://github.com/bryanncauan/goias_real_state/actions/workflows/ci.yml/badge.svg)](https://github.com/bryanncauan/goias_real_state/actions/workflows/ci.yml)
[![Coverage](https://img.shields.io/badge/coverage-98.34%25-brightgreen.svg)](#qualidade-e-testes)
[![Ruby](https://img.shields.io/badge/Ruby-3.2.0-CC342D.svg)](https://www.ruby-lang.org/)
[![Rails](https://img.shields.io/badge/Rails-7.1-CC0000.svg)](https://rubyonrails.org/)

Sistema completo para gestão de imóveis, usuários, corretores e favoritos. A
aplicação foi projetada para lidar com catálogos crescentes, buscas complexas e
processamento assíncrono sem bloquear o ciclo principal de requisição e
resposta.

## Funcionalidades

- Autenticação e perfis de acesso com Devise: administrador, corretor e cliente.
- Cadastro e gerenciamento de imóveis com upload múltiplo de fotos via Active Storage.
- Filtros combináveis com Ransack e paginação eficiente com Kaminari.
- Favoritos interativos com Stimulus, Fetch API e atualização sem recarregar a página.
- Dashboards administrativos e de corretores com estatísticas encapsuladas em Service Objects.
- Processamento assíncrono de e-mails e relatórios com Sidekiq e Redis.
- Interface responsiva construída com HTML5 semântico, CSS Grid e Flexbox.
- Internacionalização em português brasileiro e fuso horário de Brasília.
- Testes unitários, de requisição e E2E com RSpec, Capybara e Selenium.

## Arquitetura e stack

| Camada | Tecnologia |
| --- | --- |
| Backend | Ruby 3.2.0, Ruby on Rails 7.1 |
| Banco de dados | PostgreSQL 14 |
| Filas e cache | Redis 7, Sidekiq |
| Frontend | Importmap, Turbo, Stimulus, Chart.js, CSS3 |
| Uploads | Active Storage |
| Qualidade | RSpec, Capybara, Selenium, SimpleCov, RuboCop |
| CI | GitHub Actions |

As regras de estatísticas e favoritos ficam em Service Objects, os envios de
e-mail são executados por jobs e a autorização é centralizada em concerns. Essa
separação mantém controllers pequenos e favorece testes, manutenção e evolução.

## Requisitos

- Ruby 3.2.0 e Bundler 4
- Docker e Docker Compose
- Google Chrome ou Chromium para executar os testes JavaScript

## Como executar localmente

Clone o repositório e entre no diretório do projeto:

```bash
git clone https://github.com/bryanncauan/goias_real_state.git
cd goias_real_state
```

Instale as dependências e inicie PostgreSQL e Redis:

```bash
bundle install
docker compose up -d
```

Prepare o banco de dados e os dados de demonstração:

```bash
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed
```

Inicie a aplicação:

```bash
bin/rails server
```

Em outro terminal, inicie o processamento assíncrono:

```bash
bundle exec sidekiq -C config/sidekiq.yml
```

A aplicação estará disponível em <http://localhost:3000>. O painel do Sidekiq,
restrito a administradores, fica em <http://localhost:3000/sidekiq>.

O Docker Compose expõe o PostgreSQL em `localhost:5435` e o Redis em
`localhost:6379`. As conexões podem ser customizadas com `DB_HOST`, `DB_PORT`,
`DB_USERNAME`, `DB_PASSWORD` e `REDIS_URL`.

## Qualidade e testes

Execute toda a suíte:

```bash
bundle exec rspec
```

O SimpleCov gera o relatório HTML em `coverage/index.html` e exige cobertura
mínima de 90%. Para executar o lint:

```bash
bundle exec rubocop
```

O pipeline de CI prepara PostgreSQL e Redis, executa os testes e valida o
padrão de código a cada push ou pull request direcionado à branch `main`.

## Dados de demonstração

O seed cria um administrador, cinco corretores, dez clientes, cinquenta imóveis
e trinta favoritos. Em desenvolvimento, o acesso administrativo inicial é:

- E-mail: `admin@goiasrealestate.com.br`
- Senha: `password123`

> O seed recria os dados de demonstração. Não o execute em um banco que contenha
> informações que precisem ser preservadas.

## Autor

**Bryann Cauan Oliveira Barbosa**
