require "rails_helper"

RSpec.describe "PATCH /api/v1/tags/:id", type: :request do
  context "when user tag" do
    let!(:tag) { Tag.create!(name: "urgent", user_id: 1) }

    it "updates tag name" do
      patch "/api/v1/tags/#{tag.id}", params: {
        name: "high-priority"
      }

      expect(response).to have_http_status(:ok)

      tag.reload
      expect(tag.name).to eq("high-priority")
    end
  end

  context "when tag is system" do
    let!(:system_tag) { Tag.create!(name: "отчетность", system: true) }

    it "does not allow update" do
      patch "/api/v1/tags/#{system_tag.id}", params: {
        name: "new-name"
      }

      expect(response).to have_http_status(:unprocessable_entity)

      system_tag.reload
      expect(system_tag.name).to eq("отчетность")
    end
  end
end
