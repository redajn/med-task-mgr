require "rails_helper"

RSpec.describe "DELETE /api/v1/tags/:id", type: :request do
  context "whet user tag" do
    let!(:tag) { Tag.create!(name: "urgent", user_id: 1) }

    it "deletes tag" do
      expect {
        delete "/api/v1/tags/#{tag.id}"
      }.to change(Tag, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end

  context "when system tag" do
    let!(:system_tag) { Tag.create!(name: "отчетность", system: true) }

    it "does not allow destroy" do
      delete "/api/v1/tags/#{system_tag.id}"

      expect(response).to have_http_status(:unprocessable_entity)

      expect(Tag.exists?(system_tag.id)).to be true
    end
  end
end
