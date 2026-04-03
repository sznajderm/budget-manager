require "csv"

class CsvImportService
  VALID_TYPES = %w[income expense].freeze

  attr_reader :rows

  def initialize(csv_content, user, budget)
    @csv_content = csv_content
    @user = user
    @budget = budget
    @rows = []
  end

  def parse
    parsed = CSV.parse(@csv_content, headers: true, header_converters: :symbol)

    @rows = parsed.map do |row|
      parse_row(row)
    end

    { rows: @rows }
  end

  def import
    imported = 0
    skipped = 0

    @rows.each do |row|
      if row[:valid]
        data = row[:data]
        category = find_or_create_category(data[:category_name])

        @budget.transactions.create!(
          description: data[:description],
          amount: data[:amount],
          transaction_type: data[:transaction_type],
          date: data[:date],
          category: category
        )
        imported += 1
      else
        skipped += 1
      end
    end

    { imported: imported, skipped: skipped, total: @rows.length }
  end

  private

  def parse_row(row)
    errors = []
    data = {}

    begin
      data[:date] = Date.parse(row[:date].to_s)
    rescue Date::Error, TypeError
      errors << "Invalid date format"
    end

    if row[:description].to_s.strip.empty?
      errors << "Description can't be blank"
    else
      data[:description] = row[:description].to_s.strip
    end

    amount = row[:amount].to_s.strip.to_f
    if amount <= 0
      errors << "Amount must be greater than 0"
    else
      data[:amount] = amount
    end

    type = row[:type].to_s.strip.downcase
    if VALID_TYPES.include?(type)
      data[:transaction_type] = type
    else
      errors << "Type must be 'income' or 'expense'"
    end

    data[:category_name] = row[:category].to_s.strip
    errors << "Category can't be blank" if data[:category_name].empty?

    { valid: errors.empty?, data: data, errors: errors, raw: row.to_h }
  end

  def find_or_create_category(name)
    @user.categories.find_or_create_by!(name: name)
  end
end
