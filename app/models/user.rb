class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { viewer: 0, broker: 1, admin: 2 }

  has_many :properties,
           foreign_key: :broker_id,
           inverse_of: :broker,
           dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many :favorited_properties, through: :favorites, source: :property

  validates :name, :role, presence: true

  after_commit :enqueue_welcome_email, on: :create

  private

  def enqueue_welcome_email
    SendWelcomeEmailJob.perform_later(id)
  end
end
