class FavoriteToggleService < ApplicationService
  def initialize(user, property)
    @user = user
    @property = property
  end

  def call
    favorite = @user.favorites.find_by(property: @property)

    if favorite
      favorite.destroy!
      { status: "removed", message: "Removido" }
    else
      @user.favorites.create!(property: @property)
      { status: "added", message: "Adicionado" }
    end
  end
end
