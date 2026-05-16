module Tasks
  class Create
    def self.call(params:)
      new(params).call
    end

    def initialize(params)
      @params = params
    end

    def call
      ActiveRecord::Base.transaction do
        task = create_task

        create_recurrence(task)

        task
      end
    end

    private

    def create_task
      Task.create!(
        title: @params["title"],
        description: @params["description"],
        user_id: @params["user_id"],
        date: @params["date"],
        start_time: @params["start_time"],
        end_time: @params["end_time"]
      )
    end

    def create_recurrence(task)
      recurrence = @params["recurrence"]

      return if recurrence.blank?

      task.create_recurrence!(
        recurrence_type: recurrence["type"],
        config: recurrence["config"] || {}
      )
    end
  end
end
