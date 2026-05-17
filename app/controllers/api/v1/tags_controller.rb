module Api
  module V1
    class TagsController < ApplicationController
      def index
        result = Tags::Index.call(user_id: tag_params[:user_id])

        render json: result
      end

      def create
        result = Tags::Create.call(
          name: tag_params[:name],
          user_id: tag_params[:user_id]
        )

        render json: result, status: :created
      end

      def update
        result = Tags::Update.call(
          tag_id: params[:id],
          params: tag_params.to_h
        )

        render json: result
      end

      def destroy
        Tags::Destroy.call(tag_id: params[:id])

        head :no_content
      end

      private

      def tag_params
        params.permit(
          :name,
          :user_id
        )
      end
    end
  end
end
