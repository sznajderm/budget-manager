class BudgetsController < ApplicationController
  before_action :set_budget, only: [:show, :edit, :update, :destroy]

  def index
    @budgets = current_user.budgets.order(:name)
  end

  def show
    @categories = current_user.categories.order(:name)
    @transactions = @budget.transactions
      .by_category(params[:category_id])
      .by_type(params[:transaction_type])
      .by_date_range(params[:date_from], params[:date_to])
  end

  def new
    @budget = current_user.budgets.build
  end

  def create
    @budget = current_user.budgets.build(budget_params)
    if @budget.save
      redirect_to @budget
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @budget.update(budget_params)
      redirect_to @budget
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @budget.destroy
    redirect_to budgets_path
  end

  private

  def set_budget
    @budget = current_user.budgets.find_by(id: params[:id])
    redirect_to budgets_path unless @budget
  end

  def budget_params
    params.require(:budget).permit(:name, :description)
  end
end
