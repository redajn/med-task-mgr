require "swagger_helper"

RSpec.describe "Tasks API", type: :request do
  path "/api/v1/tasks" do
    post "Create task" do
      tags "Tasks"
      consumes "application/json"
      produces "application/json"

      parameter name: :task, in: :body, schema: {
        type: :object,
        properties: {
          user_id: { type: :integer },
          title: { type: :string },
          description: { type: :string },
          date: { type: :string, format: :date },
          start_time: { type: :string, example: "08:00" },
          end_time: { type: :string, example: "09:00" },
          recurrence: {
            type: :object,
            properties: {
              type: { type: :string, example: "daily" },
              config: { type: :object, example: { "interval": 1 } }
            }
          }
        },
        required: %w[user_id title date]
      }

      response "201", "created" do
        let(:user_id) { 1 }

        let(:task) do
          {
            user_id: user_id,
            title: "Test task",
            description: "desc",
            date: "2026-05-18",
            start_time: "08:00",
            end_time: "09:00"
          }
        end

        run_test!
      end
    end

    get "List tasks" do
      tags "Tasks"
      produces "application/json"

      parameter name: :user_id, in: :query, type: :integer
      parameter name: :from, in: :query, type: :string
      parameter name: :to, in: :query, type: :string
      parameter name: :statuses, in: :query, type: :array, items: { type: :string }

      response "200", "ok" do
        let(:user_id) { 1 }
        before do
          create_list(:task, 2, user_id: user_id)
        end

        let(:from) { "2026-01-01" }
        let(:to) { "2026-12-31" }
        let(:statuses) { [] }

        run_test!
      end
    end
  end

  path "/api/v1/tasks/{id}" do
    get "Show task" do
      tags "Tasks"
      produces "application/json"

      parameter name: :id, in: :path, type: :integer, required: true
      parameter name: :date, in: :query, type: :string

      response "200", "ok" do
        let(:user_id) { 1 }
        let(:task) { create(:task, user_id: user_id) }

        let(:id) { task.id }
        let(:date) { nil }

        run_test!
      end
    end

    patch "Update task" do
      tags "Tasks"
      consumes "application/json"
      produces "application/json"

      parameter name: :id, in: :path, type: :integer, required: true

      parameter name: :task, in: :body, schema: {
        type: :object,
        properties: {
          title: { type: :string },
          description: { type: :string },
          date: { type: :string, format: :date },
          start_time: { type: :string },
          end_time: { type: :string },
          status: { type: :string, example: "done" },
          recurrence: {
            type: :object,
            properties: {
              type: { type: :string, example: "daily" },
              config: { type: :object, example: { "interval": 1 } }
            }
          }
        }
      }

      response "200", "updated" do
        let(:user_id) { 1 }
        let(:task_record) { create(:task, user_id: user_id) }

        let(:id) { task_record.id }

        let(:task) do
          {
            title: "Updated title",
            description: "Updated",
            date: "2026-05-18"
          }
        end

        run_test!
      end
    end

    delete "Delete task" do
      tags "Tasks"

      parameter name: :id, in: :path, type: :integer, required: true

      response "204", "deleted" do
        let(:user_id) { 1 }
        let(:task) { create(:task, user_id: user_id) }

        let(:id) { task.id }

        run_test!
      end
    end
  end

  path "/api/v1/tasks/{id}/attach_tag" do
    post "Attach tag" do
      tags "Tasks"
      consumes "application/json"
      produces "application/json"

      parameter name: :id, in: :path, type: :integer, required: true

      parameter name: :body, in: :body, schema: {
        type: :object,
        properties: {
          tag_name: { type: :string }
        },
        required: [ "tag_name" ]
      }

      response "200", "ok" do
        let(:user_id) { 1 }
        let(:task) { create(:task, user_id: user_id) }
        let(:tag) { create(:tag, user_id: user_id) }

        let(:id) { task.id }

        let(:body) do
          { tag_name: "urgent" }
        end

        run_test!
      end
    end
  end

  path "/api/v1/tasks/{id}/detach_tag" do
    delete "Detach tag" do
      tags "Tasks"

      parameter name: :tag_id, in: :query, type: :integer, required: true
      parameter name: :id, in: :path, type: :integer, required: true

      response "200", "ok" do
        let(:user_id) { 1 }

        let(:task) { create(:task, user_id: user_id) }
        let(:tag)  { create(:tag, user_id: user_id) }

        let(:id) { task.id }
        let(:tag_id) { tag.id }

        before do
          task.tags << tag
        end

        run_test!
      end
    end
  end
end
