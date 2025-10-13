class TopicsController < ApplicationController
  before_action :set_topic, only: [:show, :edit, :update, :destroy]

  def index
    @topics = Topic.by_constraint_count_desc.includes(:constraints)
  end

  def show
    @constraints = @topic.constraints.includes(:constraint_type)
  end

  def new
    @topic = Topic.new
  end

  def create
    @topic = Topic.new(topic_params)

    if @topic.save
      redirect_to @topic, notice: 'Topic was successfully created.'
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @topic.update(topic_params)
      redirect_to @topic, notice: 'Topic was successfully updated.'
    else
      render :edit
    end
  end

  def destroy
    constraint_count = @topic.constraint_count

    if constraint_count > 0
      flash[:warning] = "This topic is used by #{constraint_count} constraints"
      # In a real app, you might want to show a confirmation page
      # For now, we'll proceed with deletion and remove the associations
      @topic.constraint_topics.destroy_all
    end

    @topic.destroy
    redirect_to topics_path, notice: 'Topic was successfully deleted.'
  end

  private

  def set_topic
    @topic = Topic.find(params[:id])
  end

  def topic_params
    params.require(:topic).permit(:name, :description, :color)
  end
end
