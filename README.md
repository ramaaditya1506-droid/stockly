# Stockly — Inventory Management System

A Flutter-based inventory and sales management application designed to help small businesses manage products, monitor stock, record transactions, and generate sales reports.

## Overview

Stockly is a portfolio project focused on building a practical inventory management experience with a clean dashboard and connected business workflows.

## Screenshots

### Dashboard
![Stockly Dashboard](screenshots/stockly_dashboard.webp)

### Sales Overview
![Sales Overview](screenshots/stockly_dashboard_sales.webp)

### Product Management
![Products](screenshots/stockly_products.webp)

### Inventory Management
![Inventory](screenshots/stockly_inventory.webp)

### Transaction Management
![Transactions](screenshots/stockly_transactions.webp)

### Sales Reports
![Reports](screenshots/stockly_reports.webp)

## Features

- **Dashboard** — Business overview with revenue, orders, products, and stock statistics.
- **Product Management** — Add, edit, delete, and search products.
- **Inventory Management** — Track stock levels and record stock movements.
- **Transaction Management** — Create sales transactions with automatic stock deduction.
- **Sales Reports** — View revenue, transaction history, and best-selling products.
- **PDF Export** — Generate and print sales reports.
- **Local Data Persistence** — Preserve application data between sessions.

## Tech Stack

- Flutter
- Dart
- Material 3
- SharedPreferences
- PDF
- Printing

## Application Workflow

Products → Inventory → Transactions → Dashboard → Reports

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code

### Installation

Clone the repository:

```bash
git clone https://github.com/ramaaditya1506-droid/stockly.git
cd stockly
flutter pub get
flutter run
```

### Run on Web

```bash
flutter run -d chrome
```

## Data Storage

Stockly currently uses SharedPreferences for local data persistence.

Data is stored locally on the device or browser. It is not synchronized between multiple users or devices. A cloud backend is not currently implemented.

## Project Status

Actively developed as a Flutter portfolio project.

## Author

**Rama Aditya**

GitHub: [@ramaaditya1506-droid](https://github.com/ramaaditya1506-droid)
