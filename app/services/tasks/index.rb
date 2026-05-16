module Tasks
  class Index
    def self.call(params:)
      new(params).call
    end

    def initialize(params)
      @params = params

      @from = Date.parse(params["from"])
      @to = Date.parse(params["to"])

      @statuses = params["statuses"]
    end

    def call
      tasks = load_tasks

      occurrences = load_occurrences(tasks)

      build_calendar(tasks, occurrences)
    end

    private

    def load_tasks
      Task
        .where(user_id: @params["user_id"])
        .where("date <= ?", @to)
        .includes(:recurrence)
    end

    def load_occurrences(tasks)
      Occurrence
        .where(task_id: tasks.map(&:id))
        .where(date: @from..@to)
        .index_by { |o| [o.task_id, o.date] }
    end

    def build_calendar(tasks, occurrences)
      result = []

      (@from..@to).each do |date|
        tasks.each do |task|
          next unless occurs_on?(task, date)

          occurrence = occurrences[[task.id, date]]

          item = build_item(task, occurrence, date)

          next unless matches_status?(item)

          result << item
        end
      end

      result
    end

    def build_item(task, occurrence, date)
      {
        task_id: task.id,
        title: task.title,
        description: task.description,
        date: date,
        start_time: (occurrence&.start_time || task.start_time).strftime("%H:%M"),
        end_time: (occurrence&.end_time || task.end_time).strftime("%H:%M"),
        status: occurrence&.status || "pending"
      }
    end

    def occurs_on?(task, date)
      recurrence = task.recurrence

      return task.date == date if recurrence.nil?

      Recurrences::Evaluator.occurs?(
        recurrence,
        task.date,
        date
      )
    end

    def matches_status?(item)
      return true if @statuses.blank?

      @statuses.include?(item[:status])
    end
  end
end
