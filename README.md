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

## Setup

Create missing Flutter platform files in the extracted project folder:

```powershell
flutter create --project-name bim493_hw4 --platforms=web,android .
flutter pub get
flutter run -d chrome
```

For checks:

```powershell
flutter analyze
flutter test
flutter build web --release
```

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
