require "rails_helper"

RSpec.describe "DELETE /api/v1/tasks/:id", type: :request do
  let(:user_id) { 1 }

  let!(:task) do
    Task.create!(
      title: "Task to delete",
      description: "Will be removed",
      date: "2026-05-17",
      start_time: "08:00",
      end_time: "09:00",
      user_id: user_id
    )
  end

  describe "destroy" do
    it "deletes task" do
      expect {
        delete "/api/v1/tasks/#{task.id}"
      }.to change(Task, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end

    it "removes associated recurrence and occurrences" do
      task.create_recurrence!(
        recurrence_type: "daily",
        config: { "interval" => 1 }
      )

      task.occurrences.create!(
        date: Date.parse("2026-05-17"),
        status: "done"
      )

      expect {
        delete "/api/v1/tasks/#{task.id}"
      }.to change(Recurrence, :count).by(-1)
        .and change(Occurrence, :count).by(-1)

      expect(Task.exists?(task.id)).to be false
    end
  end
end
