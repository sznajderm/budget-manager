# Budget Manager Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a personal budget management Rails app for tracking income/expenses across named budgets with categories, CSV import, and a dashboard.

**Architecture:** Classic Rails 8 monolith with ERB views, Turbo Frames for dynamic filtering, Stimulus controllers for Chart.js and form interactions. PostgreSQL database. Devise for authentication. All server-rendered, no API layer.

**Tech Stack:** Ruby 3.3+, Rails 8.x, PostgreSQL, Devise 5.0+, RSpec 8.0+, Turbo/Stimulus, Chart.js via Importmap

---

## File Structure

```
budget-manager/
├── app/
│   ├── controllers/
│   │   ├── application_controller.rb          # Devise authenticate_user!
│   │   ├── dashboards_controller.rb           # Dashboard with aggregated stats
│   │   ├── budgets_controller.rb              # Budget CRUD
│   │   ├── categories_controller.rb           # Category CRUD + reassignment
│   │   ├── transactions_controller.rb         # Transaction CRUD (nested under budget)
│   │   └── imports_controller.rb              # CSV import (nested under budget)
│   ├── models/
│   │   ├── user.rb                            # Devise + has_many budgets/categories
│   │   ├── budget.rb                          # name, description, balance computation
│   │   ├── category.rb                        # name, unique per user
│   │   └── transaction.rb                     # amount, type, date, filters/scopes
│   ├── services/
│   │   ├── category_seeder.rb                 # Seeds 30 default categories for a user
│   │   └── csv_import_service.rb              # Parses and validates CSV rows
│   ├── javascript/
│   │   └── controllers/
│   │       ├── chart_controller.js            # Chart.js bar chart for dashboard
│   │       └── filter_form_controller.js      # Auto-submit filter form
│   └── views/
│       ├── layouts/
│       │   └── application.html.erb           # Navbar with nav links
│       ├── dashboards/
│       │   └── show.html.erb                  # Dashboard page
│       ├── budgets/
│       │   ├── index.html.erb                 # Budget list
│       │   ├── show.html.erb                  # Budget detail with transactions
│       │   ├── new.html.erb                   # New budget form
│       │   ├── edit.html.erb                  # Edit budget form
│       │   └── _form.html.erb                 # Shared budget form partial
│       ├── categories/
│       │   ├── index.html.erb                 # Category list
│       │   ├── new.html.erb                   # New category form
│       │   ├── edit.html.erb                  # Edit category form
│       │   ├── _form.html.erb                 # Shared category form partial
│       │   └── _reassign_modal.html.erb       # Reassignment modal on delete
│       ├── transactions/
│       │   ├── new.html.erb                   # New transaction form
│       │   ├── edit.html.erb                  # Edit transaction form
│       │   ├── _form.html.erb                 # Shared transaction form partial
│       │   ├── _transaction.html.erb          # Single transaction row partial
│       │   └── _list.html.erb                 # Transaction list + summary (Turbo Frame)
│       └── imports/
│           ├── new.html.erb                   # CSV upload form
│           └── create.html.erb                # Preview + confirm page
├── spec/
│   ├── models/
│   │   ├── user_spec.rb
│   │   ├── budget_spec.rb
│   │   ├── category_spec.rb
│   │   └── transaction_spec.rb
│   ├── services/
│   │   ├── category_seeder_spec.rb
│   │   └── csv_import_service_spec.rb
│   ├── requests/
│   │   ├── dashboards_spec.rb
│   │   ├── budgets_spec.rb
│   │   ├── categories_spec.rb
│   │   ├── transactions_spec.rb
│   │   └── imports_spec.rb
│   ├── factories/
│   │   ├── users.rb
│   │   ├── budgets.rb
│   │   ├── categories.rb
│   │   └── transactions.rb
│   └── support/
│       └── devise.rb                          # Devise test helpers
└── config/
    └── routes.rb                              # All routes
```

---

### Task 1: Project Setup

**Files:**
- Create: entire Rails project scaffold
- Modify: `Gemfile`
- Modify: `config/database.yml`

- [ ] **Step 1: Generate Rails project**

```bash
rails new budget-manager --database=postgresql --skip-test
cd budget-manager
```

- [ ] **Step 2: Add gems to Gemfile**

Add to `Gemfile`:

```ruby
# Authentication
gem "devise", "~> 5.0"

# Testing
group :development, :test do
  gem "rspec-rails", "~> 8.0"
  gem "factory_bot_rails", "~> 6.4"
end
```

- [ ] **Step 3: Install gems**

```bash
bundle install
```

- [ ] **Step 4: Setup RSpec**

```bash
rails generate rspec:install
```

- [ ] **Step 5: Configure FactoryBot in RSpec**

Add to `spec/rails_helper.rb` inside the `RSpec.configure` block:

```ruby
config.include FactoryBot::Syntax::Methods
```

- [ ] **Step 6: Setup Devise**

```bash
rails generate devise:install
```

Add to `config/environments/development.rb`:

```ruby
config.action_mailer.default_url_options = { host: "localhost", port: 3000 }
```

- [ ] **Step 7: Create and migrate database**

```bash
rails db:create
```

- [ ] **Step 8: Add Chart.js via Importmap**

```bash
bin/importmap pin chart.js
```

- [ ] **Step 9: Verify setup**

```bash
bundle exec rspec
```

Expected: 0 examples, 0 failures

- [ ] **Step 10: Commit**

```bash
git add -A
git commit -m "feat: initial Rails 8 project setup with Devise, RSpec, Chart.js"
```

---

### Task 2: User Model with Devise + Category Seeding

**Files:**
- Create: `app/models/user.rb` (via Devise generator)
- Create: `app/services/category_seeder.rb`
- Create: `spec/models/user_spec.rb`
- Create: `spec/services/category_seeder_spec.rb`
- Create: `spec/factories/users.rb`

- [ ] **Step 1: Generate Devise User model**

```bash
rails generate devise User
rails db:migrate
```

- [ ] **Step 2: Create User factory**

Create `spec/factories/users.rb`:

```ruby
FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "password123" }
    password_confirmation { "password123" }
  end
end
```

- [ ] **Step 3: Configure Devise test helpers**

Create `spec/support/devise.rb`:

```ruby
RSpec.configure do |config|
  config.include Devise::Test::IntegrationHelpers, type: :request
end
```

Add to `spec/rails_helper.rb` (uncomment or add the Dir line):

```ruby
Dir[Rails.root.join("spec/support/**/*.rb")].each { |f| require f }
```

- [ ] **Step 4: Write CategorySeeder spec**

Create `spec/services/category_seeder_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe CategorySeeder do
  describe ".call" do
    let(:user) { create(:user) }

    it "creates 30 default categories for the user" do
      expect { CategorySeeder.call(user) }.to change { user.categories.count }.by(30)
    end

    it "creates expected category names" do
      CategorySeeder.call(user)

      expect(user.categories.pluck(:name)).to include(
        "Salary", "Groceries", "Rent/Mortgage", "Entertainment", "Insurance"
      )
    end

    it "does not create duplicates when called twice" do
      CategorySeeder.call(user)
      expect { CategorySeeder.call(user) }.not_to change { user.categories.count }
    end
  end
end
```

- [ ] **Step 5: Run test to verify it fails**

```bash
bundle exec rspec spec/services/category_seeder_spec.rb
```

Expected: FAIL — `CategorySeeder` not defined, `categories` association missing.

- [ ] **Step 6: Generate Category model**

```bash
rails generate model Category name:string user:references
rails db:migrate
```

- [ ] **Step 7: Add associations to User and Category models**

Update `app/models/user.rb`:

```ruby
class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :categories, dependent: :destroy
  has_many :budgets, dependent: :destroy

  after_create :seed_default_categories

  private

  def seed_default_categories
    CategorySeeder.call(self)
  end
end
```

Update `app/models/category.rb`:

```ruby
class Category < ApplicationRecord
  belongs_to :user

  validates :name, presence: true, uniqueness: { scope: :user_id }
end
```

- [ ] **Step 8: Implement CategorySeeder**

Create `app/services/category_seeder.rb`:

```ruby
class CategorySeeder
  DEFAULT_CATEGORIES = [
    "Salary", "Freelance/Contract", "Investment Income", "Rental Income",
    "Refunds", "Gifts Received",
    "Rent/Mortgage", "Electricity", "Water", "Gas/Heating",
    "Internet & Phone", "Home Maintenance",
    "Groceries", "Dining Out", "Coffee & Snacks", "Clothing",
    "Fuel", "Public Transport", "Car Maintenance", "Parking & Tolls",
    "Healthcare", "Pharmacy", "Fitness & Sports",
    "Entertainment", "Subscriptions", "Education", "Travel & Vacation",
    "Gifts & Donations",
    "Insurance", "Taxes & Fees"
  ].freeze

  def self.call(user)
    existing = user.categories.pluck(:name)
    new_categories = DEFAULT_CATEGORIES - existing

    new_categories.each do |name|
      user.categories.create!(name: name)
    end
  end
end
```

- [ ] **Step 9: Run tests to verify they pass**

```bash
bundle exec rspec spec/services/category_seeder_spec.rb
```

Expected: 3 examples, 0 failures

- [ ] **Step 10: Write User model spec**

Create `spec/models/user_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe User, type: :model do
  describe "associations" do
    it { is_expected.to have_many(:categories).dependent(:destroy) }
    it { is_expected.to have_many(:budgets).dependent(:destroy) }
  end

  describe "after_create callback" do
    it "seeds default categories on creation" do
      user = create(:user)
      expect(user.categories.count).to eq(30)
    end
  end
end
```

Note: The `have_many` matcher requires `shoulda-matchers`. Add it to the Gemfile:

```ruby
group :test do
  gem "shoulda-matchers", "~> 6.0"
end
```

Run `bundle install`, then add to `spec/rails_helper.rb`:

```ruby
Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :rspec
    with.library :rails
  end
end
```

- [ ] **Step 11: Run all tests**

```bash
bundle exec rspec
```

Expected: all pass

- [ ] **Step 12: Commit**

```bash
git add -A
git commit -m "feat: User model with Devise, Category model, default category seeding"
```

---

### Task 3: Budget Model + CRUD

**Files:**
- Create: `app/models/budget.rb` (via generator)
- Create: `app/controllers/budgets_controller.rb`
- Create: `app/views/budgets/` (index, show, new, edit, _form)
- Create: `spec/models/budget_spec.rb`
- Create: `spec/requests/budgets_spec.rb`
- Create: `spec/factories/budgets.rb`
- Modify: `config/routes.rb`

- [ ] **Step 1: Generate Budget model**

```bash
rails generate model Budget name:string description:text user:references
rails db:migrate
```

- [ ] **Step 2: Create Budget factory**

Create `spec/factories/budgets.rb`:

```ruby
FactoryBot.define do
  factory :budget do
    sequence(:name) { |n| "Budget #{n}" }
    description { "Test budget" }
    user
  end
end
```

- [ ] **Step 3: Write Budget model spec**

Create `spec/models/budget_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe Budget, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:transactions).dependent(:destroy) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
  end

  describe "#balance" do
    let(:user) { create(:user) }
    let(:budget) { create(:budget, user: user) }
    let(:category) { user.categories.first }

    it "returns 0 when no transactions exist" do
      expect(budget.balance).to eq(0)
    end

    it "computes balance from income and expense transactions" do
      budget.transactions.create!(
        description: "Salary", amount: 5000, transaction_type: :income,
        date: Date.current, category: category
      )
      budget.transactions.create!(
        description: "Rent", amount: 2000, transaction_type: :expense,
        date: Date.current, category: category
      )

      expect(budget.balance).to eq(3000)
    end
  end

  describe "#total_income" do
    let(:user) { create(:user) }
    let(:budget) { create(:budget, user: user) }
    let(:category) { user.categories.first }

    it "sums all income transactions" do
      budget.transactions.create!(
        description: "Salary", amount: 5000, transaction_type: :income,
        date: Date.current, category: category
      )
      budget.transactions.create!(
        description: "Freelance", amount: 1000, transaction_type: :income,
        date: Date.current, category: category
      )

      expect(budget.total_income).to eq(6000)
    end
  end

  describe "#total_expenses" do
    let(:user) { create(:user) }
    let(:budget) { create(:budget, user: user) }
    let(:category) { user.categories.first }

    it "sums all expense transactions" do
      budget.transactions.create!(
        description: "Rent", amount: 2000, transaction_type: :expense,
        date: Date.current, category: category
      )
      budget.transactions.create!(
        description: "Food", amount: 500, transaction_type: :expense,
        date: Date.current, category: category
      )

      expect(budget.total_expenses).to eq(2500)
    end
  end
end
```

- [ ] **Step 4: Run tests to verify they fail**

```bash
bundle exec rspec spec/models/budget_spec.rb
```

Expected: FAIL — Transaction model not defined, balance/total_income/total_expenses not defined.

- [ ] **Step 5: Generate Transaction model (needed for Budget specs)**

```bash
rails generate model Transaction description:string amount:decimal date:date transaction_type:integer budget:references category:references
```

Edit the generated migration to set decimal precision before migrating. In the migration file, change the amount line to:

```ruby
t.decimal :amount, precision: 10, scale: 2, null: false
```

Also add `null: false` to `description`, `date`, and `transaction_type`:

```ruby
t.string :description, null: false
t.date :date, null: false
t.integer :transaction_type, null: false
```

```bash
rails db:migrate
```

- [ ] **Step 6: Implement Budget model**

Update `app/models/budget.rb`:

```ruby
class Budget < ApplicationRecord
  belongs_to :user
  has_many :transactions, dependent: :destroy

  validates :name, presence: true

  def total_income
    transactions.income.sum(:amount)
  end

  def total_expenses
    transactions.expense.sum(:amount)
  end

  def balance
    total_income - total_expenses
  end
end
```

- [ ] **Step 7: Implement Transaction model (minimal for now)**

Update `app/models/transaction.rb`:

```ruby
class Transaction < ApplicationRecord
  belongs_to :budget
  belongs_to :category

  enum :transaction_type, { income: 0, expense: 1 }

  validates :description, presence: true
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :date, presence: true
  validates :transaction_type, presence: true
end
```

- [ ] **Step 8: Run Budget model tests**

```bash
bundle exec rspec spec/models/budget_spec.rb
```

Expected: all pass

- [ ] **Step 9: Add routes**

Update `config/routes.rb`:

```ruby
Rails.application.routes.draw do
  devise_for :users

  resources :budgets

  root "dashboards#show"
end
```

- [ ] **Step 10: Write Budgets request spec**

Create `spec/requests/budgets_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Budgets", type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  describe "GET /budgets" do
    it "returns a successful response" do
      get budgets_path
      expect(response).to have_http_status(:success)
    end

    it "displays user's budgets" do
      create(:budget, user: user, name: "My Account")
      get budgets_path
      expect(response.body).to include("My Account")
    end
  end

  describe "GET /budgets/:id" do
    it "returns a successful response" do
      budget = create(:budget, user: user)
      get budget_path(budget)
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /budgets/new" do
    it "returns a successful response" do
      get new_budget_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /budgets" do
    it "creates a new budget" do
      expect {
        post budgets_path, params: { budget: { name: "Savings", description: "My savings" } }
      }.to change(Budget, :count).by(1)

      expect(response).to redirect_to(budget_path(Budget.last))
    end

    it "renders new on invalid params" do
      post budgets_path, params: { budget: { name: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /budgets/:id" do
    let(:budget) { create(:budget, user: user) }

    it "updates the budget" do
      patch budget_path(budget), params: { budget: { name: "Updated" } }
      expect(budget.reload.name).to eq("Updated")
      expect(response).to redirect_to(budget_path(budget))
    end
  end

  describe "DELETE /budgets/:id" do
    it "deletes the budget and its transactions" do
      budget = create(:budget, user: user)
      category = user.categories.first
      budget.transactions.create!(
        description: "Test", amount: 100, transaction_type: :income,
        date: Date.current, category: category
      )

      expect {
        delete budget_path(budget)
      }.to change(Budget, :count).by(-1)
        .and change(Transaction, :count).by(-1)

      expect(response).to redirect_to(budgets_path)
    end
  end

  describe "authorization" do
    it "does not allow access to another user's budget" do
      other_user = create(:user)
      other_budget = create(:budget, user: other_user)

      get budget_path(other_budget)
      expect(response).to redirect_to(budgets_path)
    end
  end
end
```

- [ ] **Step 11: Run request spec to verify it fails**

```bash
bundle exec rspec spec/requests/budgets_spec.rb
```

Expected: FAIL — controller not defined.

- [ ] **Step 12: Implement ApplicationController with authentication**

Update `app/controllers/application_controller.rb`:

```ruby
class ApplicationController < ActionController::Base
  before_action :authenticate_user!
end
```

- [ ] **Step 13: Implement BudgetsController**

Create `app/controllers/budgets_controller.rb`:

```ruby
class BudgetsController < ApplicationController
  before_action :set_budget, only: [:show, :edit, :update, :destroy]

  def index
    @budgets = current_user.budgets.order(:name)
  end

  def show
  end

  def new
    @budget = current_user.budgets.build
  end

  def create
    @budget = current_user.budgets.build(budget_params)

    if @budget.save
      redirect_to @budget
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @budget.update(budget_params)
      redirect_to @budget
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @budget.destroy
    redirect_to budgets_path
  end

  private

  def set_budget
    @budget = current_user.budgets.find_by(id: params[:id])
    redirect_to budgets_path unless @budget
  end

  def budget_params
    params.require(:budget).permit(:name, :description)
  end
end
```

- [ ] **Step 14: Create Budget views**

Create `app/views/budgets/_form.html.erb`:

```erb
<%= form_with(model: budget, class: "space-y-4") do |f| %>
  <% if budget.errors.any? %>
    <div class="text-red-600">
      <h3><%= pluralize(budget.errors.count, "error") %> prohibited this budget from being saved:</h3>
      <ul>
        <% budget.errors.full_messages.each do |message| %>
          <li><%= message %></li>
        <% end %>
      </ul>
    </div>
  <% end %>

  <div>
    <%= f.label :name %>
    <%= f.text_field :name, required: true %>
  </div>

  <div>
    <%= f.label :description %>
    <%= f.text_area :description %>
  </div>

  <div>
    <%= f.submit %>
  </div>
<% end %>
```

Create `app/views/budgets/index.html.erb`:

```erb
<h1>Budgets</h1>

<%= link_to "New Budget", new_budget_path %>

<table>
  <thead>
    <tr>
      <th>Name</th>
      <th>Description</th>
      <th>Balance</th>
    </tr>
  </thead>
  <tbody>
    <% @budgets.each do |budget| %>
      <tr>
        <td><%= link_to budget.name, budget_path(budget) %></td>
        <td><%= budget.description %></td>
        <td><%= number_to_currency(budget.balance, unit: "PLN ", precision: 2) %></td>
      </tr>
    <% end %>
  </tbody>
</table>
```

Create `app/views/budgets/show.html.erb`:

```erb
<h1><%= @budget.name %></h1>
<p><%= @budget.description %></p>

<div>
  <strong>Balance:</strong> <%= number_to_currency(@budget.balance, unit: "PLN ", precision: 2) %>
</div>

<div>
  <%= link_to "Edit", edit_budget_path(@budget) %>
  <%= link_to "Back", budgets_path %>
</div>
```

Create `app/views/budgets/new.html.erb`:

```erb
<h1>New Budget</h1>

<%= render "form", budget: @budget %>

<%= link_to "Back", budgets_path %>
```

Create `app/views/budgets/edit.html.erb`:

```erb
<h1>Edit Budget</h1>

<%= render "form", budget: @budget %>

<%= link_to "Back", budget_path(@budget) %>
```

- [ ] **Step 15: Run request specs**

```bash
bundle exec rspec spec/requests/budgets_spec.rb
```

Expected: all pass

- [ ] **Step 16: Commit**

```bash
git add -A
git commit -m "feat: Budget model with CRUD, balance computation, authorization scoping"
```

---

### Task 4: Transaction Model + CRUD

**Files:**
- Modify: `app/models/transaction.rb`
- Create: `app/controllers/transactions_controller.rb`
- Create: `app/views/transactions/` (new, edit, _form, _transaction, _list)
- Create: `spec/models/transaction_spec.rb`
- Create: `spec/requests/transactions_spec.rb`
- Create: `spec/factories/transactions.rb`
- Create: `spec/factories/categories.rb`
- Modify: `config/routes.rb`
- Modify: `app/views/budgets/show.html.erb`

- [ ] **Step 1: Create Transaction and Category factories**

Create `spec/factories/categories.rb`:

```ruby
FactoryBot.define do
  factory :category do
    sequence(:name) { |n| "Category #{n}" }
    user
  end
end
```

Create `spec/factories/transactions.rb`:

```ruby
FactoryBot.define do
  factory :transaction do
    sequence(:description) { |n| "Transaction #{n}" }
    amount { 100.00 }
    transaction_type { :expense }
    date { Date.current }
    budget
    category

    trait :income do
      transaction_type { :income }
      description { "Income transaction" }
    end

    trait :expense do
      transaction_type { :expense }
      description { "Expense transaction" }
    end
  end
end
```

- [ ] **Step 2: Write Transaction model spec**

Create `spec/models/transaction_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe Transaction, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:budget) }
    it { is_expected.to belong_to(:category) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:description) }
    it { is_expected.to validate_presence_of(:amount) }
    it { is_expected.to validate_numericality_of(:amount).is_greater_than(0) }
    it { is_expected.to validate_presence_of(:date) }
    it { is_expected.to validate_presence_of(:transaction_type) }
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:transaction_type).with_values(income: 0, expense: 1) }
  end

  describe "scopes" do
    let(:user) { create(:user) }
    let(:budget) { create(:budget, user: user) }
    let(:category) { user.categories.first }

    describe ".by_category" do
      it "filters by category" do
        t1 = create(:transaction, budget: budget, category: category)
        other_category = create(:category, user: user, name: "Other")
        t2 = create(:transaction, budget: budget, category: other_category)

        expect(Transaction.by_category(category.id)).to contain_exactly(t1)
      end

      it "returns all when category_id is blank" do
        t1 = create(:transaction, budget: budget, category: category)
        expect(Transaction.by_category(nil)).to include(t1)
      end
    end

    describe ".by_type" do
      it "filters by transaction type" do
        t_income = create(:transaction, :income, budget: budget, category: category)
        t_expense = create(:transaction, :expense, budget: budget, category: category)

        expect(Transaction.by_type("income")).to contain_exactly(t_income)
      end

      it "returns all when type is blank" do
        t1 = create(:transaction, budget: budget, category: category)
        expect(Transaction.by_type(nil)).to include(t1)
      end
    end

    describe ".by_date_range" do
      it "filters by date range" do
        t1 = create(:transaction, budget: budget, category: category, date: Date.new(2026, 4, 1))
        t2 = create(:transaction, budget: budget, category: category, date: Date.new(2026, 5, 1))

        result = Transaction.by_date_range(Date.new(2026, 3, 1), Date.new(2026, 4, 30))
        expect(result).to contain_exactly(t1)
      end
    end
  end
end
```

- [ ] **Step 3: Run tests to verify they fail**

```bash
bundle exec rspec spec/models/transaction_spec.rb
```

Expected: FAIL — scopes not defined.

- [ ] **Step 4: Implement Transaction model with scopes**

Update `app/models/transaction.rb`:

```ruby
class Transaction < ApplicationRecord
  belongs_to :budget
  belongs_to :category

  enum :transaction_type, { income: 0, expense: 1 }

  validates :description, presence: true
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :date, presence: true
  validates :transaction_type, presence: true

  scope :by_category, ->(category_id) { where(category_id: category_id) if category_id.present? }
  scope :by_type, ->(type) { where(transaction_type: type) if type.present? }
  scope :by_date_range, ->(start_date, end_date) {
    scope = all
    scope = scope.where("date >= ?", start_date) if start_date.present?
    scope = scope.where("date <= ?", end_date) if end_date.present?
    scope
  }

  default_scope { order(date: :desc, created_at: :desc) }
end
```

- [ ] **Step 5: Run model tests**

```bash
bundle exec rspec spec/models/transaction_spec.rb
```

Expected: all pass

- [ ] **Step 6: Add nested routes**

Update `config/routes.rb`:

```ruby
Rails.application.routes.draw do
  devise_for :users

  resources :budgets do
    resources :transactions, except: [:index, :show]
  end

  resources :categories

  root "dashboards#show"
end
```

- [ ] **Step 7: Write Transactions request spec**

Create `spec/requests/transactions_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Transactions", type: :request do
  let(:user) { create(:user) }
  let(:budget) { create(:budget, user: user) }
  let(:category) { user.categories.first }

  before { sign_in user }

  describe "GET /budgets/:budget_id/transactions/new" do
    it "returns a successful response" do
      get new_budget_transaction_path(budget)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /budgets/:budget_id/transactions" do
    let(:valid_params) do
      {
        transaction: {
          description: "Groceries",
          amount: 150.50,
          transaction_type: "expense",
          date: "2026-04-01",
          category_id: category.id
        }
      }
    end

    it "creates a new transaction" do
      expect {
        post budget_transactions_path(budget), params: valid_params
      }.to change(Transaction, :count).by(1)

      expect(response).to redirect_to(budget_path(budget))
    end

    it "renders new on invalid params" do
      post budget_transactions_path(budget), params: { transaction: { description: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /budgets/:budget_id/transactions/:id/edit" do
    it "returns a successful response" do
      transaction = create(:transaction, budget: budget, category: category)
      get edit_budget_transaction_path(budget, transaction)
      expect(response).to have_http_status(:success)
    end
  end

  describe "PATCH /budgets/:budget_id/transactions/:id" do
    let(:transaction) { create(:transaction, budget: budget, category: category) }

    it "updates the transaction" do
      patch budget_transaction_path(budget, transaction),
            params: { transaction: { description: "Updated" } }
      expect(transaction.reload.description).to eq("Updated")
      expect(response).to redirect_to(budget_path(budget))
    end
  end

  describe "DELETE /budgets/:budget_id/transactions/:id" do
    it "deletes the transaction" do
      transaction = create(:transaction, budget: budget, category: category)

      expect {
        delete budget_transaction_path(budget, transaction)
      }.to change(Transaction, :count).by(-1)

      expect(response).to redirect_to(budget_path(budget))
    end
  end
end
```

- [ ] **Step 8: Run request spec to verify it fails**

```bash
bundle exec rspec spec/requests/transactions_spec.rb
```

Expected: FAIL — controller not defined.

- [ ] **Step 9: Implement TransactionsController**

Create `app/controllers/transactions_controller.rb`:

```ruby
class TransactionsController < ApplicationController
  before_action :set_budget
  before_action :set_transaction, only: [:edit, :update, :destroy]

  def new
    @transaction = @budget.transactions.build(date: Date.current)
    @categories = current_user.categories.order(:name)
  end

  def create
    @transaction = @budget.transactions.build(transaction_params)

    if @transaction.save
      redirect_to @budget
    else
      @categories = current_user.categories.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @categories = current_user.categories.order(:name)
  end

  def update
    if @transaction.update(transaction_params)
      redirect_to @budget
    else
      @categories = current_user.categories.order(:name)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @transaction.destroy
    redirect_to @budget
  end

  private

  def set_budget
    @budget = current_user.budgets.find(params[:budget_id])
  end

  def set_transaction
    @transaction = @budget.transactions.find(params[:id])
  end

  def transaction_params
    params.require(:transaction).permit(:description, :amount, :transaction_type, :date, :category_id)
  end
end
```

- [ ] **Step 10: Create Transaction views**

Create `app/views/transactions/_form.html.erb`:

```erb
<%= form_with(model: [budget, transaction], class: "space-y-4") do |f| %>
  <% if transaction.errors.any? %>
    <div class="text-red-600">
      <h3><%= pluralize(transaction.errors.count, "error") %> prohibited this transaction from being saved:</h3>
      <ul>
        <% transaction.errors.full_messages.each do |message| %>
          <li><%= message %></li>
        <% end %>
      </ul>
    </div>
  <% end %>

  <div>
    <%= f.label :description %>
    <%= f.text_field :description, required: true %>
  </div>

  <div>
    <%= f.label :amount %>
    <%= f.number_field :amount, step: 0.01, min: 0.01, required: true %>
  </div>

  <div>
    <%= f.label :transaction_type, "Type" %>
    <div>
      <%= f.radio_button :transaction_type, "income" %>
      <%= f.label :transaction_type_income, "Income" %>
      <%= f.radio_button :transaction_type, "expense" %>
      <%= f.label :transaction_type_expense, "Expense" %>
    </div>
  </div>

  <div>
    <%= f.label :date %>
    <%= f.date_field :date, required: true %>
  </div>

  <div>
    <%= f.label :category_id, "Category" %>
    <%= f.collection_select :category_id, categories, :id, :name, { prompt: "Select category" } %>
  </div>

  <div>
    <%= f.submit %>
  </div>
<% end %>
```

Create `app/views/transactions/new.html.erb`:

```erb
<h1>New Transaction</h1>

<%= render "form", budget: @budget, transaction: @transaction, categories: @categories %>

<%= link_to "Back", budget_path(@budget) %>
```

Create `app/views/transactions/edit.html.erb`:

```erb
<h1>Edit Transaction</h1>

<%= render "form", budget: @budget, transaction: @transaction, categories: @categories %>

<%= link_to "Back", budget_path(@budget) %>
```

Create `app/views/transactions/_transaction.html.erb`:

```erb
<tr>
  <td><%= transaction.date %></td>
  <td><%= transaction.description %></td>
  <td><%= transaction.category.name %></td>
  <td>
    <span class="<%= transaction.income? ? 'text-green-600' : 'text-red-600' %>">
      <%= transaction.transaction_type.humanize %>
    </span>
  </td>
  <td><%= number_to_currency(transaction.amount, unit: "PLN ", precision: 2) %></td>
  <td>
    <%= link_to "Edit", edit_budget_transaction_path(transaction.budget, transaction) %>
    <%= button_to "Delete", budget_transaction_path(transaction.budget, transaction),
        method: :delete, data: { turbo_confirm: "Are you sure?" } %>
  </td>
</tr>
```

- [ ] **Step 11: Update Budget show view with transaction list**

Update `app/views/budgets/show.html.erb`:

```erb
<h1><%= @budget.name %></h1>
<p><%= @budget.description %></p>

<div>
  <%= link_to "Edit", edit_budget_path(@budget) %>
  <%= link_to "Back", budgets_path %>
  <%= button_to "Delete", budget_path(@budget), method: :delete,
      data: { turbo_confirm: "Are you sure? This will delete all transactions." } %>
</div>

<div>
  <%= link_to "Add Transaction", new_budget_transaction_path(@budget) %>
  <%= link_to "Upload CSV", new_budget_import_path(@budget) %>
</div>

<%= render "transactions/list", budget: @budget, transactions: @budget.transactions,
    categories: current_user.categories.order(:name) %>
```

Create `app/views/transactions/_list.html.erb`:

```erb
<%= turbo_frame_tag "transactions_list" do %>
  <div>
    <strong>Income:</strong> <%= number_to_currency(transactions.income.sum(:amount), unit: "PLN ", precision: 2) %>
    <strong>Expenses:</strong> <%= number_to_currency(transactions.expense.sum(:amount), unit: "PLN ", precision: 2) %>
    <strong>Balance:</strong> <%= number_to_currency(transactions.income.sum(:amount) - transactions.expense.sum(:amount), unit: "PLN ", precision: 2) %>
  </div>

  <table>
    <thead>
      <tr>
        <th>Date</th>
        <th>Description</th>
        <th>Category</th>
        <th>Type</th>
        <th>Amount</th>
        <th>Actions</th>
      </tr>
    </thead>
    <tbody>
      <% transactions.each do |transaction| %>
        <%= render "transactions/transaction", transaction: transaction %>
      <% end %>
    </tbody>
  </table>
<% end %>
```

- [ ] **Step 12: Run all tests**

```bash
bundle exec rspec
```

Expected: all pass

- [ ] **Step 13: Commit**

```bash
git add -A
git commit -m "feat: Transaction model with CRUD, scopes, nested under budgets"
```

---

### Task 5: Transaction Filtering with Turbo Frames

**Files:**
- Modify: `app/views/budgets/show.html.erb`
- Modify: `app/views/transactions/_list.html.erb`
- Modify: `app/controllers/budgets_controller.rb`
- Create: `app/javascript/controllers/filter_form_controller.js`

- [ ] **Step 1: Update BudgetsController#show with filtering**

Update the `show` action in `app/controllers/budgets_controller.rb`:

```ruby
def show
  @categories = current_user.categories.order(:name)
  @transactions = @budget.transactions
    .by_category(params[:category_id])
    .by_type(params[:transaction_type])
    .by_date_range(params[:date_from], params[:date_to])
end
```

- [ ] **Step 2: Add filter form to Budget show view**

Update `app/views/budgets/show.html.erb` — add the filter form before the transaction list:

```erb
<h1><%= @budget.name %></h1>
<p><%= @budget.description %></p>

<div>
  <%= link_to "Edit", edit_budget_path(@budget) %>
  <%= link_to "Back", budgets_path %>
  <%= button_to "Delete", budget_path(@budget), method: :delete,
      data: { turbo_confirm: "Are you sure? This will delete all transactions." } %>
</div>

<div>
  <%= link_to "Add Transaction", new_budget_transaction_path(@budget) %>
  <%= link_to "Upload CSV", new_budget_import_path(@budget) %>
</div>

<%= form_with(url: budget_path(@budget), method: :get,
    data: { turbo_frame: "transactions_list", controller: "filter-form" }) do |f| %>
  <div>
    <%= f.label :category_id, "Category" %>
    <%= f.collection_select :category_id, @categories, :id, :name,
        { include_blank: "All Categories" },
        { data: { action: "change->filter-form#submit" } } %>
  </div>

  <div>
    <%= f.label :transaction_type, "Type" %>
    <%= f.select :transaction_type,
        options_for_select([["All", ""], ["Income", "income"], ["Expense", "expense"]], params[:transaction_type]),
        {},
        { data: { action: "change->filter-form#submit" } } %>
  </div>

  <div>
    <%= f.label :date_from, "From" %>
    <%= f.date_field :date_from, value: params[:date_from],
        data: { action: "change->filter-form#submit" } %>
  </div>

  <div>
    <%= f.label :date_to, "To" %>
    <%= f.date_field :date_to, value: params[:date_to],
        data: { action: "change->filter-form#submit" } %>
  </div>

  <div>
    <%= f.submit "Filter" %>
  </div>
<% end %>

<%= render "transactions/list", budget: @budget, transactions: @transactions,
    categories: @categories %>
```

- [ ] **Step 3: Create filter form Stimulus controller**

Create `app/javascript/controllers/filter_form_controller.js`:

```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  submit() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => {
      this.element.requestSubmit()
    }, 300)
  }
}
```

- [ ] **Step 4: Verify filtering works by running tests**

```bash
bundle exec rspec
```

Expected: all pass

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: transaction filtering with Turbo Frames and Stimulus auto-submit"
```

---

### Task 6: Category CRUD with Reassignment

**Files:**
- Create: `app/controllers/categories_controller.rb`
- Create: `app/views/categories/` (index, new, edit, _form, _reassign_modal)
- Create: `spec/requests/categories_spec.rb`
- Create: `spec/models/category_spec.rb`

- [ ] **Step 1: Write Category model spec**

Create `spec/models/category_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe Category, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:transactions) }
  end

  describe "validations" do
    subject { build(:category) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_uniqueness_of(:name).scoped_to(:user_id) }
  end

  describe "#transaction_count" do
    let(:user) { create(:user) }
    let(:category) { user.categories.first }
    let(:budget) { create(:budget, user: user) }

    it "returns the number of transactions using this category" do
      create(:transaction, budget: budget, category: category)
      create(:transaction, budget: budget, category: category)

      expect(category.transactions.count).to eq(2)
    end
  end
end
```

- [ ] **Step 2: Run test to verify it passes**

```bash
bundle exec rspec spec/models/category_spec.rb
```

Expected: all pass (model already implemented in Task 2)

- [ ] **Step 3: Write Categories request spec**

Create `spec/requests/categories_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Categories", type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  describe "GET /categories" do
    it "returns a successful response" do
      get categories_path
      expect(response).to have_http_status(:success)
    end

    it "displays user's categories" do
      get categories_path
      expect(response.body).to include("Salary")
    end
  end

  describe "GET /categories/new" do
    it "returns a successful response" do
      get new_category_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /categories" do
    it "creates a new category" do
      expect {
        post categories_path, params: { category: { name: "Custom Category" } }
      }.to change(Category, :count).by(1)

      expect(response).to redirect_to(categories_path)
    end

    it "renders new on invalid params" do
      post categories_path, params: { category: { name: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "rejects duplicate names for the same user" do
      post categories_path, params: { category: { name: "Salary" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /categories/:id" do
    it "updates the category" do
      category = user.categories.find_by(name: "Salary")
      patch category_path(category), params: { category: { name: "Monthly Salary" } }
      expect(category.reload.name).to eq("Monthly Salary")
      expect(response).to redirect_to(categories_path)
    end
  end

  describe "DELETE /categories/:id" do
    context "when category has no transactions" do
      it "deletes the category" do
        category = user.categories.find_by(name: "Salary")
        expect {
          delete category_path(category)
        }.to change(Category, :count).by(-1)
      end
    end

    context "when category has transactions" do
      it "reassigns transactions to the specified category and deletes" do
        budget = create(:budget, user: user)
        old_category = user.categories.find_by(name: "Salary")
        new_category = user.categories.find_by(name: "Groceries")
        transaction = create(:transaction, budget: budget, category: old_category)

        expect {
          delete category_path(old_category), params: { reassign_to: new_category.id }
        }.to change(Category, :count).by(-1)

        expect(transaction.reload.category).to eq(new_category)
      end

      it "does not delete if no reassignment target provided" do
        budget = create(:budget, user: user)
        category = user.categories.find_by(name: "Salary")
        create(:transaction, budget: budget, category: category)

        expect {
          delete category_path(category)
        }.not_to change(Category, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
```

- [ ] **Step 4: Run request spec to verify it fails**

```bash
bundle exec rspec spec/requests/categories_spec.rb
```

Expected: FAIL — controller not defined.

- [ ] **Step 5: Implement CategoriesController**

Create `app/controllers/categories_controller.rb`:

```ruby
class CategoriesController < ApplicationController
  before_action :set_category, only: [:edit, :update, :destroy]

  def index
    @categories = current_user.categories.order(:name)
  end

  def new
    @category = current_user.categories.build
  end

  def create
    @category = current_user.categories.build(category_params)

    if @category.save
      redirect_to categories_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @category.update(category_params)
      redirect_to categories_path
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @category.transactions.any? && params[:reassign_to].blank?
      @categories = current_user.categories.where.not(id: @category.id).order(:name)
      render :edit, status: :unprocessable_entity
      return
    end

    if @category.transactions.any?
      new_category = current_user.categories.find(params[:reassign_to])
      @category.transactions.update_all(category_id: new_category.id)
    end

    @category.destroy
    redirect_to categories_path
  end

  private

  def set_category
    @category = current_user.categories.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name)
  end
end
```

- [ ] **Step 6: Create Category views**

Create `app/views/categories/_form.html.erb`:

```erb
<%= form_with(model: category, class: "space-y-4") do |f| %>
  <% if category.errors.any? %>
    <div class="text-red-600">
      <h3><%= pluralize(category.errors.count, "error") %> prohibited this category from being saved:</h3>
      <ul>
        <% category.errors.full_messages.each do |message| %>
          <li><%= message %></li>
        <% end %>
      </ul>
    </div>
  <% end %>

  <div>
    <%= f.label :name %>
    <%= f.text_field :name, required: true %>
  </div>

  <div>
    <%= f.submit %>
  </div>
<% end %>
```

Create `app/views/categories/index.html.erb`:

```erb
<h1>Categories</h1>

<%= link_to "New Category", new_category_path %>

<table>
  <thead>
    <tr>
      <th>Name</th>
      <th>Transactions</th>
      <th>Actions</th>
    </tr>
  </thead>
  <tbody>
    <% @categories.each do |category| %>
      <tr>
        <td><%= category.name %></td>
        <td><%= category.transactions.count %></td>
        <td>
          <%= link_to "Edit", edit_category_path(category) %>
          <% if category.transactions.any? %>
            <%= link_to "Delete", edit_category_path(category, delete: true) %>
          <% else %>
            <%= button_to "Delete", category_path(category), method: :delete,
                data: { turbo_confirm: "Are you sure?" } %>
          <% end %>
        </td>
      </tr>
    <% end %>
  </tbody>
</table>
```

Create `app/views/categories/new.html.erb`:

```erb
<h1>New Category</h1>

<%= render "form", category: @category %>

<%= link_to "Back", categories_path %>
```

Create `app/views/categories/edit.html.erb`:

```erb
<h1>Edit Category</h1>

<%= render "form", category: @category %>

<% if params[:delete] && @category.transactions.any? %>
  <%= render "reassign_modal", category: @category %>
<% end %>

<%= link_to "Back", categories_path %>
```

Create `app/views/categories/_reassign_modal.html.erb`:

```erb
<div>
  <h2>Reassign Transactions</h2>
  <p>This category has <%= @category.transactions.count %> transaction(s). Choose a category to reassign them to before deleting:</p>

  <%= form_with(url: category_path(@category), method: :delete) do |f| %>
    <div>
      <%= f.label :reassign_to, "Reassign to" %>
      <%= f.collection_select :reassign_to,
          current_user.categories.where.not(id: @category.id).order(:name),
          :id, :name, { prompt: "Select category" } %>
    </div>

    <div>
      <%= f.submit "Delete and Reassign" %>
      <%= link_to "Cancel", categories_path %>
    </div>
  <% end %>
</div>
```

- [ ] **Step 7: Run all tests**

```bash
bundle exec rspec
```

Expected: all pass

- [ ] **Step 8: Commit**

```bash
git add -A
git commit -m "feat: Category CRUD with transaction reassignment on delete"
```

---

### Task 7: CSV Import

**Files:**
- Create: `app/services/csv_import_service.rb`
- Create: `app/controllers/imports_controller.rb`
- Create: `app/views/imports/` (new, create)
- Create: `spec/services/csv_import_service_spec.rb`
- Create: `spec/requests/imports_spec.rb`
- Modify: `config/routes.rb`

- [ ] **Step 1: Add import routes**

Update `config/routes.rb`:

```ruby
Rails.application.routes.draw do
  devise_for :users

  resources :budgets do
    resources :transactions, except: [:index, :show]
    resources :imports, only: [:new, :create]
  end

  resources :categories

  root "dashboards#show"
end
```

- [ ] **Step 2: Write CsvImportService spec**

Create `spec/services/csv_import_service_spec.rb`:

```ruby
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
```

- [ ] **Step 3: Run test to verify it fails**

```bash
bundle exec rspec spec/services/csv_import_service_spec.rb
```

Expected: FAIL — `CsvImportService` not defined.

- [ ] **Step 4: Implement CsvImportService**

Create `app/services/csv_import_service.rb`:

```ruby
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

    # Date
    begin
      data[:date] = Date.parse(row[:date].to_s)
    rescue Date::Error, TypeError
      errors << "Invalid date format"
    end

    # Description
    if row[:description].to_s.strip.empty?
      errors << "Description can't be blank"
    else
      data[:description] = row[:description].to_s.strip
    end

    # Amount
    amount = row[:amount].to_s.strip.to_f
    if amount <= 0
      errors << "Amount must be greater than 0"
    else
      data[:amount] = amount
    end

    # Type
    type = row[:type].to_s.strip.downcase
    if VALID_TYPES.include?(type)
      data[:transaction_type] = type
    else
      errors << "Type must be 'income' or 'expense'"
    end

    # Category
    data[:category_name] = row[:category].to_s.strip
    errors << "Category can't be blank" if data[:category_name].empty?

    { valid: errors.empty?, data: data, errors: errors, raw: row.to_h }
  end

  def find_or_create_category(name)
    @user.categories.find_or_create_by!(name: name)
  end
end
```

- [ ] **Step 5: Run service tests**

```bash
bundle exec rspec spec/services/csv_import_service_spec.rb
```

Expected: all pass

- [ ] **Step 6: Write Imports request spec**

Create `spec/requests/imports_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Imports", type: :request do
  let(:user) { create(:user) }
  let(:budget) { create(:budget, user: user) }

  before { sign_in user }

  describe "GET /budgets/:budget_id/imports/new" do
    it "returns a successful response" do
      get new_budget_import_path(budget)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /budgets/:budget_id/imports" do
    context "with preview step" do
      it "shows preview of parsed CSV" do
        file = fixture_file_upload(
          StringIO.new("date,description,amount,type,category\n2026-04-01,Salary,8500.00,income,Salary"),
          "text/csv"
        )

        post budget_imports_path(budget), params: { file: file }
        expect(response).to have_http_status(:success)
        expect(response.body).to include("Salary")
        expect(response.body).to include("8500")
      end
    end

    context "with confirm step" do
      it "imports transactions from stored CSV data" do
        post budget_imports_path(budget), params: {
          csv_data: "date,description,amount,type,category\n2026-04-01,Salary,8500.00,income,Salary",
          confirm: "true"
        }

        expect(budget.transactions.count).to eq(1)
        expect(response.body).to include("Imported 1 of 1")
      end
    end
  end
end
```

- [ ] **Step 7: Run request spec to verify it fails**

```bash
bundle exec rspec spec/requests/imports_spec.rb
```

Expected: FAIL — controller not defined.

- [ ] **Step 8: Implement ImportsController**

Create `app/controllers/imports_controller.rb`:

```ruby
class ImportsController < ApplicationController
  before_action :set_budget

  def new
  end

  def create
    if params[:confirm].present?
      import_confirmed
    else
      preview_upload
    end
  end

  private

  def set_budget
    @budget = current_user.budgets.find(params[:budget_id])
  end

  def preview_upload
    if params[:file].blank?
      redirect_to new_budget_import_path(@budget), alert: "Please select a CSV file."
      return
    end

    csv_content = params[:file].read.force_encoding("UTF-8")
    @service = CsvImportService.new(csv_content, current_user, @budget)
    @result = @service.parse
    @csv_data = csv_content

    render :create
  end

  def import_confirmed
    csv_content = params[:csv_data]
    service = CsvImportService.new(csv_content, current_user, @budget)
    service.parse
    @result = service.import

    render :create
  end
end
```

- [ ] **Step 9: Create Import views**

Create `app/views/imports/new.html.erb`:

```erb
<h1>Import Transactions to <%= @budget.name %></h1>

<p>Upload a CSV file with the following format:</p>
<code>date,description,amount,type,category</code>

<%= form_with(url: budget_imports_path(@budget), method: :post, multipart: true) do |f| %>
  <div>
    <%= f.label :file, "CSV File" %>
    <%= f.file_field :file, accept: ".csv" %>
  </div>

  <div>
    <%= f.submit "Upload and Preview" %>
  </div>
<% end %>

<%= link_to "Back", budget_path(@budget) %>
```

Create `app/views/imports/create.html.erb`:

```erb
<h1>Import Transactions to <%= @budget.name %></h1>

<% if @result[:imported] %>
  <div>
    <h2>Import Complete</h2>
    <p>Imported <%= @result[:imported] %> of <%= @result[:total] %> transactions. <%= @result[:skipped] %> rows skipped.</p>
    <%= link_to "Back to Budget", budget_path(@budget) %>
  </div>
<% else %>
  <h2>Preview</h2>

  <table>
    <thead>
      <tr>
        <th>Status</th>
        <th>Date</th>
        <th>Description</th>
        <th>Amount</th>
        <th>Type</th>
        <th>Category</th>
        <th>Errors</th>
      </tr>
    </thead>
    <tbody>
      <% @result[:rows].each do |row| %>
        <tr style="background-color: <%= row[:valid] ? '#e6ffe6' : '#ffe6e6' %>;">
          <td><%= row[:valid] ? "Valid" : "Invalid" %></td>
          <td><%= row[:raw][:date] %></td>
          <td><%= row[:raw][:description] %></td>
          <td><%= row[:raw][:amount] %></td>
          <td><%= row[:raw][:type] %></td>
          <td><%= row[:raw][:category] %></td>
          <td><%= row[:errors].join(", ") if row[:errors].any? %></td>
        </tr>
      <% end %>
    </tbody>
  </table>

  <% valid_count = @result[:rows].count { |r| r[:valid] } %>
  <% invalid_count = @result[:rows].count { |r| !r[:valid] } %>
  <p><%= valid_count %> valid, <%= invalid_count %> invalid rows.</p>

  <%= form_with(url: budget_imports_path(@budget), method: :post) do |f| %>
    <%= f.hidden_field :csv_data, value: @csv_data %>
    <%= f.hidden_field :confirm, value: "true" %>
    <%= f.submit "Confirm Import (#{valid_count} transactions)" %>
  <% end %>

  <%= link_to "Cancel", budget_path(@budget) %>
<% end %>
```

- [ ] **Step 10: Run all tests**

```bash
bundle exec rspec
```

Expected: all pass

- [ ] **Step 11: Commit**

```bash
git add -A
git commit -m "feat: CSV import with preview, validation, and auto-category creation"
```

---

### Task 8: Dashboard

**Files:**
- Create: `app/controllers/dashboards_controller.rb`
- Create: `app/views/dashboards/show.html.erb`
- Create: `app/javascript/controllers/chart_controller.js`
- Create: `spec/requests/dashboards_spec.rb`

- [ ] **Step 1: Write Dashboard request spec**

Create `spec/requests/dashboards_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Dashboard", type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  describe "GET /" do
    it "returns a successful response" do
      get root_path
      expect(response).to have_http_status(:success)
    end

    it "displays total balance across all budgets" do
      budget = create(:budget, user: user)
      category = user.categories.first
      create(:transaction, :income, budget: budget, category: category, amount: 5000)
      create(:transaction, :expense, budget: budget, category: category, amount: 2000)

      get root_path
      expect(response.body).to include("3,000.00")
    end

    it "displays per-budget balances" do
      budget1 = create(:budget, user: user, name: "Personal")
      budget2 = create(:budget, user: user, name: "Business")
      category = user.categories.first

      create(:transaction, :income, budget: budget1, category: category, amount: 1000)
      create(:transaction, :income, budget: budget2, category: category, amount: 2000)

      get root_path
      expect(response.body).to include("Personal")
      expect(response.body).to include("Business")
    end
  end
end
```

- [ ] **Step 2: Run test to verify it fails**

```bash
bundle exec rspec spec/requests/dashboards_spec.rb
```

Expected: FAIL — controller not defined.

- [ ] **Step 3: Implement DashboardsController**

Create `app/controllers/dashboards_controller.rb`:

```ruby
class DashboardsController < ApplicationController
  def show
    @budgets = current_user.budgets.order(:name)
    @total_balance = @budgets.sum { |b| b.balance }

    current_month_start = Date.current.beginning_of_month
    current_month_end = Date.current.end_of_month

    current_month_transactions = Transaction
      .joins(:budget)
      .where(budgets: { user_id: current_user.id })
      .where(date: current_month_start..current_month_end)

    @monthly_income = current_month_transactions.income.sum(:amount)
    @monthly_expenses = current_month_transactions.expense.sum(:amount)
  end
end
```

- [ ] **Step 4: Create Dashboard view**

Create `app/views/dashboards/show.html.erb`:

```erb
<h1>Dashboard</h1>

<div>
  <h2>Total Balance: <%= number_to_currency(@total_balance, unit: "PLN ", precision: 2) %></h2>
</div>

<h2>Budgets</h2>
<div>
  <% @budgets.each do |budget| %>
    <%= link_to budget_path(budget) do %>
      <div>
        <h3><%= budget.name %></h3>
        <p><%= number_to_currency(budget.balance, unit: "PLN ", precision: 2) %></p>
      </div>
    <% end %>
  <% end %>
</div>

<% if @budgets.empty? %>
  <p>No budgets yet. <%= link_to "Create your first budget", new_budget_path %>.</p>
<% end %>

<h2>Income vs. Expenses (<%= Date.current.strftime("%B %Y") %>)</h2>

<div data-controller="chart"
     data-chart-income-value="<%= @monthly_income %>"
     data-chart-expenses-value="<%= @monthly_expenses %>">
  <canvas data-chart-target="canvas" width="400" height="200"></canvas>
</div>
```

- [ ] **Step 5: Create Chart Stimulus controller**

Create `app/javascript/controllers/chart_controller.js`:

```javascript
import { Controller } from "@hotwired/stimulus"
import Chart from "chart.js/auto"

export default class extends Controller {
  static targets = ["canvas"]
  static values = {
    income: Number,
    expenses: Number
  }

  connect() {
    new Chart(this.canvasTarget, {
      type: "bar",
      data: {
        labels: ["Income", "Expenses"],
        datasets: [{
          label: "Amount (PLN)",
          data: [this.incomeValue, this.expensesValue],
          backgroundColor: [
            "rgba(34, 197, 94, 0.7)",
            "rgba(239, 68, 68, 0.7)"
          ],
          borderColor: [
            "rgb(34, 197, 94)",
            "rgb(239, 68, 68)"
          ],
          borderWidth: 1
        }]
      },
      options: {
        responsive: true,
        scales: {
          y: {
            beginAtZero: true
          }
        }
      }
    })
  }
}
```

- [ ] **Step 6: Run all tests**

```bash
bundle exec rspec
```

Expected: all pass

- [ ] **Step 7: Commit**

```bash
git add -A
git commit -m "feat: Dashboard with total balance, per-budget balances, income/expenses chart"
```

---

### Task 9: Application Layout & Navigation

**Files:**
- Modify: `app/views/layouts/application.html.erb`

- [ ] **Step 1: Update application layout with navbar**

Update `app/views/layouts/application.html.erb`:

```erb
<!DOCTYPE html>
<html>
  <head>
    <title>Budget Manager</title>
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <%= csrf_meta_tags %>
    <%= csp_meta_tag %>
    <%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>
    <%= javascript_importmap_tags %>
  </head>

  <body>
    <nav>
      <div>
        <strong><%= link_to "Budget Manager", root_path %></strong>

        <% if user_signed_in? %>
          <div>
            <%= link_to "Dashboard", root_path %>
            <%= link_to "Budgets", budgets_path %>
            <%= link_to "Categories", categories_path %>
          </div>

          <div>
            <span><%= current_user.email %></span>
            <%= button_to "Log out", destroy_user_session_path, method: :delete %>
          </div>
        <% end %>
      </div>
    </nav>

    <main>
      <% if notice.present? %>
        <div><%= notice %></div>
      <% end %>

      <% if alert.present? %>
        <div><%= alert %></div>
      <% end %>

      <%= yield %>
    </main>
  </body>
</html>
```

- [ ] **Step 2: Run all tests**

```bash
bundle exec rspec
```

Expected: all pass

- [ ] **Step 3: Commit**

```bash
git add -A
git commit -m "feat: application layout with navigation bar"
```

---

### Task 10: Final Verification & Cleanup

**Files:**
- Various — fix any remaining issues

- [ ] **Step 1: Run the full test suite**

```bash
bundle exec rspec
```

Expected: all examples pass, 0 failures

- [ ] **Step 2: Start the server and verify manually**

```bash
rails db:create db:migrate
rails server
```

Visit `http://localhost:3000` and verify:
- Sign up works
- 30 categories are seeded
- Create a budget
- Add transactions (income and expense)
- Filters work on budget detail page
- CSV import works (upload, preview, confirm)
- Dashboard shows correct balances and chart
- Category management with reassignment works

- [ ] **Step 3: Final commit**

```bash
git add -A
git commit -m "chore: final cleanup and verification"
```
