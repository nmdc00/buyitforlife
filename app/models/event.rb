class Event < ApplicationRecord
  belongs_to :brand
  belongs_to :product, optional: true

  validates :kind, presence: true
end
