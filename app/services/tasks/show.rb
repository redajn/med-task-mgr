module Tasks
  class Show
    def self.call(task_id:, date: nil)
      new(task_id, date).call
    end

    def initialize(task_id, date)
      @task = Task.find(task_id)
      @date = date.present? ? Date.parse(date) : nil
    end

    def call
      return task_view unless @date

      raise ActiveRecord::RecordNotFound, "Task does not occur on #{@date}" unless occurs?

      occurrence = find_occurrence

      task_view(occurrence)
    end

    private

    def task_view(occurrence = nil)
      {
        task_id: @task.id,
        title: @task.title,
        description: @task.description,
        date: task_date,
        start_time: start_time(occurrence),
        end_time: end_time(occurrence),
        status: status(occurrence)
      }
    end

    def occurs?
      return @task.date == @date if @task.recurrence.nil?

      Recurrences::Evaluator.occurs?(
        @task.recurrence,
        @task.date,
        @date
      )
    end

    def task_date
      @date || @task.date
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
