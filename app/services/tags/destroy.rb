module Tags
  class Destroy
    class SystemTagError < StandardError
      def initialize
        super("System tags cannot be deleted")
      end
    end

    def self.call(tag_id:)
      new(tag_id).call
    end

    def initialize(tag_id)
      @tag = Tag.find_by!(
        id: tag_id
      )
    end

    def call
      validate_system_tag!

      @tag.destroy!
    end

    private

    def validate_system_tag!
      return unless @tag.system?

      raise SystemTagError
    end
  end
end
