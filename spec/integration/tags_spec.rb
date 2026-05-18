require "swagger_helper"

RSpec.describe "Tags API", type: :request do
  path "/api/v1/tags" do
    get "List tags" do
      tags "Tags"
      produces "application/json"

      parameter name: :user_id, in: :query, type: :integer, required: true

      let(:user_id) { 1 }

      response "200", "success" do
        run_test!
      end
    end

    post "Create tag" do
      tags "Tags"
      consumes "application/json"
      produces "application/json"

      parameter name: :tag, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string, example: "urgent" },
          user_id: { type: :integer, example: 1 }
        },
        required: %w[name user_id]
      }

      let(:tag) do
        {
          name: "urgent",
          user_id: 1
        }
      end

      response "201", "created" do
        run_test!
      end
    end
  end

  path "/api/v1/tags/{id}" do
    patch "Update tag" do
      tags "Tags"
      consumes "application/json"
      produces "application/json"

      parameter name: :id, in: :path, type: :integer, required: true
      parameter name: :tag, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string }
        }
      }

      let(:tag_record) do
        Tag.create!(name: "normal", user_id: 1)
      end

      let(:id) { tag_record.id }

      let(:tag) do
        { name: "updated tag" }
      end

      response "200", "ok" do
        run_test!
      end

      response "422", "system tag cannot be modified" do
        let(:tag_record) do
          Tag.create!(name: "custom", user_id: 1, system: true)
        end

        let(:id) { tag_record.id }

        let(:tag) do
          { name: "blocked update" }
        end

        run_test!
      end
    end

    delete "Delete tag" do
      tags "Tags"
      produces "application/json"

      parameter name: :id, in: :path, type: :integer, required: true

      let(:tag_record) do
        Tag.create!(name: "normal", user_id: 1)
      end

      let(:id) { tag_record.id }

      response "204", "deleted" do
        run_test!
      end

      response "422", "system tag cannot be deleted" do
        let(:tag_record) do
          Tag.create!(name: "custom", user_id: 1, system: true)
        end

        let(:id) { tag_record.id }

        run_test!
      end
    end
  end
end
