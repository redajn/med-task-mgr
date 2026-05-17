require "rails_helper"

RSpec.describe "POST /api/v1/tasks", type: :request do
  describe "creating task" do
    context "without recurrence" do
      let(:params) do
        {
          user_id: 1,
          title: "Call patient",
          description: "Need follow-up",
          date: "2026-05-17",
          start_time: "09:00",
          end_time: "10:00"
        }
      end

      it "creates task" do
        expect {
          post "/api/v1/tasks", params: params
        }.to change(Task, :count).by(1)

        expect(response).to have_http_status(:created)

        body = JSON.parse(response.body)

        expect(body["title"]).to eq("Call patient")
        expect(body["description"]).to eq("Need follow-up")
        expect(body["user_id"]).to eq(1)

        expect(Recurrence.count).to eq(0)
      end
    end

    context "with recurrence" do
      let(:params) do
        {
          user_id: 1,
          title: "Daily rounds",
          description: "Morning rounds",
          date: "2026-05-17",
          start_time: "08:00",
          end_time: "09:00",
          recurrence: {
            type: "daily",
            config: {
              interval: 1
            }
          }
        }
      end

      it "creates task with recurrence" do
        expect {
          post "/api/v1/tasks", params: params
        }.to change(Task, :count).by(1)
          .and change(Recurrence, :count).by(1)

        expect(response).to have_http_status(:created)

        recurrence = Recurrence.last

        expect(recurrence.recurrence_type).to eq("daily")
        expect(recurrence.config["interval"]).to eq("1")
      end
    end

    context "with invalid params" do
      let(:params) do
        {
          user_id: 1,
          description: "Missing title",
          date: "2026-05-17"
        }
      end

      it "returns 422" do
        post "/api/v1/tasks", params: params

        expect(response).to have_http_status(:unprocessable_entity)

        body = JSON.parse(response.body)

        expect(body["error"]).to be_present
      end
    end
  end
end
