module Authorizable
  extend ActiveSupport::Concern

  included do
    helper_method :is_admin?, :is_broker?, :is_viewer?
  end

  private

  def is_admin?
    current_user&.admin? || false
  end

  def is_broker?
    current_user&.broker? || false
  end

  def is_viewer?
    current_user&.viewer? || false
  end

  def authenticate_admin!
    return if is_admin?

    redirect_to root_path,
                alert: "Acesso negado. Apenas administradores podem acessar esta área."
  end

  def authenticate_broker_or_admin!
    return if is_broker? || is_admin?

    redirect_to root_path,
                alert: "Acesso restrito a corretores e administradores."
  end
end
