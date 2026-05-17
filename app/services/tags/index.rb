module Tags
  class Index
    def self.call(user_id:)
      Tag
        .where(
          "system = true OR user_id = ?",
          user_id
        )
        .order(:name)
    end
  end
end
