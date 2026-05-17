require "rails_helper"

RSpec.describe "DELETE /api/v1/tasks/:id/detach_tag", type: :request do
  let!(:task) do
    Task.create!(
      title: "Task",
      date: "2026-05-17",
      user_id: 1
    )
  end

  let!(:tag) { Tag.create!(name: "urgent", user_id: 1) }

  before do
    task.tags << tag
  end

  it "detaches tag from task" do
    expect {
      delete "/api/v1/tasks/#{task.id}/detach_tag", params: {
        tag_id: tag.id
      }
    }.to change(task.tags, :count).by(-1)

    expect(response).to have_http_status(:ok)
  end
end
