# app/models/pay_stub.rb
# In Ruby on Rails, ActiveRecord maps this class to the Postgres "pay_stubs" table.
class PayStub < ApplicationRecord
  belongs_to :company
  belongs_to :employee

  validates :gross_cents, numericality: { greater_than_or_equal_to: 0 }
end