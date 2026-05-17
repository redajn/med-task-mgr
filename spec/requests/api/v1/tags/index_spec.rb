require "rails_helper"

RSpec.describe "GET /api/v1/tags", type: :request do
  let!(:system_tag) { Tag.create!(name: "отчетность", system: true) }
  let!(:user_tag) { Tag.create!(name: "urgent", user_id: 1) }

  it "returns system + user tags" do
    get "/api/v1/tags", params: { user_id: 1 }

    expect(response).to have_http_status(:ok)

    body = JSON.parse(response.body)

    names = body.map { |t| t["name"] }

    expect(names).to include("отчетность")
    expect(names).to include("urgent")
  end
end
