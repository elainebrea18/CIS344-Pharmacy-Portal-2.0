<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Low Stock | Pharmacy Portal 2.0</title>
</head>

<body>
    <header>
        <h1>Low Stock</h1>
        <nav><a href="index.php">Home</a> | <a href="index.php?action=addPrescription">Add Prescription</a> | <a
                href="index.php?action=viewPrescription">View Prescriptions</a> | <a
                href="index.php?action=viewInventory">Inventory</a></nav>
    </header>
    <main>
        <form method="get" action="index.php"><input type="hidden" name="action" value="lowStock">
            <label>Threshold <input type="number" name="threshold" min="0"
                value="<?= htmlspecialchars((string) $threshold) ?>" required></label><button
                type="submit">Show</button>
        </form>

        <?php if (!empty($error)): ?>
            <p style="color: red;">
                <?= htmlspecialchars($error) ?>
            </p>
        <?php elseif (empty($lowStock)): ?>
            <p>No low-stock medications found.</p>
        <?php else: ?>
            <h2>Low Stock Medications</h2>

            <table border="1" cellpadding="8">
                <thead>
                    <tr>
                        <th>Medication ID</th>
                        <th>Medication Name</th>
                        <th>Dosage</th>
                        <th>Manufacturer</th>
                        <th>Quantity Available</th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach ($lowStock as $row): ?>
                        <tr>
                            <td><?= htmlspecialchars((string) $row['medicationId']) ?></td>
                            <td><?= htmlspecialchars($row['medicationName']) ?></td>
                            <td><?= htmlspecialchars($row['dosage']) ?></td>
                            <td><?= htmlspecialchars($row['manufacturer']) ?></td>
                            <td><?= htmlspecialchars((string) $row['quantityAvailable']) ?></td>
                        </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        <?php endif; ?>
    </main>
</body>

</html>