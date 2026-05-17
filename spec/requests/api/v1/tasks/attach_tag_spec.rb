require "rails_helper"

RSpec.describe "POST /api/v1/tasks/:id/attach_tag", type: :request do
  let!(:task) do
    Task.create!(
      title: "Task",
      date: "2026-05-17",
      user_id: 1
    )
  end

  let!(:tag) { Tag.create!(name: "urgent", user_id: 1) }

  it "attaches existing tag" do
    expect {
      post "/api/v1/tasks/#{task.id}/attach_tag", params: {
        tag_name: "urgent"
      }
    }.to change(task.tags, :count).by(1)

    expect(response).to have_http_status(:ok)
  end

  it "creates and attaches new tag" do
    expect {
      post "/api/v1/tasks/#{task.id}/attach_tag", params: {
        tag_name: "new-tag"
      }
    }.to change(Tag, :count).by(1)
      .and change(task.tags, :count).by(1)
  end
end
