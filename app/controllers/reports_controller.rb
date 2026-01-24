class ReportsController < ApplicationController
  def index
    @reports = Report.includes(:brand, :product, :source).order(reported_at: :desc).limit(200)
  end

  def show
    @report = Report.includes(:brand, :product, :source, :evidences).find(params[:id])
  end

  def new
    @report = Report.new
  end

  def create
    @report = Report.new(report_params)
    @report.reported_at ||= Time.current

    if @report.save
      if @report.photo_url.present?
        @report.evidences.create(kind: "photo", url: @report.photo_url)
      end
      redirect_to @report, notice: "Report submitted."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def report_params
    params.require(:report).permit(
      :brand_id,
      :product_id,
      :country,
      :title,
      :body_excerpt,
      :permalink,
      :reported_at,
      :purchase_date,
      :failure_date,
      :confidence_score,
      :status,
      :photo_url
    )
  end
end
