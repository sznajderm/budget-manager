# Budget Manager — Product Requirements Document

## Overview

A personal budget management app for tracking income and expenses across multiple budgets (accounts/containers). Built as a local Rails monolith with PostgreSQL.

**Currency:** PLN (hardcoded)

## Tech Stack

- Ruby 3.3+ / Rails 8.x
- PostgreSQL
- Devise (authentication)
- Turbo + Stimulus (ships with Rails)
- Chart.js (dashboard chart, via Importmap)
- Importmap for JS (no Node.js)
- RSpec for testing

## Architecture

- Standard Rails MVC — models, controllers, views (ERB)
- Turbo Frames for: transaction filters, CSV upload preview, category reassignment modal
- Stimulus controllers for: chart rendering, file upload UX, filter form submission
- No API layer for MVP — everything server-rendered
- Balances are computed, not stored — `SUM(income) - SUM(expense)` per budget

## Data Model

### User

| Column             | Type   | Notes                  |
| ------------------ | ------ | ---------------------- |
| email              | string | Devise-managed         |
| encrypted_password | string | Devise-managed         |

### Budget

| Column      | Type    | Notes                       |
| ----------- | ------- | --------------------------- |
| name        | string  | Required                    |
| description | text    | Optional                    |
| user_id     | FK      | belongs_to :user            |

- Has many transactions (cascade delete)

### Category

| Column  | Type   | Notes                        |
| ------- | ------ | ---------------------------- |
| name    | string | Required, unique per user    |
| user_id | FK     | belongs_to :user             |

- Has many transactions
- Seeded with 30 defaults on user creation
- Deletion requires reassigning transactions to another category first

### Transaction

| Column           | Type    | Notes                                    |
| ---------------- | ------- | ---------------------------------------- |
| description      | string  | Required                                 |
| amount           | decimal | Precision: 10, scale: 2, always positive |
| transaction_type | enum    | `income` / `expense`                     |
| date             | date    | Required                                 |
| budget_id        | FK      | belongs_to :budget                       |
| category_id      | FK      | belongs_to :category                     |

### Relationships

- User has many budgets
- User has many categories
- Budget has many transactions
- Category has many transactions
- Deleting a budget cascade-deletes its transactions
- Deleting a category requires reassigning its transactions first

## Default Categories (seeded on user creation)

**Income:**
1. Salary
2. Freelance/Contract
3. Investment Income
4. Rental Income
5. Refunds
6. Gifts Received

**Housing & Utilities:**
7. Rent/Mortgage
8. Electricity
9. Water
10. Gas/Heating
11. Internet & Phone
12. Home Maintenance

**Daily Living:**
13. Groceries
14. Dining Out
15. Coffee & Snacks
16. Clothing

**Transportation:**
17. Fuel
18. Public Transport
19. Car Maintenance
20. Parking & Tolls

**Health & Personal:**
21. Healthcare
22. Pharmacy
23. Fitness & Sports

**Lifestyle:**
24. Entertainment
25. Subscriptions
26. Education
27. Travel & Vacation
28. Gifts & Donations

**Financial:**
29. Insurance
30. Taxes & Fees

## Pages & Navigation

### Layout

Top navbar with: app name, Dashboard link, Budgets link, Categories link, user email + logout button.

### 1. Dashboard (`/dashboard`)

- Total balance across all budgets
- Per-budget balance cards (name + balance, clickable to budget detail)
- Income vs. expenses bar chart for current month (Chart.js via Stimulus)

### 2. Budgets Index (`/budgets`)

- List of budgets with name, description, balance
- "New budget" button
- Click row to navigate to budget detail

### 3. Budget Detail (`/budgets/:id`)

- Budget name, description, balance
- Transactions list with filters:
  - Category (dropdown)
  - Date range (start/end date pickers)
  - Type (income/expense/all)
- Summary bar: total income, total expenses, balance (updates with filters via Turbo Frame)
- "Add transaction" button
- "Upload CSV" button
- Each transaction row: date, description, category, type badge, amount, edit/delete actions

### 4. Transaction Form (`/budgets/:id/transactions/new`, `/budgets/:id/transactions/:id/edit`)

- Fields: description, amount, type (income/expense radio buttons), date, category (dropdown)

### 5. CSV Import (`/budgets/:id/transactions/import`)

- File picker + upload button
- Preview of parsed rows before confirming import
- Valid rows shown in green, invalid rows in red with error message
- User confirms import — only valid rows are imported
- Summary shown: "Imported X of Y transactions. Z rows skipped."

### 6. Categories Index (`/categories`)

- List with name, transaction count
- "New category" button
- Edit/delete actions per row
- Delete triggers reassignment modal (select another category from dropdown)

### 7. Auth Pages

Devise defaults: sign in, sign up, forgot password.

## CSV Import Format

Fixed column structure with required header row:

```csv
date,description,amount,type,category
2026-04-01,Monthly salary,8500.00,income,Salary
2026-04-02,Weekly groceries,235.50,expense,Groceries
```

### Rules

- **Date format:** `YYYY-MM-DD`
- **Amount:** always positive decimal
- **Type:** `income` or `expense` (case-insensitive)
- **Category:** matched by name — if not found, auto-created for the user
- **Header row:** required
- **Encoding:** UTF-8

### Upload Flow

1. User selects file and uploads
2. App parses and shows a preview table with row validation status
3. Valid rows in green, invalid rows in red with error message (e.g., "missing amount", "invalid date")
4. User confirms import — only valid rows are imported
5. Summary: "Imported X of Y transactions. Z rows skipped."

## Implementation Details

- Balance computation: `SUM(income) - SUM(expense)` calculated via scopes, not stored
- Category seeding: triggered on user creation (service object or callback)
- CSV parsing: Ruby's built-in `CSV` library (no extra gems)
- Transaction filters: Turbo Frame updates list + summary bar without full page reload
- Category reassignment on delete: modal with dropdown of remaining categories

## Testing (RSpec)

- Model specs for validations, scopes, and associations
- Request specs for controller actions
- System specs for critical flows:
  - Create budget, add transaction, edit/delete transaction
  - CSV import (valid, invalid, mixed)
  - Category CRUD with reassignment on delete
  - Dashboard displays correct data

## Future Considerations

- Bank account synchronization for automatic transaction import
- Multi-currency support
- Budget targets/limits per category
- Reporting and analytics
