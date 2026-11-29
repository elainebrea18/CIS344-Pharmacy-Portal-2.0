<<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Patient History | Pharmacy Portal 2.0</title>
</head>

<body>
    <header>
        <h1>Patient History</h1>
        <nav><a href="index.php">Home</a> | <a href="index.php?action=addPrescription">Add Prescription</a> | <a
                href="index.php?action=viewPrescription">View Prescriptions</a> | <a
                href="index.php?action=viewInventory">Inventory</a></nav>
    </header>
    <main>
        <form method="get" action="index.php"><input type="hidden" name="action" value="patientHistory">
            <label>Patient ID <input type="number" name="patient_id" min="1" required></label><button
                type="submit">Search</button>
        </form>

        <?php if (!empty($error)): ?>
            <p style="color: red;">
                <?= htmlspecialchars($error) ?>
            </p>
        <?php elseif ($searched): ?>
            <?php if (empty($history)): ?>
                <p>No prescriptions found for this patient.</p>
            <?php else: ?>
                <h2>Patient Prescription History</h2>

                <table border="1" cellpadding="8">
                    <thead>
                        <tr>
                            <th>Prescription ID</th>
                            <th>Patient Name</th>
                            <th>Medication</th>
                            <th>Dosage</th>
                            <th>Prescribed Date</th>
                            <th>Instructions</th>
                            <th>Quantity</th>
                            <th>Refill Count</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($history as $row): ?>
                            <tr>
                                <td><?= htmlspecialchars((string) $row['prescriptionId']) ?></td>
                                <td><?= htmlspecialchars($row['userName']) ?></td>
                                <td><?= htmlspecialchars($row['medicationName']) ?></td>
                                <td><?= htmlspecialchars($row['dosage']) ?></td>
                                <td><?= htmlspecialchars($row['prescribedDate']) ?></td>
                                <td><?= htmlspecialchars($row['dosageInstructions']) ?></td>
                                <td><?= htmlspecialchars((string) $row['quantity']) ?></td>
                                <td><?= htmlspecialchars((string) $row['refillCount']) ?></td>
                            </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            <?php endif; ?>
        <?php endif; ?>
    </main>
</body>

</html>