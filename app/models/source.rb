class Source < ApplicationRecord
  has_many :reports

  validates :source_type, presence: true
end
