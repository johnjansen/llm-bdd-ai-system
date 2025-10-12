class ConstraintsController < ApplicationController
  def index
    @constraints = Constraint.includes(:constraint_type).all
    @constraint_types = ConstraintType.all
  end

  def show
    @constraint = Constraint.find(params[:id])
  end

  def new
    @constraint = Constraint.new(scope: "general")  # Default to general scope
    @constraint_types = ConstraintType.all
  end

  def create
    @constraint = Constraint.new(constraint_params)
    
    if @constraint.save
      redirect_to @constraint, notice: "Constraint was successfully created."
    else
      @constraint_types = ConstraintType.all
      render :new
    end
  end

  def edit
    @constraint = Constraint.find(params[:id])
    @constraint_types = ConstraintType.all
  end

  def update
    @constraint = Constraint.find(params[:id])
    
    if @constraint.update(constraint_params)
      redirect_to @constraint, notice: "Constraint was successfully updated."
    else
      @constraint_types = ConstraintType.all
      render :edit
    end
  end

  def destroy
    @constraint = Constraint.find(params[:id])
    @constraint.destroy
    redirect_to constraints_path, notice: "Constraint was successfully deleted."
  end

  private

  def constraint_params
    params.require(:constraint).permit(:title, :description, :constraint_type_id, :scope, :scope_id)
  end
end
