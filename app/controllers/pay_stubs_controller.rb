# app/controllers/pay_stubs_controller.rb
class PayStubsController < ApplicationController
  before_action :authenticate_user!

  # BUG #1 (IDOR - Multi-Tenant Leak):
  # An AI coding agent wrote PayStub.find(params[:id]) without scoping to current_company!
  # Any logged-in user from Company A can pass ?id=999 and read Company B's pay stub.
  # FIX SHOULD BE: current_company.pay_stubs.find(params[:id])
  def show
    @pay_stub = PayStub.find(params[:id])
    render json: @pay_stub
  end

  # BUG #2 (SQL Injection):
  # Raw string interpolation into Postgres SQL instead of parameterized binding.
  # FIX SHOULD BE: current_company.pay_stubs.where("employee_name ILIKE ?", "%#{params[:q]}%")
  def search
    sql = "SELECT * FROM pay_stubs WHERE employee_name ILIKE '%" + params[:q].to_s + "%'"
    @results = ActiveRecord::Base.connection.execute(sql)
    render json: @results
  end
end