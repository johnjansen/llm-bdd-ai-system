class ConstraintType < ApplicationRecord
  has_many :constraints, dependent: :destroy
  
  validates :name, presence: true, uniqueness: true
  validates :description, presence: true
end
