<?php
require_once '../../config/setup.php';

function getClients($conn) {
    $stmt = $conn->query("SELECT id, CONCAT(last_name, ' ', first_name) AS name FROM clients ORDER BY last_name");
    return $stmt->fetchAll(PDO::FETCH_ASSOC);
}

function getCompanies($conn) {
    $stmt = $conn->query("SELECT id, business_name AS name FROM companies ORDER BY business_name");
    return $stmt->fetchAll(PDO::FETCH_ASSOC);
}

function getProducts($conn) {
    $stmt = $conn->query("SELECT id, name, price FROM products ORDER BY name");
    return $stmt->fetchAll(PDO::FETCH_ASSOC);
}

function calculateSaleTotals($products) {
    $subtotal = 0.0;
    $tax_amount = 0.0;

    foreach ($products as $product) {
        $lineSubtotal = round((float) $product['quantity'] * (float) $product['price'], 2);
        $lineTaxRate = (float) ($product['tax_rate'] ?? 0);
        $lineTax = round($lineSubtotal * ($lineTaxRate / 100), 2);
        $subtotal = round($subtotal + $lineSubtotal, 2);
        $tax_amount = round($tax_amount + $lineTax, 2);
    }

    $tax_percentage = $subtotal > 0 ? round(($tax_amount / $subtotal) * 100, 2) : 0;
    $total = round($subtotal + $tax_amount, 2);

    return [
        'subtotal' => $subtotal,
        'tax_percentage' => $tax_percentage,
        'tax_amount' => $tax_amount,
        'total' => $total
    ];
}
?>
