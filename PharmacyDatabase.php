<?php

class PharmacyDatabase
{
    private mysqli $connection;

    public function __construct()
    {
        $host = getenv('PHARMACY_DB_HOST') ?: 'localhost';
        $port = (int) (getenv('PHARMACY_DB_PORT') ?: 3306);
        $name = getenv('PHARMACY_DB_NAME') ?: 'pharmacy_portal_db';
        $user = getenv('PHARMACY_DB_USER') ?: 'root';
        $password = getenv('PHARMACY_DB_PASSWORD') ?: '';

        mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

        $this->connection = new mysqli(
            $host, $user, $password, $name, $port
        );

        $this->connection->set_charset('utf8mb4');
    }

    // Get all prescriptions
    public function getAllPrescriptions(): array
    {
        $sql = 'SELECT p.prescriptionId, p.userId, p.medicationId,
                       m.medicationName, p.prescribedDate,
                       p.dosageInstructions, p.quantity, p.refillCount
                FROM Prescriptions AS p
                INNER JOIN Medications AS m
                ON m.medicationId = p.medicationId
                ORDER BY p.prescribedDate DESC';

        return $this->connection->query($sql)
            ->fetch_all(MYSQLI_ASSOC);
    }

    // Find a patient
    public function findPatientByUsername(string $userName): ?array
    {
        $stmt = $this->connection->prepare(
            "SELECT userId, userName, contactInfo, userType
             FROM Users
             WHERE userName = ? AND userType = 'patient'"
        );

        $stmt->bind_param('s', $userName);
        $stmt->execute();

        $row = $stmt->get_result()->fetch_assoc();
        $stmt->close();

        return $row ?: null;
    }

    // Task 1: Add prescription
    public function addPrescription(
        string $patientUserName,
        int $medicationId,
        string $dosageInstructions,
        int $quantity
    ): int {
        if ($quantity <= 0 || $medicationId <= 0) {
            throw new InvalidArgumentException(
                'Invalid medication or quantity.'
            );
        }

        $patient = $this->findPatientByUsername($patientUserName);

        if (!$patient) {
            throw new InvalidArgumentException('Patient not found.');
        }

        $stmt = $this->connection->prepare(
            'SELECT medicationId FROM Medications
             WHERE medicationId = ?'
        );

        $stmt->bind_param('i', $medicationId);
        $stmt->execute();

        $medication = $stmt->get_result()->fetch_assoc();
        $stmt->close();

        if (!$medication) {
            throw new InvalidArgumentException('Medication not found.');
        }

        $userId = (int) $patient['userId'];

        $stmt = $this->connection->prepare(
            'INSERT INTO Prescriptions
             (userId, medicationId, prescribedDate,
              dosageInstructions, quantity, refillCount)
             VALUES (?, ?, NOW(), ?, ?, 0)'
        );

        $stmt->bind_param(
            'iisi',
            $userId,
            $medicationId,
            $dosageInstructions,
            $quantity
        );

        $stmt->execute();

        $id = $this->connection->insert_id;
        $stmt->close();

        return (int) $id;
    }

    // Task 2: Add user
    public function addUser(
        string $userName,
        string $contactInfo,
        string $userType
    ): int {
        $userName = trim($userName);
        $contactInfo = trim($contactInfo);

        if ($userName === '' || $contactInfo === '') {
            throw new InvalidArgumentException(
                'Username and contact information are required.'
            );
        }

        if (!in_array($userType, ['patient', 'pharmacist'], true)) {
            throw new InvalidArgumentException('Invalid user type.');
        }

        $stmt = $this->connection->prepare(
            'INSERT INTO Users
             (userName, contactInfo, userType)
             VALUES (?, ?, ?)'
        );

        $stmt->bind_param(
            'sss',
            $userName,
            $contactInfo,
            $userType
        );

        try {
            $stmt->execute();
            return (int) $this->connection->insert_id;
        } catch (mysqli_sql_exception $error) {
            if ($error->getCode() === 1062) {
                throw new InvalidArgumentException(
                    'Username already exists.'
                );
            }

            throw $error;
        } finally {
            $stmt->close();
        }
    }

    // Task 3: View medication inventory
    public function medicationInventory(): array
    {
        $sql = 'SELECT * FROM MedicationInventoryView';

        return $this->connection->query($sql)
            ->fetch_all(MYSQLI_ASSOC);
    }

    // Task 4: Patient prescription history
    public function getPatientPrescriptionHistory(
        int $patientId
    ): array {
        if ($patientId <= 0) {
            throw new InvalidArgumentException('Invalid patient ID.');
        }

        $stmt = $this->connection->prepare(
            "SELECT p.prescriptionId, p.userId, p.medicationId,
                    u.userName, m.medicationName, m.dosage,
                    m.manufacturer, p.prescribedDate,
                    p.dosageInstructions, p.quantity,
                    p.refillCount
             FROM Prescriptions p
             JOIN Users u ON p.userId = u.userId
             JOIN Medications m
             ON p.medicationId = m.medicationId
             WHERE p.userId = ? AND u.userType = 'patient'
             ORDER BY p.prescribedDate DESC"
        );

        $stmt->bind_param('i', $patientId);
        $stmt->execute();

        $rows = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();

        return $rows;
    }

    // Task 5: Low stock medications
    public function getLowStockMedications(
        int $threshold
    ): array {
        if ($threshold < 0) {
            throw new InvalidArgumentException('Invalid threshold.');
        }

        $stmt = $this->connection->prepare(
            'SELECT m.medicationId, m.medicationName,
                    m.dosage, m.manufacturer,
                    i.quantityAvailable
             FROM Medications m
             JOIN Inventory i
             ON m.medicationId = i.medicationId
             WHERE i.quantityAvailable <= ?
             ORDER BY i.quantityAvailable ASC'
        );

        $stmt->bind_param('i', $threshold);
        $stmt->execute();

        $rows = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();

        return $rows;
    }

    // Task 6: Process sale
    public function processSale(
        int $prescriptionId,
        int $quantitySold
    ): void {
        if ($prescriptionId <= 0 || $quantitySold <= 0) {
            throw new InvalidArgumentException(
                'Invalid prescription or quantity.'
            );
        }

        $stmt = $this->connection->prepare(
            'CALL ProcessSale(?, ?)'
        );

        $stmt->bind_param(
            'ii',
            $prescriptionId,
            $quantitySold
        );

        try {
            $stmt->execute();

            while ($stmt->more_results()) {
                $stmt->next_result();

                $result = $stmt->get_result();

                if ($result instanceof mysqli_result) {
                    $result->free();
                }
            }
        } finally {
            $stmt->close();
        }
    }
}