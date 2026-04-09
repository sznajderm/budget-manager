class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :categories, dependent: :destroy
  has_many :budgets, dependent: :destroy
  has_many :bank_connections, dependent: :destroy

  after_create :seed_default_categories

  private

  def seed_default_categories
    CategorySeeder.call(self)
  end
end
