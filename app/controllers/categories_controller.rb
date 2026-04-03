class CategoriesController < ApplicationController
  before_action :set_category, only: [:edit, :update, :destroy]

  def index
    @categories = current_user.categories.order(:name)
  end

  def new
    @category = current_user.categories.build
  end

  def create
    @category = current_user.categories.build(category_params)
    if @category.save
      redirect_to categories_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @category.update(category_params)
      redirect_to categories_path
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @category.transactions.any? && params[:reassign_to].blank?
      @categories = current_user.categories.where.not(id: @category.id).order(:name)
      render :edit, status: :unprocessable_entity
      return
    end

    if @category.transactions.any?
      new_category = current_user.categories.find(params[:reassign_to])
      @category.transactions.update_all(category_id: new_category.id)
    end

    @category.destroy
    redirect_to categories_path
  end

  private

  def set_category
    @category = current_user.categories.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name)
  end
end
