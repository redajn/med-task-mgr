require "rails_helper"

RSpec.describe "POST /api/v1/tags", type: :request do
  let(:params) do
    {
      name: "urgent",
      user_id: 1
    }
  end

  it "creates tag" do
    expect {
      post "/api/v1/tags", params: params
    }.to change(Tag, :count).by(1)

    expect(response).to have_http_status(:created)

    body = JSON.parse(response.body)
    expect(body["name"]).to eq("urgent")
  end
end
