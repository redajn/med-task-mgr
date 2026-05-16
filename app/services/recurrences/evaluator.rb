module Recurrences
  class Evaluator
    def self.occurs?(recurrence, anchor_date, date)
      case recurrence.recurrence_type
      when "daily"
        daily_occurs?(recurrence, anchor_date, date)
      when "monthly"
        monthly_occurs?(recurrence, date)
      when "specific_dates"
        specific_dates_occures?(recurrence, date)
      when "odd_even"
        odd_even_occure?(recurrence, date)
      else
        false
      end
    end

    class << self
      private

      def daily_occurs?(recurrence, anchor_date, date)
        interval = recurrence.config["interval"] || 1

        return false if date < anchor_date

        ((date - anchor_date).to_i % interval).zero?
      end

      def monthly_occurs?(recurrence, date)
        recurrence.config["day_of_month"] == date.day
      end

      def specific_dates_occurs?(recurrence, date)
        recurrence.config["dates"]&.include?(date.to_s)
      end

      def odd_even_occurs?(recurrence, date)
        mode = recurrence.config["mode"]

        return date.day.odd? if mode == "odd"

        date.day.even?
      end
    end
  end
end
