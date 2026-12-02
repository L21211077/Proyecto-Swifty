<?php

require_once '../../config/setup.php';
header('Content-Type: application/json; charset=utf-8');
if (!isLoggedIn()) {
    http_response_code(401);
    echo json_encode(['error' => ['message' => 'Autenticación requerida.']]);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    header('Allow: GET');
    echo json_encode(['error' => ['message' => 'Método no permitido.']]);
    exit;
}

$tipo = $_GET['tipo'] ?? '';
$valor = $_GET['valor'] ?? '';
if (!is_string($tipo) || !in_array($tipo, ['folio', 'fecha'], true) ||
    !is_string($valor) || strlen($valor) > 100) {
    http_response_code(422);
    echo json_encode(['error' => ['message' => 'Parámetros de búsqueda no válidos.']]);
    exit;
}
if ($tipo === 'fecha' && $valor !== '') {
    $date = DateTime::createFromFormat('!Y-m-d', $valor);
    if (!$date || $date->format('Y-m-d') !== $valor) {
        http_response_code(422);
        echo json_encode(['error' => ['message' => 'La fecha de búsqueda no es válida.']]);
        exit;
    }
}

try {
    $db = new Database();
    $conn = $db->connect();
    $sql = "
        SELECT
            i.id,
            i.invoice_number,
            i.invoice_date,
            i.created_at,
            s.total,
            s.client_type,
            CASE
                WHEN s.client_type = 'person' THEN CONCAT(c.last_name, ' ', c.first_name)
                WHEN s.client_type = 'company' THEN co.business_name
                ELSE 'Desconocido'
            END AS client_name
        FROM invoices i
        JOIN sales s ON i.sale_id = s.id
        LEFT JOIN clients c ON s.client_type = 'person' AND s.client_id = c.id
        LEFT JOIN companies co ON s.client_type = 'company' AND s.client_id = co.id
    ";

    if ($valor !== '') {
        $sql .= $tipo === 'folio'
            ? " WHERE i.invoice_number LIKE :value"
            : " WHERE i.invoice_date = :value";
    }

    $sql .= " ORDER BY i.invoice_date DESC";
    $stmt = $conn->prepare($sql);
    if ($valor !== '') {
        $searchValue = $tipo === 'folio' ? '%' . $valor . '%' : $valor;
        $stmt->bindValue(':value', $searchValue);
    }
    $stmt->execute();
    $results = $stmt->fetchAll(PDO::FETCH_ASSOC);
    $stmt->closeCursor();
    echo json_encode($results, JSON_INVALID_UTF8_SUBSTITUTE);
} catch (PDOException $e) {
    error_log('Invoice search failed: ' . $e->getMessage());
    http_response_code(500);
    echo json_encode(['error' => ['message' => 'No se pudo completar la búsqueda.']], JSON_INVALID_UTF8_SUBSTITUTE);
}