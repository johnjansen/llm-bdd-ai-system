class ConstraintTypesController < ApplicationController
  before_action :set_constraint_type, only: [:show, :edit, :update, :destroy]

  def index
    @constraint_types = ConstraintType.all
  end

  def show
    @constraints = @constraint_type.constraints.includes(:constraint_type)
  end

  def new
    @constraint_type = ConstraintType.new
  end

  def create
    @constraint_type = ConstraintType.new(constraint_type_params)

    if @constraint_type.save
      redirect_to @constraint_type, notice: 'Constraint type was successfully created.'
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @constraint_type.update(constraint_type_params)
      redirect_to @constraint_type, notice: 'Constraint type was successfully updated.'
    else
      render :edit
    end
  end

  def destroy
    @constraint_type.destroy
    redirect_to constraint_types_path, notice: 'Constraint type was successfully destroyed.'
  end

  private

  def set_constraint_type
    @constraint_type = ConstraintType.find(params[:id])
  end

  def constraint_type_params
    params.require(:constraint_type).permit(:name, :description)
  end
end
