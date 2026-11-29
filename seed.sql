USE pharmacy_portal_db;
SET FOREIGN_KEY_CHECKS=0;
START TRANSACTION;
INSERT INTO `inventory` (`inventoryId`, `medicationId`, `quantityAvailable`, `lastUpdated`) VALUES
(1, 1, 90, '2026-11-29 00:16:25'),
(2, 2, 50, '2026-11-28 22:45:27'),
(3, 3, 8, '2026-11-28 22:45:27');

INSERT INTO `medications` (`medicationId`, `medicationName`, `dosage`, `manufacturer`, `price`) VALUES
(1, 'Amoxicillin', '500 mg', 'Demo Pharma A', 2.50),
(2, 'Ibuprofen', '200 mg', 'Demo Pharma B', 1.50),
(3, 'Metformin', '500 mg', 'Demo Pharma C', 3.00);

INSERT INTO `prescriptions` (`prescriptionId`, `userId`, `medicationId`, `prescribedDate`, `dosageInstructions`, `quantity`, `refillCount`) VALUES
(1, 1, 1, '2026-11-25 00:00:00', 'Demo instructions A', 20, 0),
(2, 2, 2, '2026-11-26 00:00:00', 'Demo instructions B', 15, 1),
(3, 3, 3, '2026-11-27 00:00:00', 'Demo instructions C', 30, 2),
(4, 6, 2, '2026-11-28 19:41:51', 'once a day', 10, 0);

INSERT INTO `sales` (`saleId`, `prescriptionId`, `saleDate`, `quantitySold`, `saleAmount`) VALUES
(1, 1, '2026-11-25 00:00:00', 5, 12.50),
(2, 2, '2026-11-26 00:00:00', 4, 6.00),
(3, 3, '2026-11-27 00:00:00', 2, 6.00),
(4, 1, '2026-11-28 18:04:56', 5, 12.50),
(5, 1, '2026-11-28 19:16:25', 5, 12.50);

INSERT INTO `users` (`userId`, `userName`, `contactInfo`, `userType`) VALUES
(1, 'Emma Wilson', 'emma@example.com', 'patient'),
(2, 'James Brown', 'james@example.com', 'patient'),
(3, 'Sophia Davis', 'sophia@example.com', 'patient'),
(4, 'Alex Smith', 'alex@example.com', 'pharmacist'),
(5, 'Maria Lopez', 'maria.lopez@example.com', 'patient'),
(6, 'Daniel Miller', 'daniel@example.com', 'patient'),
(8, 'Oliva Mayers', 'oliva@example.com', 'patient');
COMMIT;
SET FOREIGN_KEY_CHECKS=1;
