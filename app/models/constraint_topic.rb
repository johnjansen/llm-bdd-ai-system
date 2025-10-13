class ConstraintTopic < ApplicationRecord
  belongs_to :constraint
  belongs_to :topic

  validates :constraint_id, uniqueness: { scope: :topic_id }
end
