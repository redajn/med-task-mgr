require "rails_helper"

RSpec.describe "PATCH /api/v1/tasks/:id", type: :request do
  let(:user_id) { 1 }

  let!(:task) do
    Task.create!(
      title: "Daily rounds",
      description: "Morning rounds",
      date: "2026-05-17",
      start_time: "08:00",
      end_time: "09:00",
      user_id: user_id
    )
  end

  describe "update task" do
    context "without date (task update)" do
      it "updates task fields" do
        patch "/api/v1/tasks/#{task.id}", params: {
          title: "Updated title",
          description: "Updated desc"
        }

        expect(response).to have_http_status(:ok)

        task.reload

        expect(task.title).to eq("Updated title")
        expect(task.description).to eq("Updated desc")
      end
    end

    context "with date (occurrence update)" do
      before do
        task.create_recurrence!(
          recurrence_type: "daily",
          config: { "interval" => 1 }
        )
      end

      it "updates occurrence instead of task" do
        patch "/api/v1/tasks/#{task.id}", params: {
          date: "2026-05-17",
          status: "done",
          start_time: "10:00",
          end_time: "11:00"
        }

        expect(response).to have_http_status(:ok)

        occurrence = task.occurrences.find_by(date: "2026-05-17")

        expect(occurrence).to be_present
        expect(occurrence.status).to eq("done")
        expect(occurrence.start_time.strftime("%H:%M")).to eq("10:00")
      end
    end

    context "invalid occurrence date" do
      before do
        task.create_recurrence!(
          recurrence_type: "monthly",
          config: { "day_of_month" => 20 }
        )
      end

      it "returns 422" do
        patch "/api/v1/tasks/#{task.id}", params: {
          date: "2026-05-18",
          status: "done"
        }

        expect(response).to have_http_status(:unprocessable_entity)

        body = JSON.parse(response.body)

        expect(body["error"]).to be_present
      end
    end

    context "recurrence update triggers cleanup" do
      before do
        task.create_recurrence!(
          recurrence_type: "daily",
          config: { "interval" => 1 }
        )

        task.occurrences.create!(
          date: Date.parse("2026-05-18"),
          status: "done"
        )
      end

      it "removes invalid occurrences" do
        patch "/api/v1/tasks/#{task.id}", params: {
          recurrence: {
            type: "monthly",
            config: {
              day_of_month: 1
            }
          }
        }

        expect(response).to have_http_status(:ok)

        expect(task.occurrences.count).to eq(0)
      end
    end
  end
end
