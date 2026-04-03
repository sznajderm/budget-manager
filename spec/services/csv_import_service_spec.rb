require "rails_helper"

RSpec.describe CsvImportService do
  let(:user) { create(:user) }
  let(:budget) { create(:budget, user: user) }

  describe "#parse" do
    it "parses valid CSV rows" do
      csv_content = <<~CSV
        date,description,amount,type,category
        2026-04-01,Monthly salary,8500.00,income,Salary
        2026-04-02,Weekly groceries,235.50,expense,Groceries
      CSV

      service = CsvImportService.new(csv_content, user, budget)
      result = service.parse

      expect(result[:rows].length).to eq(2)
      expect(result[:rows][0][:valid]).to be true
      expect(result[:rows][0][:data][:description]).to eq("Monthly salary")
      expect(result[:rows][1][:valid]).to be true
    end

    it "marks rows with missing fields as invalid" do
      csv_content = <<~CSV
        date,description,amount,type,category
        2026-04-01,,8500.00,income,Salary
      CSV

      service = CsvImportService.new(csv_content, user, budget)
      result = service.parse

      expect(result[:rows][0][:valid]).to be false
      expect(result[:rows][0][:errors]).to include("Description can't be blank")
    end

    it "marks rows with invalid date as invalid" do
      csv_content = <<~CSV
        date,description,amount,type,category
        not-a-date,Salary,8500.00,income,Salary
      CSV

      service = CsvImportService.new(csv_content, user, budget)
      result = service.parse

      expect(result[:rows][0][:valid]).to be false
      expect(result[:rows][0][:errors]).to include("Invalid date format")
    end

    it "marks rows with invalid type as invalid" do
      csv_content = <<~CSV
        date,description,amount,type,category
        2026-04-01,Salary,8500.00,transfer,Salary
      CSV

      service = CsvImportService.new(csv_content, user, budget)
      result = service.parse

      expect(result[:rows][0][:valid]).to be false
      expect(result[:rows][0][:errors]).to include("Type must be 'income' or 'expense'")
    end

    it "marks rows with negative amount as invalid" do
      csv_content = <<~CSV
        date,description,amount,type,category
        2026-04-01,Salary,-100,income,Salary
      CSV

      service = CsvImportService.new(csv_content, user, budget)
      result = service.parse

      expect(result[:rows][0][:valid]).to be false
      expect(result[:rows][0][:errors]).to include("Amount must be greater than 0")
    end
  end

  describe "#import" do
    it "imports valid rows and returns summary" do
      csv_content = <<~CSV
        date,description,amount,type,category
        2026-04-01,Monthly salary,8500.00,income,Salary
        2026-04-02,Weekly groceries,235.50,expense,Groceries
      CSV

      service = CsvImportService.new(csv_content, user, budget)
      service.parse
      result = service.import

      expect(result[:imported]).to eq(2)
      expect(result[:skipped]).to eq(0)
      expect(budget.transactions.count).to eq(2)
    end

    it "auto-creates missing categories" do
      csv_content = <<~CSV
        date,description,amount,type,category
        2026-04-01,Custom item,100.00,expense,Brand New Category
      CSV

      service = CsvImportService.new(csv_content, user, budget)
      service.parse
      service.import

      expect(user.categories.find_by(name: "Brand New Category")).to be_present
    end

    it "skips invalid rows" do
      csv_content = <<~CSV
        date,description,amount,type,category
        2026-04-01,Valid,100.00,income,Salary
        bad-date,Invalid,100.00,income,Salary
      CSV

      service = CsvImportService.new(csv_content, user, budget)
      service.parse
      result = service.import

      expect(result[:imported]).to eq(1)
      expect(result[:skipped]).to eq(1)
    end
  end
end
