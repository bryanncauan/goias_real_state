source "https://rubygems.org"

# Versões mínimas exigidas pela vaga
ruby "3.2.0" # Ajuste para a sua versão exata do Ruby 3.2+ se necessário

gem "rails", "~> 7.1.3"
gem "sprockets-rails"
gem "uri", "~> 1.1"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "jbuilder"
gem "tzinfo-data", platforms: %i[ windows jruby ]
gem "bootsnap", require: false

# --- GEMS EXIGIDAS NA VAGA ---
gem "devise"           # Autenticação de usuários
gem "ransack"          # Buscas avançadas (filtros complexos)
gem "kaminari"         # Paginação de resultados
gem "sidekiq"          # Processamento de background jobs
gem "redis"            # Banco de dados em memória exigido pelo Sidekiq

# --- GEMS DE UTILIDADE E CLEAN CODE ---
gem "dotenv-rails", groups: [ :development, :test ] # Gerenciamento de variáveis de ambiente
gem "rubocop-rails-omakase", require: false, group: :development # Padrões de código

group :development do
  gem "web-console"
  gem "letter_opener" # Para interceptar e-mails no ambiente de desenvolvimento
  # Bullet: EXTREMAMENTE IMPORTANTE para um Pleno. Detecta queries N+1 (gargalo de performance)
  gem "bullet"
end

group :development, :test do
  gem "rspec-rails"   # Framework de testes exigido
  gem "factory_bot_rails" # Criação de dados falsos para testes (exigido)
  gem "faker"         # Gera dados aleatórios (nomes, endereços reais) para os testes e seeds
  gem "debug", platforms: %i[ mri windows ]
end

group :test do
  gem "capybara"      # Simula o navegador para testes de sistema (End-to-End)
  gem "selenium-webdriver"
  gem "simplecov", require: false # Mede a porcentagem de código coberto por testes
  gem "shoulda-matchers" # Facilita a escrita de testes de validação e associação no RSpec
end
