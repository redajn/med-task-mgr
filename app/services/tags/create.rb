module Tags
  class Create
    def self.call(name:, user_id:)
      new(name, user_id).call
    end

    def initialize(name, user_id)
      @name = name
      @user_id = user_id
    end

    def call
      Tag.find_or_create_by!(
        name: @name.strip,
        user_id: @user_id
      )
    end
  end
end
