class ImportsController < ApplicationController
  before_action :set_budget

  def new
  end

  def create
    if params[:confirm].present?
      import_confirmed
    else
      preview_upload
    end
  end

  private

  def set_budget
    @budget = current_user.budgets.find(params[:budget_id])
  end

  def preview_upload
    if params[:file].blank?
      redirect_to new_budget_import_path(@budget), alert: "Please select a CSV file."
      return
    end

    csv_content = params[:file].read.force_encoding("UTF-8")
    @service = CsvImportService.new(csv_content, current_user, @budget)
    @result = @service.parse
    @csv_data = csv_content

    render :create, status: :unprocessable_entity
  end

  def import_confirmed
    csv_content = params[:csv_data]
    service = CsvImportService.new(csv_content, current_user, @budget)
    service.parse
    @result = service.import

    redirect_to budget_path(@budget), notice: "Successfully imported #{@result[:imported]} transactions."
  end
end
