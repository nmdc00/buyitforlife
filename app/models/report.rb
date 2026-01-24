class Report < ApplicationRecord
  belongs_to :brand
  belongs_to :product, optional: true
  belongs_to :source, optional: true

  has_many :evidences

  attr_accessor :photo_url

  validates :brand, presence: true
end
