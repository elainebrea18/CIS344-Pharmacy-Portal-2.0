-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 29, 2026 at 10:49 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET FOREIGN_KEY_CHECKS=0;
SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `pharmacy_portal_db`
--
CREATE DATABASE IF NOT EXISTS `pharmacy_portal_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `pharmacy_portal_db`;

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `AddOrUpdateUser` (IN `p_userId` INT, IN `p_userName` VARCHAR(100), IN `p_contactInfo` VARCHAR(255), IN `p_userType` VARCHAR(20))   BEGIN
    IF p_userType IS NULL OR
       p_userType NOT IN ('patient', 'pharmacist') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid user type';
    END IF;

    IF p_userName IS NULL OR TRIM(p_userName) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Username is required';
    END IF;

    IF EXISTS (
        SELECT 1 FROM Users
        WHERE userName = p_userName
        AND (p_userId IS NULL OR userId <> p_userId)
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Username already exists';
    END IF;

    IF p_userId IS NULL THEN
        INSERT INTO Users
        (userName, contactInfo, userType)
        VALUES
        (p_userName, p_contactInfo, p_userType);
    ELSE
        IF NOT EXISTS (
            SELECT 1 FROM Users WHERE userId = p_userId
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'User not found';
        END IF;

        UPDATE Users
        SET userName = p_userName,
            contactInfo = p_contactInfo,
            userType = p_userType
        WHERE userId = p_userId;
    END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `ProcessSale` (IN `p_prescriptionId` INT, IN `p_quantitySold` INT)   BEGIN
    DECLARE medId INT;
    DECLARE stock INT;
    DECLARE medPrice DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_quantitySold IS NULL OR p_quantitySold <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid quantity';
    END IF;

    SELECT medicationId INTO medId
    FROM Prescriptions
    WHERE prescriptionId = p_prescriptionId;

    IF medId IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Prescription not found';
    END IF;

    SELECT quantityAvailable INTO stock
    FROM Inventory
    WHERE medicationId = medId
    FOR UPDATE;

    IF stock IS NULL OR stock < p_quantitySold THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock';
    END IF;

    SELECT price INTO medPrice
    FROM Medications
    WHERE medicationId = medId;

    INSERT INTO Sales
    (prescriptionId, quantitySold, saleAmount)
    VALUES
    (p_prescriptionId, p_quantitySold,
     p_quantitySold * medPrice);

    UPDATE Inventory
    SET quantityAvailable = quantityAvailable - p_quantitySold
    WHERE medicationId = medId;

    COMMIT;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `inventory`
--

CREATE TABLE `inventory` (
  `inventoryId` int(11) NOT NULL,
  `medicationId` int(11) NOT NULL,
  `quantityAvailable` int(11) NOT NULL DEFAULT 0,
  `lastUpdated` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CHECK (`quantityAvailable` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `inventory`
--

INSERT INTO `inventory` (`inventoryId`, `medicationId`, `quantityAvailable`, `lastUpdated`) VALUES
(1, 1, 90, '2026-11-29 00:16:25'),
(2, 2, 50, '2026-11-28 22:45:27'),
(3, 3, 8, '2026-11-28 22:45:27');

--
-- Triggers `inventory`
--
DELIMITER $$
CREATE TRIGGER `CheckInventory` BEFORE UPDATE ON `inventory` FOR EACH ROW BEGIN
    IF NEW.quantityAvailable < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Inventory cannot be negative';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Stand-in structure for view `medicationinventoryview`
-- (See below for the actual view)
--
CREATE TABLE `medicationinventoryview` (
`medicationId` int(11)
,`medicationName` varchar(100)
,`dosage` varchar(100)
,`manufacturer` varchar(100)
,`quantityAvailable` int(11)
);

-- --------------------------------------------------------

--
-- Table structure for table `medications`
--

CREATE TABLE `medications` (
  `medicationId` int(11) NOT NULL,
  `medicationName` varchar(100) NOT NULL,
  `dosage` varchar(100) NOT NULL,
  `manufacturer` varchar(100) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  CHECK (`price` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `medications`
--

INSERT INTO `medications` (`medicationId`, `medicationName`, `dosage`, `manufacturer`, `price`) VALUES
(1, 'Amoxicillin', '500 mg', 'Demo Pharma A', 2.50),
(2, 'Ibuprofen', '200 mg', 'Demo Pharma B', 1.50),
(3, 'Metformin', '500 mg', 'Demo Pharma C', 3.00);

-- --------------------------------------------------------

--
-- Stand-in structure for view `patientprescriptionsummaryview`
-- (See below for the actual view)
--
CREATE TABLE `patientprescriptionsummaryview` (
`userName` varchar(100)
,`medicationName` varchar(100)
,`prescribedDate` datetime
,`quantity` int(11)
,`refillCount` int(11)
);

-- --------------------------------------------------------

--
-- Table structure for table `prescriptions`
--

CREATE TABLE `prescriptions` (
  `prescriptionId` int(11) NOT NULL,
  `userId` int(11) NOT NULL,
  `medicationId` int(11) NOT NULL,
  `prescribedDate` datetime NOT NULL DEFAULT current_timestamp(),
  `dosageInstructions` varchar(255) NOT NULL,
  `quantity` int(11) NOT NULL,
  `refillCount` int(11) NOT NULL DEFAULT 0,
  CHECK (`quantity` > 0),
  CHECK (`refillCount` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `prescriptions`
--

INSERT INTO `prescriptions` (`prescriptionId`, `userId`, `medicationId`, `prescribedDate`, `dosageInstructions`, `quantity`, `refillCount`) VALUES
(1, 1, 1, '2026-11-25 00:00:00', 'Demo instructions A', 20, 0),
(2, 2, 2, '2026-11-26 00:00:00', 'Demo instructions B', 15, 1),
(3, 3, 3, '2026-11-27 00:00:00', 'Demo instructions C', 30, 2),
(4, 6, 2, '2026-11-28 19:41:51', 'once a day', 10, 0);

-- --------------------------------------------------------

--
-- Table structure for table `sales`
--

CREATE TABLE `sales` (
  `saleId` int(11) NOT NULL,
  `prescriptionId` int(11) NOT NULL,
  `saleDate` datetime NOT NULL DEFAULT current_timestamp(),
  `quantitySold` int(11) NOT NULL,
  `saleAmount` decimal(10,2) NOT NULL,
  CHECK (`quantitySold` > 0),
  CHECK (`saleAmount` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `sales`
--

INSERT INTO `sales` (`saleId`, `prescriptionId`, `saleDate`, `quantitySold`, `saleAmount`) VALUES
(1, 1, '2026-11-25 00:00:00', 5, 12.50),
(2, 2, '2026-11-26 00:00:00', 4, 6.00),
(3, 3, '2026-11-27 00:00:00', 2, 6.00),
(4, 1, '2026-11-28 18:04:56', 5, 12.50),
(5, 1, '2026-11-28 19:16:25', 5, 12.50);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `userId` int(11) NOT NULL,
  `userName` varchar(100) NOT NULL,
  `contactInfo` varchar(255) NOT NULL,
  `userType` enum('patient','pharmacist') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`userId`, `userName`, `contactInfo`, `userType`) VALUES
(1, 'Emma Wilson', 'emma@example.com', 'patient'),
(2, 'James Brown', 'james@example.com', 'patient'),
(3, 'Sophia Davis', 'sophia@example.com', 'patient'),
(4, 'Alex Smith', 'alex@example.com', 'pharmacist'),
(5, 'Maria Lopez', 'maria.lopez@example.com', 'patient'),
(6, 'Daniel Miller', 'daniel@example.com', 'patient'),
(8, 'Oliva Mayers', 'oliva@example.com', 'patient');

-- --------------------------------------------------------

--
-- Structure for view `medicationinventoryview`
--
DROP TABLE IF EXISTS `medicationinventoryview`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `medicationinventoryview`  AS SELECT `m`.`medicationId` AS `medicationId`, `m`.`medicationName` AS `medicationName`, `m`.`dosage` AS `dosage`, `m`.`manufacturer` AS `manufacturer`, `i`.`quantityAvailable` AS `quantityAvailable` FROM (`medications` `m` join `inventory` `i` on(`m`.`medicationId` = `i`.`medicationId`)) ;

-- --------------------------------------------------------

--
-- Structure for view `patientprescriptionsummaryview`
--
DROP TABLE IF EXISTS `patientprescriptionsummaryview`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `patientprescriptionsummaryview`  AS SELECT `u`.`userName` AS `userName`, `m`.`medicationName` AS `medicationName`, `p`.`prescribedDate` AS `prescribedDate`, `p`.`quantity` AS `quantity`, `p`.`refillCount` AS `refillCount` FROM ((`prescriptions` `p` join `users` `u` on(`p`.`userId` = `u`.`userId`)) join `medications` `m` on(`p`.`medicationId` = `m`.`medicationId`)) WHERE `u`.`userType` = 'patient' ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `inventory`
--
ALTER TABLE `inventory`
  ADD PRIMARY KEY (`inventoryId`),
  ADD UNIQUE KEY `medicationId` (`medicationId`);

--
-- Indexes for table `medications`
--
ALTER TABLE `medications`
  ADD PRIMARY KEY (`medicationId`);

--
-- Indexes for table `prescriptions`
--
ALTER TABLE `prescriptions`
  ADD PRIMARY KEY (`prescriptionId`),
  ADD KEY `userId` (`userId`),
  ADD KEY `medicationId` (`medicationId`);

--
-- Indexes for table `sales`
--
ALTER TABLE `sales`
  ADD PRIMARY KEY (`saleId`),
  ADD KEY `prescriptionId` (`prescriptionId`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`userId`),
  ADD UNIQUE KEY `userName` (`userName`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `inventory`
--
ALTER TABLE `inventory`
  MODIFY `inventoryId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `medications`
--
ALTER TABLE `medications`
  MODIFY `medicationId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `prescriptions`
--
ALTER TABLE `prescriptions`
  MODIFY `prescriptionId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sales`
--
ALTER TABLE `sales`
  MODIFY `saleId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `userId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `inventory`
--
ALTER TABLE `inventory`
  ADD CONSTRAINT `inventory_ibfk_1` FOREIGN KEY (`medicationId`) REFERENCES `medications` (`medicationId`);

--
-- Constraints for table `prescriptions`
--
ALTER TABLE `prescriptions`
  ADD CONSTRAINT `prescriptions_ibfk_1` FOREIGN KEY (`userId`) REFERENCES `users` (`userId`),
  ADD CONSTRAINT `prescriptions_ibfk_2` FOREIGN KEY (`medicationId`) REFERENCES `medications` (`medicationId`);

--
-- Constraints for table `sales`
--
ALTER TABLE `sales`
  ADD CONSTRAINT `sales_ibfk_1` FOREIGN KEY (`prescriptionId`) REFERENCES `prescriptions` (`prescriptionId`);
SET FOREIGN_KEY_CHECKS=1;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
