require "rails_helper"

RSpec.describe "Favorite interaction", type: :system do
  it "toggles a property favorite without reloading the page", js: true do
    viewer = create(:user, password: "password123")
    property = create(:property)
    sign_in_as(viewer)

    visit property_path(property)
    click_button "Favoritar"

    expect(page).to have_button("Remover dos favoritos")
    expect(page).to have_css(
      ".favorite-button.is-favorited[aria-pressed='true']"
    )
    expect(viewer.favorites.reload.exists?(property: property)).to be(true)

    click_button "Remover dos favoritos"

    expect(page).to have_button("Favoritar")
    expect(page).to have_css(".favorite-button[aria-pressed='false']")
    expect(page).to have_no_css(".favorite-button.is-favorited")
    expect(viewer.favorites.reload.exists?(property: property)).to be(false)
  end
end
