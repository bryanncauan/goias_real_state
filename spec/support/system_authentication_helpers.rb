module SystemAuthenticationHelpers
  def sign_in_as(user)
    visit new_user_session_path
    fill_in "user_email", with: user.email
    fill_in "user_password", with: user.password
    click_button "Log in"
    expect(page).to have_button("Sair")
  end
end

RSpec.configure do |config|
  config.include SystemAuthenticationHelpers, type: :system
end
