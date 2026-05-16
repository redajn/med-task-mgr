module Tasks
  class Update
    class InvalidOccurrenceDateError < StandardError
      def initialize
        super("Task does not occur on given date")
      end
    end

    def self.call(task_id:, params:)
      new(task_id, params).call
    end

    def initialize(task_id, params)
      @task = Task.find(task_id)
      @params = params
    end

    def call
      puts "date present!"
      return update_occurrence if @params["date"].present?

      update_task
    end

    private

    def update_task
      ActiveRecord::Base.transaction do
        @task.update!(task_params)

        update_recurrence if @params["recurrence"].present?

        @task
      end
    end

    def update_occurrence
      date = Date.parse(@params["date"])

      validate_occurrence_date!(date)

      occurrence = Occurrence.find_or_initialize_by(
        task: @task,
        date: @params["date"]
      )

      occurrence.update!(occurrence_params)

      occurrence
    end

    def update_recurrence
      recurrence = @task.recurrence || @task.build_recurrence

      recurrence.update!(
        recurrence_type: recurrence_params["type"],
        config: recurrence_params["config"] || {}
      )

      cleanup_invalid_occurrences(recurrence)
    end

    def recurrence_params
      @params["recurrence"]
    end

    def task_params
      @params.slice(
        "title",
        "description",
        "date",
        "start_time",
        "end_time"
      )
    end

    def occurrence_params
      @params.slice(
        "status",
        "start_time",
        "end_time"
      )
    end

    def validate_occurrence_date!(date)
      recurrence = @task.recurrence

      valid =
        if recurrence.present?
          Recurrences::Evaluator.occurs?(
            recurrence,
            @task.date,
            date
          )
        else
          @task.date == date
        end

      return if valid

      raise InvalidOccurrenceDateError
    end

    def cleanup_invalid_occurrences(recurrence)
      @task.occurrences.find_each do |occurrence|
        valid = Recurrences::Evaluator.occurs?(
          recurrence,
          @task.date,
          occurrence.date
        )

        occurrence.destroy! unless valid
      end
    end
  end
end
