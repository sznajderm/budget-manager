# Budget Manager Styling Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Style the Budget Manager Rails app with Tailwind CSS using a dashboard-focused aesthetic (Stripe Dashboard style) — card-based layouts, shadows, colored income/expense accents, responsive design.

**Tech:** Tailwind CSS v4 via `tailwindcss-rails` gem (standalone CLI, no Node.js). Works alongside Propshaft + importmap with no conflicts.

---

## Design System

| Role | Tailwind Classes |
|------|-----------------|
| Income | `text-emerald-600`, `bg-emerald-50`, `bg-emerald-100` |
| Expense | `text-rose-600`, `bg-rose-50`, `bg-rose-100` |
| Primary accent | `bg-indigo-600`, `hover:bg-indigo-700`, `text-indigo-600` |
| Page background | `bg-slate-50` |
| Card | `bg-white rounded-xl shadow-sm border border-slate-200` |
| Muted text | `text-slate-500` |

**Reusable patterns:**
- **Card:** `bg-white rounded-xl shadow-sm border border-slate-200 p-6`
- **Primary button:** `px-4 py-2 bg-indigo-600 text-white text-sm font-medium rounded-lg hover:bg-indigo-700 transition-colors`
- **Secondary button:** `px-4 py-2 bg-white text-slate-700 text-sm font-medium rounded-lg border border-slate-300 hover:bg-slate-50`
- **Danger button:** `px-4 py-2 bg-rose-600 text-white text-sm font-medium rounded-lg hover:bg-rose-700`
- **Form input:** `w-full rounded-lg border border-slate-300 px-3 py-2 text-sm shadow-sm focus:border-indigo-500 focus:ring-1 focus:ring-indigo-500`
- **Form label:** `block text-sm font-medium text-slate-700 mb-1`
- **Table:** Card wrapper with `overflow-hidden`, `min-w-full divide-y divide-slate-200`, header `bg-slate-50`
- **Badge (income):** `inline-flex px-2.5 py-0.5 rounded-full text-xs font-medium bg-emerald-100 text-emerald-800`
- **Badge (expense):** `inline-flex px-2.5 py-0.5 rounded-full text-xs font-medium bg-rose-100 text-rose-800`

---

## Steps

### Step 1: Install Tailwind CSS
- [x] Add `gem "tailwindcss-rails"` to Gemfile
- [x] Run `bundle install`
- [x] Run `bin/rails tailwindcss:install`
- [x] Add `stylesheet_link_tag "tailwind"` to layout
- [x] Verify with `bin/rails tailwindcss:build`

**Files:** `Gemfile`, `app/assets/tailwind/application.css`, `app/assets/builds/tailwind.css`, `Procfile.dev`, `bin/dev`

### Step 2: Generate and Style Devise Views
- [x] Run `bin/rails generate devise:views`
- [x] Style login page — centered card (`max-w-md`), styled inputs, primary button
- [x] Style sign up page — same card pattern, password hints
- [x] Style edit account — card with danger zone for account deletion
- [x] Style forgot/reset password pages
- [x] Style shared error messages partial — rose error block
- [x] Style shared links partial — centered indigo links

**Files:** `app/views/devise/sessions/new.html.erb`, `app/views/devise/registrations/new.html.erb`, `app/views/devise/registrations/edit.html.erb`, `app/views/devise/passwords/new.html.erb`, `app/views/devise/passwords/edit.html.erb`, `app/views/devise/shared/_error_messages.html.erb`, `app/views/devise/shared/_links.html.erb`

### Step 3: Restyle Application Layout
- [x] Body: `bg-slate-50 text-slate-900 min-h-screen flex flex-col`
- [x] Navbar: `bg-indigo-600` with white text, responsive mobile nav
- [x] Flash messages: emerald notice, rose alert
- [x] Main container: `max-w-7xl mx-auto` with responsive padding

**File:** `app/views/layouts/application.html.erb`

### Step 4: Restyle Dashboard
- [x] Total balance stat card — color-coded positive/negative
- [x] Budget cards grid — responsive 3-column, hover shadows
- [x] Chart section — card wrapper around canvas
- [x] Empty state — centered CTA button

**File:** `app/views/dashboards/show.html.erb`

### Step 5: Restyle Budget Views
- [x] Index — header row with primary button, table in card
- [x] Show — action buttons, filter form in responsive grid, transactions list
- [x] New/Edit — centered card with form
- [x] Form partial — styled labels, inputs, error block

**Files:** `app/views/budgets/index.html.erb`, `show.html.erb`, `new.html.erb`, `edit.html.erb`, `_form.html.erb`

### Step 6: Restyle Category Views
- [x] Index — table in card, inline edit/delete actions
- [x] New/Edit — centered card
- [x] Form partial — styled form
- [x] Reassign modal — amber warning card with danger button

**Files:** `app/views/categories/index.html.erb`, `new.html.erb`, `edit.html.erb`, `_form.html.erb`, `_reassign_modal.html.erb`

### Step 7: Restyle Transaction Views
- [x] List partial — summary stat pills, table in card
- [x] Transaction partial — income/expense badges, color-coded amounts
- [x] New/Edit — centered card
- [x] Form partial — styled radio buttons, inputs

**Files:** `app/views/transactions/_list.html.erb`, `_transaction.html.erb`, `new.html.erb`, `edit.html.erb`, `_form.html.erb`

### Step 8: Restyle Import Views
- [x] New — dark code block for CSV format, styled file input
- [x] Create — replace inline styles with Tailwind, valid/invalid badges, success card

**Files:** `app/views/imports/new.html.erb`, `create.html.erb`

---

## Development Workflow

- Use `bin/dev` (not `bin/rails server`) to run both Rails and the Tailwind watcher
- `bin/rails tailwindcss:build` for one-off rebuilds
- No `tailwind.config.js` — Tailwind v4 uses CSS-first config via `@import "tailwindcss"`
- Production builds hook into `assets:precompile` automatically

## Verification

1. Run `bin/dev` and visit `localhost:3000`
2. Check all pages visually: auth, dashboard, budgets, categories, transactions, imports
3. Test responsive: resize to mobile width
4. Run `bundle exec rspec` — all 67 tests should pass
