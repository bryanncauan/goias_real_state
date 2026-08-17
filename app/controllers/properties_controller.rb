class PropertiesController < ApplicationController
  before_action :authenticate_user!, except: %i[index show]
  before_action :authenticate_broker_or_admin!, except: %i[index show favorite]
  before_action :set_property, only: %i[show edit update destroy favorite]
  before_action :authorize_property_management!, only: %i[edit update destroy]

  def index
    @q = Property.ransack(params[:q])
    @properties = @q.result(distinct: true)
                    .includes(:broker)
                    .order(created_at: :desc)
                    .page(params[:page])
                    .per(12)
  end

  def show; end

  def new
    @property = current_user.properties.build
  end

  def create
    @property = current_user.properties.build(property_params)

    if @property.save
      redirect_to @property, notice: "Imóvel cadastrado com sucesso."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit; end

  def update
    if @property.update(property_params)
      redirect_to @property, notice: "Imóvel atualizado com sucesso."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @property.destroy!
    redirect_to properties_path, notice: "Imóvel removido com sucesso."
  end

  def my_properties
    @properties = current_user.properties
                              .includes(:broker)
                              .order(created_at: :desc)
                              .page(params[:page])
                              .per(10)
  end

  def favorite
    favorite = current_user.favorites.find_by(property: @property)

    if favorite
      favorite.destroy!
      render json: { status: "removed", message: "Removido dos favoritos" }
    else
      current_user.favorites.create!(property: @property)
      render json: { status: "added", message: "Adicionado aos favoritos" },
             status: :created
    end
  rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique
    render json: { status: "error", message: "Não foi possível atualizar o favorito" },
           status: :unprocessable_content
  end

  private

  def set_property
    @property = Property.find(params[:id])
  end

  def authorize_property_management!
    return if is_admin? || @property.broker_id == current_user.id

    redirect_to properties_path,
                alert: "Você não tem permissão para alterar este imóvel."
  end

  def property_params
    params.require(:property).permit(
      :title, :description, :price, :bedrooms, :bathrooms, :area,
      :address_street, :address_number, :address_neighborhood, :address_city,
      :address_state, :address_zip_code, :status, :property_type
    )
  end
end
