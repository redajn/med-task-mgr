module Tasks
  class Destroy
    def self. call(task_id:)
      new(task_id).call
    end

    def initialize(task_id)
      @task = Task.find(task_id)
    end

    def call
      @task.destroy!
    end
  end
end
