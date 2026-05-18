module Tasks
  class Index
    def self.call(params:)
      new(params).call
    end

    def initialize(params)
      @params = params

      validate_params!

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
        .index_by { |o| [ o.task_id, o.date ] }
    end

    def build_calendar(tasks, occurrences)
      result = []

      (@from..@to).each do |date|
        tasks.each do |task|
          next unless occurs_on?(task, date)

          occurrence = occurrences[[ task.id, date ]]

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
        start_time: (occurrence&.start_time || task.start_time)&.strftime("%H:%M"),
        end_time: (occurrence&.end_time || task.end_time)&.strftime("%H:%M"),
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

    def validate_params!
      validate_presence!
      validate_dates!
      validate_range!
    end

    def validate_presence!
      raise ValidationError, "from is required" if @params["from"].blank?
      raise ValidationError, "to is required" if @params["to"].blank?
    end

    def validate_dates!
      Date.parse(@params["from"])
      Date.parse(@params["to"])
    rescue Date::Error
      raise ValidationError, "invalid date format"
    end

    def validate_range!
      from = Date.parse(@params["from"])
      to = Date.parse(@params["to"])

      raise ValidationError, "from must be <= to" if from > to

      if (to - from).to_i > 366
        raise ValidationError, "range is too large"
      end
    end
  end
end
