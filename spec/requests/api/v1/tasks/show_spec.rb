require "rails_helper"

RSpec.describe "GET /api/v1/tasks", type: :request do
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

  let(:from) { "2026-05-17" }
  let(:to)   { "2026-05-17" }

  describe "index" do
    context "without recurrence" do
      it "returns task in range" do
        get "/api/v1/tasks", params: {
          user_id: user_id,
          from: from,
          to: to
        }

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)

        expect(body.length).to eq(1)

        item = body.first

        expect(item["task_id"]).to eq(task.id)
        expect(item["title"]).to eq("Daily rounds")
        expect(item["status"]).to eq("pending")
        expect(item["date"]).to eq("2026-05-17")
      end
    end

    context "with recurrence (daily)" do
      before do
        task.create_recurrence!(
          recurrence_type: "daily",
          config: { "interval" => 1 }
        )
      end

      it "expands task across date range" do
        get "/api/v1/tasks", params: {
          user_id: user_id,
          from: from,
          to: to
        }

        body = JSON.parse(response.body)

        expect(body.length).to eq(1)
      end
    end

    context "with status filter" do
      before do
        task.create_recurrence!(
          recurrence_type: "daily",
          config: { "interval" => 1 }
        )

        task.occurrences.create!(
          date: Date.parse("2026-05-17"),
          status: "done"
        )
      end

      it "filters by status" do
        get "/api/v1/tasks", params: {
          user_id: user_id,
          from: from,
          to: to,
          statuses: [ "done" ]
        }

        body = JSON.parse(response.body)

        expect(body.length).to eq(1)
        expect(body.first["status"]).to eq("done")
      end
    end
  end
end
