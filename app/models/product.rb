class Product < ApplicationRecord
  belongs_to :brand
  has_many :reports
  has_many :events

  before_validation :set_slug, if: -> { name.present? && slug.blank? }

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: { scope: :brand_id }

  private

  def set_slug
    self.slug = name.to_s.parameterize
  end
end
