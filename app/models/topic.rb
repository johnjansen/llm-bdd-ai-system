class Topic < ApplicationRecord
  has_many :constraint_topics, dependent: :destroy
  has_many :constraints, through: :constraint_topics

  validates :name, presence: true, uniqueness: true
  validates :description, presence: true
  validates :color, presence: true, inclusion: { in: %w[red blue green orange purple yellow pink gray] }

  scope :with_constraint_counts, -> {
    left_joins(:constraints)
      .group('topics.id')
      .select('topics.*, COUNT(constraints.id) as constraints_count')
  }

  scope :by_constraint_count_desc, -> {
    with_constraint_counts.order('constraints_count DESC, topics.name ASC')
  }

  def constraint_count
    constraints.count
  end
end
