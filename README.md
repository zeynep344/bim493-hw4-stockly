# BIM493 Mobile Programming I - Assignment 4

## Barcode Product Management (Stockly)

A Flutter application for local product inventory management, searchable by barcode. It uses a Hive CE local database and Provider for UI refresh.

## Features

- Create, read, update, and delete products (CRUD)
- Search exact barcode numbers and display the matching product
- Prompt to add a new product if a barcode is not found
- Product table: BarcodeNo (unique key), ProductName, Category, UnitPrice, TaxRate, Price, StockInfo (nullable)
- Final price calculated automatically as UnitPrice * (1 + TaxRate / 100)
- Form validation: required fields, barcode digits, valid price/tax, non-negative stock, duplicate barcodes
- Confirm before deleting a product
- Local persistence after app restart in the same browser profile / device
- Responsive card grid for mobile and desktop widths

## Live Demo

https://zeynep344.github.io/bim493-hw4-stockly/

## Requirements for Local Installation

- Flutter SDK (stable version)
- Dart SDK (included with Flutter)
- Chrome or another modern web browser
- Git (for cloning the repository)
- Internet connection for the initial package installation

No Firebase account, SQL server, or external database setup is required.

## How to Run Locally

1. Download or clone the repository:

```bash
git clone https://github.com/zeynep344/bim493-hw4-stockly.git
cd bim493-hw4-stockly
```

2. Check Flutter installation and install dependencies:

```bash
flutter doctor
flutter pub get
```

3. Run the application with a fixed local address:

```bash
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8080
```

4. Open this URL in a regular browser:

http://127.0.0.1:8080

Keep the terminal running while using the application.
Press q in the terminal to stop the local server.

### Windows Quick Start

Windows users can also double-click `run_stockly.bat`
after installing Flutter and adding it to PATH.

The script installs dependencies and starts the local server.
Then open http://127.0.0.1:8080 in a browser.

## Local Database

Stockly uses Hive CE for local data persistence.

- Products are added, searched, updated, and deleted locally.
- Data persists after closing and reopening the application.
- On the web, data belongs to the browser profile and website origin.
- Always use the same browser and URL to access previous records.
- Data is not synchronized across different computers.
- Clearing browser site data may remove stored products.
- A new user starts with an empty inventory.

## Testing and Building

```bash
flutter test
flutter analyze
flutter build web --release
```

The project includes automated product model tests.
Flutter analyzer may report informational deprecation notices.
## Notes

- This project does not need Firebase or an internet connection after dependencies are installed.
- Local data is per-browser or per-device, not shared across devices. Private/incognito browser sessions may discard stored data.
- If browser site data is cleared, locally stored products may also be removed.
- Barcode is immutable during edit because it is the primary key.
- `StockInfo` can be null (stock not provided), distinct from zero stock.
- Uses a local **Hive CE** key-value database. Each unique barcode is a box key; values are JSON-serialized records following the specified ProductTable schema.

## Team members

- Zeynep Zişan Beylen
- Pelin Kaynarpınar

## Submission

Upload the Flutter **source project** to GitHub or a publicly viewable file-hosting link. Do not include `.dart_tool`, `build`, or other generated caches.

