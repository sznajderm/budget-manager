class TransactionsController < ApplicationController
  before_action :set_budget
  before_action :set_transaction, only: [:edit, :update, :destroy]

  def new
    @transaction = @budget.transactions.build(date: Date.current)
    @categories = current_user.categories.order(:name)
  end

  def create
    @transaction = @budget.transactions.build(transaction_params)
    if @transaction.save
      redirect_to @budget
    else
      @categories = current_user.categories.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @categories = current_user.categories.order(:name)
  end

  def update
    if @transaction.update(transaction_params)
      redirect_to @budget
    else
      @categories = current_user.categories.order(:name)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @transaction.destroy
    redirect_to @budget
  end

  private

  def set_budget
    @budget = current_user.budgets.find(params[:budget_id])
  end

  def set_transaction
    @transaction = @budget.transactions.find(params[:id])
  end

  def transaction_params
    params.require(:transaction).permit(:description, :amount, :transaction_type, :date, :category_id)
  end
end
