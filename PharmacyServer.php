<?php
/**
 * CIS 344 — Pharmacy Portal 2.0
 * Controller and routing layer.
 */

require_once __DIR__ . '/PharmacyDatabase.php';

class PharmacyPortal
{
    private PharmacyDatabase $db;

    public function __construct()
    {
        $this->db = new PharmacyDatabase();
    }

    public function handleRequest(): void
    {
        $action = $_GET['action'] ?? 'home';

        try {
            switch ($action) {
                case 'addPrescription':
                    $this->addPrescription();
                    break;

                case 'viewPrescription':
                    $this->viewPrescriptions();
                    break;

                case 'viewInventory':
                    $this->viewInventory();
                    break;

                case 'addUser':
                    $this->addUser();
                    break;

                case 'patientHistory':
                    $this->patientHistory();
                    break;

                case 'lowStock':
                    $this->lowStock();
                    break;

                case 'processSale':
                    $this->processSale();
                    break;

                default:
                    $this->home();
            }
        } catch (InvalidArgumentException $error) {
            http_response_code(400);

            echo htmlspecialchars(
                $error->getMessage(),
                ENT_QUOTES,
                'UTF-8'
            );

            echo '<p><a href="index.php">Return Home</a></p>';

        } catch (Throwable $error) {
            http_response_code(500);
            error_log($error->getMessage());

            echo 'Unable to complete the request.';
            echo '<p><a href="index.php">Return Home</a></p>';
        }
    }

    // Homepage
    private function home(): void
    {
        include __DIR__ . '/templates/home.php';
    }

    // View all prescriptions
    private function viewPrescriptions(): void
    {
        $prescriptions = $this->db->getAllPrescriptions();

        include __DIR__ . '/templates/viewPrescription.php';
    }

    // Add prescription
    private function addPrescription(): void
    {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            include __DIR__ . '/templates/addPrescription.php';
            return;
        }

        $patientUserName = trim(
            (string) ($_POST['patient_username'] ?? '')
        );

        $medicationId = filter_var(
            $_POST['medication_id'] ?? null,
            FILTER_VALIDATE_INT
        );

        $quantity = filter_var(
            $_POST['quantity'] ?? null,
            FILTER_VALIDATE_INT
        );

        $instructions = trim(
            (string) ($_POST['dosage_instructions'] ?? '')
        );

        if ($patientUserName === ''
            || $medicationId === false
            || $medicationId < 1
            || $quantity === false
            || $quantity < 1) {

            throw new InvalidArgumentException(
                'Provide a patient username, valid medication ID,
                 and positive quantity.'
            );
        }

        $this->db->addPrescription(
            $patientUserName,
            $medicationId,
            $instructions,
            $quantity
        );

        header('Location: index.php?action=viewPrescription');
        exit;
    }

    // View medication inventory
    private function viewInventory(): void
    {
        $inventory = $this->db->medicationInventory();

        include __DIR__ . '/templates/viewInventory.php';
    }

    // Add user
    private function addUser(): void
    {
        $message = '';
        $error = '';

        if (isset($_GET['created'])) {
            $message = 'User created successfully.';
        }

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $userName = trim(
                (string) ($_POST['user_name'] ?? '')
            );

            $contactInfo = trim(
                (string) ($_POST['contact_info'] ?? '')
            );

            $userType = trim(
                (string) ($_POST['user_type'] ?? '')
            );

            try {
                if ($userName === '' || $contactInfo === '') {
                    throw new InvalidArgumentException(
                        'Username and contact information are required.'
                    );
                }

                if (!in_array(
                    $userType,
                    ['patient', 'pharmacist'],
                    true
                )) {
                    throw new InvalidArgumentException(
                        'Invalid user type.'
                    );
                }

                $this->db->addUser(
                    $userName,
                    $contactInfo,
                    $userType
                );

                header(
                    'Location: index.php?action=addUser&created=1'
                );

                exit;

            } catch (InvalidArgumentException $exception) {
                $error = $exception->getMessage();
            }
        }

        include __DIR__ . '/templates/addUser.php';
    }

    // Patient prescription history
    private function patientHistory(): void
    {
        $history = [];
        $patientId = null;
        $searched = false;
        $error = '';

        if (isset($_GET['patient_id'])) {
            $patientId = filter_var(
                $_GET['patient_id'],
                FILTER_VALIDATE_INT
            );

            if ($patientId === false || $patientId < 1) {
                $error = 'Enter a valid patient ID.';
            } else {
                $history =
                    $this->db->getPatientPrescriptionHistory(
                        $patientId
                    );

                $searched = true;
            }
        }

        include __DIR__ . '/templates/patientHistory.php';
    }

    // Low stock medications
    private function lowStock(): void
    {
        $threshold = filter_var(
            $_GET['threshold'] ?? 10,
            FILTER_VALIDATE_INT
        );

        $lowStock = [];
        $error = '';

        if ($threshold === false || $threshold < 0) {
            $error = 'Threshold must be zero or greater.';
        } else {
            $lowStock =
                $this->db->getLowStockMedications($threshold);
        }

        include __DIR__ . '/templates/lowStock.php';
    }

    // Process sale using the stored procedure
    private function processSale(): void
    {
        $message = '';
        $error = '';

        if (isset($_GET['success'])) {
            $message = 'Sale processed successfully. Inventory updated.';
        }

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {

            $prescriptionId = filter_var(
                $_POST['prescription_id'] ?? null,
                FILTER_VALIDATE_INT
            );

            $quantitySold = filter_var(
                $_POST['quantity_sold'] ?? null,
                FILTER_VALIDATE_INT
            );

            try {
                if ($prescriptionId === false
                    || $prescriptionId < 1
                    || $quantitySold === false
                    || $quantitySold < 1) {

                    throw new InvalidArgumentException(
                        'Enter a valid prescription ID and quantity.'
                    );
                }

                $this->db->processSale(
                    $prescriptionId,
                    $quantitySold
                );

                header(
                    'Location: index.php?action=processSale&success=1'
                );

                exit;

            } catch (InvalidArgumentException $exception) {
                $error = $exception->getMessage();

            } catch (mysqli_sql_exception $exception) {

                if (stripos(
                    $exception->getMessage(),
                    'Insufficient stock'
                ) !== false) {

                    $error = 'Insufficient stock. Sale canceled.
                              No changes were made.';

                } elseif (stripos(
                    $exception->getMessage(),
                    'Prescription not found'
                ) !== false) {

                    $error = 'Prescription not found.';

                } else {
                    error_log($exception->getMessage());
                    $error = 'Unable to process the sale.';
                }
            }
        }

        include __DIR__ . '/templates/processSale.php';
    }
}

$portal = new PharmacyPortal();
$portal->handleRequest();