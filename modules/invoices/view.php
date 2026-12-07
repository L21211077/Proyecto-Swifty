<?php
require_once '../../config/setup.php';
requireAuth();
require_once __DIR__ . '/simulation.php';

$invoiceId = filter_var($_GET['id'] ?? null, FILTER_VALIDATE_INT);
if (!$invoiceId || $invoiceId < 1) {
    redirect('/swift_invoice/modules/invoices/');
}

$page_title = "Detalles de Factura - Swift Invoice";

$db = new Database();
$conn = $db->connect();

// 1. Obtener la factura con su venta asociada
$stmt = $conn->prepare("
    SELECT i.*, s.sale_date, s.subtotal, s.tax_percentage, s.tax_amount, s.total, s.payment_method,
           s.client_type, s.client_id,
           co.business_name AS company_name, co.rfc AS company_rfc, co.fiscal_address AS company_address, co.logo_path
    FROM invoices i
    JOIN sales s ON i.sale_id = s.id
    LEFT JOIN companies co ON co.id = 1 -- Ajusta si tienes más de una empresa emisora
    WHERE i.id = :id
    LIMIT 1
");
$stmt->execute([':id' => $invoiceId]);
$invoice = $stmt->fetch(PDO::FETCH_ASSOC);
if (!$invoice) {
    redirect('/swift_invoice/modules/invoices/');
}

// 2. Obtener el cliente o empresa receptor
$receptor = [];
if ($invoice['client_type'] === 'person') {
    $stmt = $conn->prepare("
        SELECT CONCAT_WS(' ', c.last_name, c.first_name, c.mother_last_name) AS name,
               c.rfc, c.address, tr.name AS tax_regime_name
        FROM clients c
        LEFT JOIN tax_regimes tr ON tr.id = c.tax_regime_id
        WHERE c.id = :id
    ");
    $stmt->bindParam(':id', $invoice['client_id']);
    $stmt->execute();
    $receptor = $stmt->fetch(PDO::FETCH_ASSOC);
} elseif ($invoice['client_type'] === 'company') {
    $stmt = $conn->prepare("
        SELECT CONCAT_WS(' ', c.business_name, bt.name) AS name,
               c.rfc, c.fiscal_address AS address, tr.name AS tax_regime_name
        FROM companies c
        LEFT JOIN business_types bt ON bt.id = c.business_type_id
        LEFT JOIN tax_regimes tr ON tr.id = c.tax_regime_id
        WHERE c.id = :id
    ");
    $stmt->bindParam(':id', $invoice['client_id']);
    $stmt->execute();
    $receptor = $stmt->fetch(PDO::FETCH_ASSOC);
}

// 3. Detalles de la venta
$stmt = $conn->prepare("
    SELECT sd.*, p.name AS product_name
    FROM sale_details sd
    JOIN products p ON sd.product_id = p.id
    WHERE sd.sale_id = :sale_id
");
$stmt->bindParam(':sale_id', $invoice['sale_id']);
$stmt->execute();
$sale_details = $stmt->fetchAll(PDO::FETCH_ASSOC);
$simulationQrData = base64_encode(
    generateInvoiceSimulationQrPng($invoice['invoice_number'], $invoice['simulation_chain'])
);
require_once '../../includes/header.php';
?>

<div class="card invoice-detail-card">
    <div class="card-header d-flex justify-content-between align-items-center">
        <h2 class="card-title">Factura #<?= htmlspecialchars($invoice['invoice_number']); ?></h2>
    </div>
    <div class="card-body">
        <div class="invoice-container">
            <!-- Encabezado -->
            <div class="invoice-header d-flex justify-content-between align-items-center mb-4">
                <div>
                    <?php if (!empty($invoice['logo_path'])): ?>
                        <img src="/swift_invoice/<?= htmlspecialchars($invoice['logo_path']); ?>" alt="Logo" class="logo-img" style="max-height: 70px;">
                    <?php endif; ?>
                </div>
                <div>
                    <h3 class="mb-1">Factura</h3>
                    <p><strong>Número:</strong> <?= htmlspecialchars($invoice['invoice_number']); ?></p>
                    <p><strong>Fecha:</strong> <?= htmlspecialchars($invoice['invoice_date']); ?></p>
                </div>
            </div>
            <!-- Emisor y Receptor -->
            <div class="row mb-4">
                <div class="col-md-6">
                    <h4>Emisor</h4>
                    <p><strong><?= htmlspecialchars($invoice['company_name'] ?? 'Emisor no registrado', ENT_QUOTES, 'UTF-8'); ?></strong></p>
                    <p><strong>RFC:</strong> <?= htmlspecialchars($invoice['company_rfc'] ?? 'No registrado', ENT_QUOTES, 'UTF-8'); ?></p>
                    <p><?= nl2br(htmlspecialchars($invoice['company_address'] ?? 'No registrada', ENT_QUOTES, 'UTF-8')); ?></p>
                </div>
                <div class="col-md-6">
                    <h4>Receptor</h4>
                    <p><strong><?= htmlspecialchars($receptor['name'] ?? ''); ?></strong></p>
                    <p><strong>Tipo de persona:</strong> <?= $invoice['client_type'] === 'company' ? 'Persona moral' : 'Persona física'; ?></p>
                    <p><strong>RFC:</strong> <?= htmlspecialchars($receptor['rfc'] ?? 'N/A'); ?></p>
                    <p><strong>Régimen fiscal:</strong> <?= htmlspecialchars($receptor['tax_regime_name'] ?? 'No registrado'); ?></p>
                    <p><?= nl2br(htmlspecialchars($receptor['address'] ?? 'N/A')); ?></p>
                </div>
            </div>
            <!-- Detalles -->
            <div>
                <h4>Conceptos</h4>
                <div class="table-responsive invoice-detail-table-wrapper">
                <table class="table table-bordered invoice-detail-table">
                    <thead>
                        <tr>
                            <th>Cantidad</th>
                            <th>Descripción</th>
                            <th>Precio Unitario</th>
                            <th>Importe</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($sale_details as $detail): ?>
                            <tr>
                                <td><?= $detail['quantity']; ?></td>
                                <td><?= htmlspecialchars($detail['product_name']); ?></td>
                                <td>$<?= number_format($detail['unit_price'], 2); ?></td>
                                <td>$<?= number_format($detail['subtotal'], 2); ?></td>
                            </tr>
                        <?php endforeach; ?>
                    </tbody>
                    <tfoot>
                        <tr>
                            <td colspan="3" class="text-end"><strong>Subtotal:</strong></td>
                            <td>$<?= number_format($invoice['subtotal'], 2); ?></td>
                        </tr>
                        <tr>
                            <td colspan="3" class="text-end">
                                <strong>IVA (<?= $invoice['tax_percentage']; ?>%):</strong>
                            </td>
                            <td>$<?= number_format($invoice['tax_amount'], 2); ?></td>
                        </tr>
                        <tr>
                            <td colspan="3" class="text-end"><strong>Total:</strong></td>
                            <td>$<?= number_format($invoice['total'], 2); ?></td>
                        </tr>
                    </tfoot>
                </table>
                </div>
            </div>
            <!-- Notas y datos de prueba -->
            <div class="mt-4 row">
                <div class="col-md-8">
                    <h5>Notas</h5>
                    <p>Esta factura es una simulación. No válida para efectos fiscales.</p>
                    <p>Método de pago: <?= $invoice['payment_method'] === 'digital_transfer' ? 'Transferencia digital' : 'Efectivo'; ?></p>
                    <p>Forma de pago: Pago en una sola exhibición</p>
                </div>
                <div class="col-md-4">
                    <div class="border rounded text-center p-3 bg-light">
                        <h6>QR de prueba</h6>
                        <img
                            src="data:image/png;base64,<?= htmlspecialchars($simulationQrData, ENT_QUOTES, 'UTF-8'); ?>"
                            alt="QR ficticio de demostración, sin validez fiscal"
                            width="150"
                            height="150"
                        >
                        <small class="d-block text-warning mt-2">Simulación; no valida ante el SAT.</small>
                    </div>
                </div>
            </div>
            <div class="border rounded bg-light p-3 mt-3">
                <h6>Cadena digital simulada</h6>
                <code class="text-break"><?= htmlspecialchars($invoice['simulation_chain'], ENT_QUOTES, 'UTF-8'); ?></code>
                <small class="d-block text-muted mt-2">Dato aleatorio de demostración. No se usó CSD ni e.firma.</small>
            </div>
        </div>
    </div>
</div>

<?php require_once '../../includes/footer.php'; ?>
