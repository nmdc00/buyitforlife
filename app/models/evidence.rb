class Evidence < ApplicationRecord
  belongs_to :report

  validates :kind, presence: true
end
