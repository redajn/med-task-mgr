module Tasks
  module Tags
    class Attach
      def self.call(task_id:, tag_name:)
        new(task_id, tag_name).call
      end

      def initialize(task_id, tag_name)
        @task_id = task_id
        @tag_name = tag_name.to_s.strip
      end

      def call
        @task = Task.find(@task_id)

        ActiveRecord::Base.transaction do
          tag = ::Tags::Create.call(
            name: @tag_name,
            user_id: @task.user_id
          )

          attach_tag(tag)

          @task.tags
        end
      end

      private

      def attach_tag(tag)
        return if @task.tags.exists?(tag.id)

        @task.tags << tag
      end
    end
  end
end
