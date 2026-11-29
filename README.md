# CIS 344 — Pharmacy Portal 2.0 (Fall 2026)

**Completed Final Project — PHP, XAMPP, and MySQL/MariaDB**

**Student:** Elaine Brea  
**Course:** CIS 344  
**Institution:** Lehman College  
**Instructor:** Professor Yanilda Peralta Ramos  

## Project Overview

Pharmacy Portal 2.0 is a database-driven web application designed to manage pharmacy users, prescriptions, medication inventory, patient history, and sales.

This project completes the required PHP methods, controller actions, SQL objects, and testing described in the instructor's Final Project Requirements.

The application uses fictional patient and prescription data for educational purposes.

## 1. Requirements

- XAMPP with Apache, PHP 8+, and MySQL/MariaDB.
- A web browser and a code editor.
- Git and a GitHub account.

### Development Environment

| Software | Version |
| --- | --- |
| PHP | 8.2.12 |
| MariaDB | 10.4.32 |
| phpMyAdmin | 5.2.1 |
| Operating System | Windows |
| Web Server | Apache (XAMPP) |

## 2. Install and start in XAMPP (Windows)

1. Download or clone the GitHub repository.
2. Rename the project folder to `PharmacyPortal2`.
3. Move the folder to `C:\xampp\htdocs\PharmacyPortal2\`.
4. Open XAMPP Control Panel and start Apache and MySQL.
5. Open `http://localhost/phpmyadmin/`.
6. Select Import and upload `pharmacy_portal_db.sql` into a fresh database environment. The SQL script includes the database creation statement, tables, sample data, stored procedures, views, and trigger.
7. Review the connection settings in `PharmacyDatabase.php`.
8. Open `http://localhost/PharmacyPortal2/index.php`.

Do not open PHP files by double-clicking them or using `file://`. They must be served by Apache.

If the database already exists, back up its contents before attempting to import the SQL script again.

## 3. Database configuration

`PharmacyDatabase.php` reads these optional environment variables and uses the following defaults:

| Variable | Default |
| --- | --- |
| PHARMACY_DB_HOST | localhost |
| PHARMACY_DB_PORT | 3306 |
| PHARMACY_DB_NAME | pharmacy_portal_db |
| PHARMACY_DB_USER | root |
| PHARMACY_DB_PASSWORD | empty string |

These settings are intended for a local classroom installation only.

Never publish real credentials to GitHub. A blank root password is not suitable for public deployment.

The application uses mysqli and prepared statements to perform database operations safely.

## 4. Package contents

```text
PharmacyPortal2/
├── index.php
├── PharmacyDatabase.php
├── PharmacyServer.php
├── pharmacy_portal_db.sql
├── README.md
├── screenshots/
└── templates/
    ├── home.php
    ├── addPrescription.php
    ├── viewPrescription.php
    ├── addUser.php
    ├── viewInventory.php
    ├── patientHistory.php
    ├── lowStock.php
    └── processSale.php
```

## 5. Completed functionality

### Application Features

- Add users with patient or pharmacist roles.
- Add prescriptions for existing patients.
- View all prescriptions using SQL JOINs.
- Display medication inventory.
- Search patient prescription history by patient ID.
- Identify low-stock medications using a configurable threshold.
- Process pharmacy sales.
- Reject sales when inventory is insufficient.
- Display success and error messages.

### Database Methods

The following methods were completed in `PharmacyDatabase.php`:

- `addPrescription()`
- `addUser()`
- `medicationInventory()`
- `getPatientPrescriptionHistory()`
- `getLowStockMedications()`
- `processSale()`

The original working methods, `getAllPrescriptions()` and `findPatientByUsername()`, were preserved.

### Controller Actions

The following controller actions were completed in `PharmacyServer.php`:

- `viewInventory()`
- `addUser()`
- `patientHistory()`
- `lowStock()`
- `processSale()`

The corresponding PHP templates were completed while preserving the original application structure.

### Database Tables

| Table | Purpose |
| --- | --- |
| Users | Stores patient and pharmacist information |
| Medications | Stores medication details and prices |
| Prescriptions | Stores patient prescriptions |
| Inventory | Tracks available medication quantities |
| Sales | Records completed pharmacy sales |

The database uses primary keys, foreign keys, unique keys, and AUTO_INCREMENT identifiers.

### Stored Procedures

**ProcessSale**

Processes a pharmacy sale using a database transaction. The procedure validates the requested quantity, checks available inventory, calculates the sale amount, inserts the sale record, and updates inventory.

If an error occurs, the transaction is rolled back to prevent partial changes.

**AddOrUpdateUser**

Adds a new user or updates an existing user. The procedure validates the username and user type and prevents duplicate usernames.

### Database Views

**MedicationInventoryView**

Combines medication and inventory information using a JOIN.

**PatientPrescriptionSummaryView**

Combines users, prescriptions, and medications to display patient prescription information.

### Database Trigger

**CheckInventory**

A BEFORE UPDATE trigger that prevents inventory quantities from becoming negative.

### Security and Validation

- Prepared statements for database inputs.
- Validation of user roles, IDs, quantities, and thresholds.
- Duplicate username protection.
- HTML escaping of displayed database values.
- Transaction handling with COMMIT and ROLLBACK.
- User-friendly error messages.
- Fictional demonstration data.

This application is intended for educational use in a local environment, not production deployment.

## 6. Testing checklist

The application was tested using XAMPP and phpMyAdmin.

| Test | Result |
| --- | --- |
| Homepage and navigation | Passed |
| Database connection | Passed |
| Add User | Passed |
| Add Prescription | Passed |
| View Prescriptions | Passed |
| View Medication Inventory | Passed |
| Patient Prescription History | Passed |
| Low Stock Report | Passed |
| Successful Sale | Passed |
| Insufficient Stock and Rollback | Passed |

### Successful Sale Test

- Prescription ID: 1
- Quantity sold: 5
- Medication: Amoxicillin
- Price per unit: $2.50
- Total sale amount: $12.50
- Inventory before sale: 95
- Inventory after sale: 90
- Result: Passed

The sale was successfully recorded in the Sales table with Sale ID 5.

### Insufficient Stock Test

- Prescription ID: 3
- Medication: Metformin
- Available quantity: 8
- Requested quantity: 20
- Inventory after rejected sale: 8
- Result: Passed

The transaction was rejected, and no additional sale was recorded.

### Low Stock Test

- Threshold: 10
- Medication displayed: Metformin
- Available quantity: 8
- Result: Passed

### Add Prescription Test

- Prescription ID: 4
- Patient: Daniel Miller
- Patient ID: 6
- Medication: Ibuprofen
- Quantity: 10
- Instructions: once a day
- Result: Passed

### Patient History Test

- Patient ID: 6
- Patient: Daniel Miller
- Medication: Ibuprofen
- Quantity: 10
- Result: Passed

Screenshots provide evidence of the database operations, application functionality, successful transactions, and rollback behavior.

## 7. Submission

The final project submission includes:

- Completed PHP source code.
- Completed PHP templates.
- SQL database export.
- README documentation.
- Testing screenshots.
- Final PDF report with explanations.
- GitHub repository.

The application will be demonstrated using XAMPP during the final project presentation.

## Troubleshooting

- **404 Not Found:** Confirm the project folder is directly under htdocs and the URL matches its name.
- **Apache will not start:** Check whether another program is using port 80 or 443.
- **Database connection failed:** Start MySQL in XAMPP and verify the database configuration.
- **Table or view not found:** Import the provided SQL file.
- **Database object already exists:** Use a fresh database environment or back up the existing database before reinstalling.
- **Blank page or HTTP 500:** Check Apache/PHP error logs and PHP syntax.

## Conclusion

Pharmacy Portal 2.0 demonstrates the integration of PHP and a relational database management system. The project applies database design, SQL JOINs, prepared statements, stored procedures, views, triggers, input validation, and transaction management.

The completed application successfully manages pharmacy users, prescriptions, inventory, patient history, and sales while maintaining database integrity.
