module Api
  module V1
    class TasksController < ApplicationController
      def index
        result = Tasks::Index.call(params: index_params.to_h)

        render json: result
      end

      def show
        result = Tasks::Show.call(
          task_id: params[:id],
          date: params[:date]
        )

        render json: result
      end

      def create
        task = Tasks::Create.call(params: task_params.to_h)

        render json: task, status: :created
      end

      def update
        result = Tasks::Update.call(
          task_id: params[:id],
          params: task_params.to_h
        )

        render json: result
      end

      def destroy
        Tasks::Destroy.call(task_id: params[:id])

        head :no_content
      end

      private

      def task_params
        params.permit(
          :user_id,
          :title,
          :description,
          :user_id,
          :date,
          :start_time,
          :end_time,
          :status,
          recurrence: [
            :type,
            config: {}
          ]
        )
      end

      def index_params
        params.permit(
          :user_id,
          :from,
          :to,
          statuses: []
        )
      end
    end
  end
end
