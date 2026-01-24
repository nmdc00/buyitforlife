class BrandsController < ApplicationController
  def index
    @brands = Brand.order(:name)
  end

  def show
    @brand = Brand.includes(:products, :reports, :events).find(params[:id])
    @reports = @brand.reports.order(reported_at: :desc).limit(50)
    @events = @brand.events.order(occurred_on: :desc).limit(20)
  end
end
