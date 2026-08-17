class UserMailer < ApplicationMailer
  def welcome_email(user)
    @user = user

    mail(to: @user.email, subject: "Bem-vindo ao Goiás Real Estate!")
  end

  def property_report(user, properties_count, available_count)
    @user = user
    @properties_count = properties_count
    @available_count = available_count

    mail(to: @user.email, subject: "Relatório de imóveis - Goiás Real Estate")
  end
end
