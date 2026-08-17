# Goiás Real Estate

Base Rails 7.1 do projeto imobiliário, com PostgreSQL, Redis, Sidekiq e RSpec.

## Requisitos

- Ruby 3.2.0 e Bundler 4.0.18
- Docker Desktop (PostgreSQL e Redis)

## Preparação

```bash
docker compose up -d
bundle install
bin/rails db:prepare
```

Por padrão, o PostgreSQL fica em `localhost:5435` e o Redis em
`localhost:6379`. As conexões podem ser alteradas com `DB_HOST`, `DB_PORT`,
`DB_USERNAME`, `DB_PASSWORD` e `REDIS_URL`.

## Executar

Em dois terminais separados:

```bash
bin/rails server
bundle exec sidekiq -C config/sidekiq.yml
```

A aplicação estará em <http://localhost:3000> e o painel inicial do Sidekiq em
<http://localhost:3000/sidekiq>.

## Testes

```bash
bundle exec rspec
```

O SimpleCov gera o relatório em `coverage/index.html` e exige cobertura mínima
de 90%.

## Dados de demonstração

O seed recria os dados do ambiente de desenvolvimento. Não o execute sobre um
banco que contenha informações que precisem ser preservadas.

```bash
bin/rails db:seed
```

Ele cria 1 administrador, 5 corretores, 10 clientes, 50 imóveis e 30 favoritos.
O acesso administrativo inicial é `admin@goiasrealestate.com.br`, com a senha
`password123`.
