module Tasks
  class Show
    def self.call(task_id:, date:)
      new(task_id, date).call
    end

    def initialize(task_id, date)
      @task = Task.find(task_id)
      @date = Date.parse(date)
    end

    def call
      raise ActiveRecord::RecordNotFound unless occurs?

      occurrence = find_occurrence

      {
        task_id: @task.id,
        title: @task.title,
        description: @task.description,
        date: @date,
        start_time: start_time(occurrence),
        end_time: end_time(occurrence),
        status: status(occurrence)
      }
    end

    private

    def occurs?
      debugger
      return @task.date == @date if @task.recurrence.nil?

      Recurrences::Evaluator.occurs?(
        @task.recurrence,
        @task.date,
        @date
      )
    end

    def find_occurrence
      @task.occurrences.find_by(date: @date)
    end

    def start_time(occurrence)
      occurrence&.start_time || @task.start_time
    end

    def end_time(occurrence)
      occurrence&.end_time || @task.end_time
    end

    def status(occurrence)
      occurrence&.status || "pending"
    end
  end
end
