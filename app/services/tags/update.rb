module Tags
  class Update
    def self.call(tag_id:, params:)
      new(tag_id, params).call
    end

    def initialize(tag_id, params)
      @tag = Tag.find_by!(
        id: tag_id
      )

      @params = params
    end

    def call
      validate_system_tag!

      @tag.update!(
        name: @params["name"]
      )

      @tag
    end

    private

    def validate_system_tag!
      return unless @tag.system?

      raise ValidationError, "System tags cannot be modified"
    end
  end
end
