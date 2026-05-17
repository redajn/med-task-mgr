module Tasks
  module Tags
    class Detach
      def self.call(task:, tag_id:)
        new(task, tag_id).call
      end

      def initialize(task, tag_id)
        @task = task
        @tag_id = tag_id
      end

      def call
        tag = @task.tags.find(@tag_id)

        @task.tags.delete(tag)

        @task
      end
    end
  end
end
