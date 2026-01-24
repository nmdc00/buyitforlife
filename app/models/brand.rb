class Brand < ApplicationRecord
  has_many :products
  has_many :reports
  has_many :events

  before_validation :set_slug, if: -> { name.present? && slug.blank? }

  validates :name, presence: true, uniqueness: true
  validates :slug, presence: true, uniqueness: true

  private

  def set_slug
    self.slug = name.to_s.parameterize
  end
end
