
# Stockly — Inventory Management System

A Flutter-based inventory and sales management application designed to help small businesses manage products, monitor stock, record transactions, and generate sales reports.

## Features

- Dashboard with business statistics
- Product management (Add, Edit, Delete, Search)
- Inventory management and stock adjustments
- Transaction management with automatic stock deduction
- Sales reports and best-selling products
- PDF report export
- Local data persistence using SharedPreferences

## Tech Stack

- Flutter
- Dart
- Material 3
- SharedPreferences
- PDF
- Printing

## Application Workflow

Products → Inventory → Transactions → Reports → PDF Export

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code

### Installation

Clone the repository:

```bash
git clone https://github.com/ramaaditya1506-droid/stockly.git
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

### Run on Web

```bash
flutter run -d chrome
```

## Data Storage

Stockly uses SharedPreferences for local data persistence. Data is stored on the device or browser and is not synchronized across multiple users or devices. A cloud backend is not currently implemented.

## Project Status

Actively developed as a Flutter portfolio project.

## Author

**Rama Aditya**

GitHub: [@ramaaditya1506-droid](https://github.com/ramaaditya1506-droid)

