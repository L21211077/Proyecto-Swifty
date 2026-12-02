<?php
require_once '../../config/setup.php';
requireAuth();
require_once '../../vendor/autoload.php';
require_once __DIR__ . '/simulation.php';

// Quita acentos y pone mayúsculas
function sin_acentos_mayus($str) {
    $str = mb_strtoupper($str, 'UTF-8');
    $unwanted = ['Á'=>'A','É'=>'E','Í'=>'I','Ó'=>'O','Ú'=>'U','Ñ'=>'N','Ü'=>'U',
                 'á'=>'A','é'=>'E','í'=>'I','ó'=>'O','ú'=>'U','ñ'=>'N','ü'=>'U'];
    return strtr($str, $unwanted);
}

$invoiceId = filter_var($_GET['id'] ?? null, FILTER_VALIDATE_INT);
$format = $_GET['format'] ?? '';
if (!$invoiceId || $invoiceId < 1 || !is_string($format) ||
    !in_array(strtolower($format), ['pdf', 'xlsx', 'xml'], true)) {
    http_response_code(400);
    exit('Parámetros no válidos.');
}

$invoice_id = $invoiceId;
$format = strtolower($format);

$db = new Database();
$conn = $db->connect();

$stmt = $conn->prepare("
    SELECT 
        i.*, 
        s.total, s.sale_date, s.tax_percentage, s.tax_amount, s.subtotal, s.client_type, s.payment_method,
        CASE
            WHEN s.client_type = 'person' THEN CONCAT_WS(
                ' ',
                NULLIF(c.last_name, ''),
                NULLIF(c.first_name, ''),
                NULLIF(c.mother_last_name, '')
            )
            WHEN s.client_type = 'company' THEN CONCAT_WS(
                ' ',
                NULLIF(co.business_name, ''),
                NULLIF(bt.name, '')
            )
            ELSE ''
        END AS client_name,
        CASE
            WHEN s.client_type = 'person' THEN person_regime.name
            WHEN s.client_type = 'company' THEN company_regime.name
            ELSE NULL
        END AS tax_regime_name,
        CASE WHEN s.client_type = 'person' THEN c.rfc ELSE co.rfc END AS rfc,
        CASE WHEN s.client_type = 'person' THEN c.phone ELSE co.phone END AS phone,
        CASE WHEN s.client_type = 'person' THEN c.email ELSE co.email END AS email,
        CASE WHEN s.client_type = 'person' THEN c.address ELSE co.fiscal_address END AS address
    FROM invoices i
    JOIN sales s ON i.sale_id = s.id
    LEFT JOIN clients c ON s.client_type = 'person' AND s.client_id = c.id
    LEFT JOIN companies co ON s.client_type = 'company' AND s.client_id = co.id
    LEFT JOIN business_types bt ON s.client_type = 'company' AND co.business_type_id = bt.id
    LEFT JOIN tax_regimes person_regime ON s.client_type = 'person' AND c.tax_regime_id = person_regime.id
    LEFT JOIN tax_regimes company_regime ON s.client_type = 'company' AND co.tax_regime_id = company_regime.id
    WHERE i.id = ?
");
$stmt->execute([$invoice_id]);
$invoice = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$invoice) die("FACTURA NO ENCONTRADA.");

$stmt = $conn->prepare("
    SELECT p.name, sd.quantity, sd.unit_price, sd.tax_rate, sd.subtotal
    FROM sale_details sd
    JOIN products p ON sd.product_id = p.id
    WHERE sd.sale_id = ?
");
$stmt->execute([$invoice['sale_id']]);
$detalles = $stmt->fetchAll(PDO::FETCH_ASSOC);

// === PDF ===
if ($format === 'pdf') {
    $fpdfPath = __DIR__ . '/../../vendor/setasign/fpdf/fpdf.php';
    if (is_file($fpdfPath)) {
        require_once $fpdfPath;
    } else {
        throw new RuntimeException('FPDF no está instalado correctamente.');
    }

    $pdf = new FPDF();
    $pdf->AddPage();

    // -- ESTILOS --
    $color_primary = [13,110,253];
    $color_card_bg = [248,249,250];
    $color_table_head = [55,65,81];     // gris tabla
    $color_table_alt = [229,231,235];   // gris alternado
    $color_table_row = [255,255,255];   // blanco fila normal

    $drawPageFrame = function () use ($pdf) {
        $pdf->SetDrawColor(203,213,225);
        $pdf->SetLineWidth(0.45);
        $pdf->Rect(8,6,194,285);
        $pdf->SetLineWidth(0.2);
    };
    $drawPageFrame();

    // Cabecera con el mismo logo e información que la vista imprimible de ventas.
    $logoPath = __DIR__ . '/../../assets/img/logo.png';
    $pdf->Image($logoPath, 10, 7, 48);
    $pdf->SetFont('Arial','B',9);
    $pdf->SetTextColor(120,120,120);
    $pdf->SetXY(10,41);
    $pdf->Cell(70,6,iconv('UTF-8','ISO-8859-1//TRANSLIT','Sistema de Facturación'),0,0,'L');
    $pdf->SetFont('Arial','B',10);

    $pdf->SetXY(105,12);
    $pdf->SetFont('Arial','B',15);
    $pdf->SetTextColor(34,34,34);
    $pdf->Cell(95,9,'VENTA #'.$invoice['sale_id'],0,1,'R');
    $pdf->SetXY(105,23);
    $pdf->SetFont('Arial','B',10);
    $pdf->SetTextColor(...$color_primary);
    $pdf->Cell(95,7,'FACTURA '.$invoice['invoice_number'],0,1,'R');
    $pdf->SetXY(105,31);
    $pdf->SetFont('Arial','',10);
    $pdf->SetTextColor(90,90,90);
    $pdf->Cell(95,7,'Fecha: '.$invoice['sale_date'],0,1,'R');

    $pdf->SetDrawColor(225,229,234);
    $pdf->SetLineWidth(0.5);
    $pdf->Line(10,51,200,51);

    $pdf->SetXY(10,55);
    $pdf->SetFont('Arial','B',12);
    $pdf->SetTextColor(...$color_primary);
    $pdf->Cell(190,7,'INFORMACION DEL CLIENTE',0,1,'L');

    // Ficha del cliente con el mismo orden y fondo claro de la vista imprimible.
    $pdf->SetFillColor(...$color_card_bg);
    $pdf->SetDrawColor(221,226,232);
    $pdf->Rect(10,64,190,51,'DF');

    $drawClientField = function ($x, $y, $label, $value, $labelWidth, $valueWidth) use ($pdf) {
        $pdf->SetXY($x,$y);
        $pdf->SetFont('Arial','B',9);
        $pdf->SetTextColor(70,70,70);
        $pdf->Cell($labelWidth,6,$label,0,0,'L');

        $value = sin_acentos_mayus($value);
        $fontSize = 9;
        $pdf->SetFont('Arial','',$fontSize);
        while ($pdf->GetStringWidth($value) > $valueWidth - 1 && $fontSize > 7) {
            $fontSize -= 0.5;
            $pdf->SetFont('Arial','',$fontSize);
        }
        $pdf->SetTextColor(60,60,60);
        $pdf->Cell($valueWidth,7,$value,0,0,'L');
    };

    $clientNameLabel = $invoice['client_type'] === 'company' ? 'DENOMINACION SOCIAL:' : 'NOMBRE:';
    $clientNameLabelWidth = $invoice['client_type'] === 'company' ? 42 : 22;
    $drawClientField(15,67,$clientNameLabel, $invoice['client_name'] ?: 'N/A', $clientNameLabelWidth, 180 - $clientNameLabelWidth);
    $drawClientField(15,74,'RFC:', $invoice['rfc'] ?: 'N/A', 13,62);
    $drawClientField(105,74,'TIPO:', $invoice['client_type'] === 'company' ? 'PERSONA MORAL' : 'PERSONA FISICA', 16,75);
    $drawClientField(15,81,'REGIMEN FISCAL:', $invoice['tax_regime_name'] ?: 'NO REGISTRADO', 30,155);
    $drawClientField(15,88,'TELEFONO:', $invoice['phone'] ?: 'N/A', 22,53);
    $drawClientField(105,88,'METODO DE PAGO:', $invoice['payment_method'] === 'digital_transfer' ? 'TRANSFERENCIA DIGITAL' : 'EFECTIVO', 32,63);
    $drawClientField(15,95,'EMAIL:', $invoice['email'] ?: 'N/A', 16,164);

    $pdf->SetXY(15,102);
    $pdf->SetFont('Arial','B',9);
    $pdf->SetTextColor(70,70,70);
    $pdf->Cell(22,5,'DIRECCION:',0,0,'L');
    $pdf->SetFont('Arial','',9);
    $pdf->SetTextColor(60,60,60);
    $pdf->SetXY(37,102);
    $pdf->MultiCell(158,4.5,sin_acentos_mayus($invoice['address'] ?: 'N/A'),0,'L');

    // --- TABLA DE PRODUCTOS ---
    $tableHeaderHeight = 8;
    $tableRowHeight = 7.2;
    $totalsReserve = 65;
    $pageContentBottom = $pdf->GetPageHeight() - 24;
    $drawTableHeader = function ($y) use ($pdf, $color_table_head, $tableHeaderHeight) {
        $pdf->SetXY(10, $y);
        $pdf->SetFont('Arial','B',10);
        $pdf->SetFillColor(...$color_table_head);
        $pdf->SetTextColor(255,255,255);
        $pdf->Cell(70,$tableHeaderHeight,'PRODUCTO',1,0,'C',true);
        $pdf->Cell(25,$tableHeaderHeight,'CANT.',1,0,'C',true);
        $pdf->Cell(35,$tableHeaderHeight,'P. UNIT.',1,0,'C',true);
        $pdf->Cell(20,$tableHeaderHeight,'IVA',1,0,'C',true);
        $pdf->Cell(40,$tableHeaderHeight,'SUBTOTAL',1,1,'C',true);
    };

    $tableY = max(115, $pdf->GetY() + 6);
    $drawTableHeader($tableY);

    // Tabla con filas alternadas
    $pdf->SetFont('Arial','',9);
    $i = 0;
    foreach ($detalles as $d) {
        if ($pdf->GetY() + $tableRowHeight + $totalsReserve > $pageContentBottom) {
            $pdf->AddPage();
            $drawPageFrame();
            $pdf->SetXY(10,12);
            $pdf->SetFont('Arial','B',10);
            $pdf->SetTextColor(...$color_primary);
            $pdf->Cell(190,7,'FACTURA '.$invoice['invoice_number'].' - CONTINUACION',0,1,'L');
            $pdf->SetDrawColor(225,229,234);
            $pdf->Line(10,21,200,21);
            $drawTableHeader(25);
            $pdf->SetFont('Arial','',9);
        }

        if ($i % 2 == 0) {
            $pdf->SetFillColor(...$color_table_alt);
        } else {
            $pdf->SetFillColor(...$color_table_row);
        }
        $pdf->SetTextColor(45,45,45);
        $pdf->Cell(70,$tableRowHeight,sin_acentos_mayus($d['name']),1,0,'L',true);
        $pdf->Cell(25,$tableRowHeight,$d['quantity'],1,0,'C',true);
        $pdf->Cell(35,$tableRowHeight,'$'.number_format($d['unit_price'],2),1,0,'R',true);
        $pdf->Cell(20,$tableRowHeight,number_format($d['tax_rate'],2).'%',1,0,'C',true);
        $pdf->Cell(40,$tableRowHeight,'$'.number_format($d['subtotal'],2),1,1,'R',true);
        $i++;
    }

    // --- TOTALES (bloques tipo resumen de web) ---
    $totY = $pdf->GetY() + 3;
    $pdf->SetXY(95, $totY);
    $pdf->SetFont('Arial','B',9); $pdf->SetTextColor(120,120,120);
    $pdf->Cell(65,7,'SUBTOTAL:',0,0,'R');
    $pdf->SetFont('Arial','',9); $pdf->SetTextColor(30,58,138);
    $pdf->Cell(40,7,'$'.number_format($invoice['subtotal'],2),0,1,'R');

    $pdf->SetXY(95, $pdf->GetY());
    $pdf->SetFont('Arial','B',9); $pdf->SetTextColor(120,120,120);
    $pdf->Cell(65,7,'IVA ('.number_format($invoice['tax_percentage'],2).'%)',0,0,'R');
    $pdf->SetFont('Arial','',9); $pdf->SetTextColor(46,112,232);
    $pdf->Cell(40,7,'$'.number_format($invoice['tax_amount'],2),0,1,'R');

    $pdf->SetXY(95, $pdf->GetY());
    $pdf->SetFont('Arial','B',10); $pdf->SetTextColor(30,58,138);
    $pdf->Cell(65,7,'TOTAL:',0,0,'R');
    $pdf->SetFont('Arial','B',10); $pdf->SetTextColor(22,163,74);
    $pdf->Cell(40,7,'$'.number_format($invoice['total'],2),0,1,'R');

    $simulationPanelY = $pdf->GetPageHeight() - 62;
    $pdf->SetFillColor(248,249,250);
    $pdf->SetDrawColor(221,226,232);
    $pdf->Rect(10, $simulationPanelY, 190, 35, 'DF');
    $qrTempPath = tempnam(sys_get_temp_dir(), 'swift_invoice_qr_');
    if ($qrTempPath === false) {
        throw new RuntimeException('No se pudo crear el archivo temporal para el QR de prueba.');
    }
    try {
        $qrBytes = generateInvoiceSimulationQrPng($invoice['invoice_number'], $invoice['simulation_chain']);
        if (file_put_contents($qrTempPath, $qrBytes) !== strlen($qrBytes)) {
            throw new RuntimeException('No se pudo guardar el QR de prueba.');
        }
        $pdf->Image($qrTempPath, 14, $simulationPanelY + 4, 27, 27, 'PNG');
    } finally {
        if (is_file($qrTempPath)) {
            unlink($qrTempPath);
        }
    }
    $pdf->SetXY(45, $simulationPanelY + 2);
    $pdf->SetFont('Arial', 'B', 7);
    $pdf->SetTextColor(180, 83, 9);
    $pdf->Cell(150, 4, 'QR Y CADENA DE PRUEBA - SIN VALIDEZ FISCAL', 0, 1, 'L');
    $pdf->SetXY(45, $simulationPanelY + 7);
    $pdf->SetFont('Arial', 'B', 7);
    $pdf->SetTextColor(70, 70, 70);
    $pdf->Cell(150, 4, 'CADENA DIGITAL SIMULADA:', 0, 1, 'L');
    $pdf->SetXY(45, $simulationPanelY + 11);
    $pdf->SetFont('Arial', '', 6);
    $pdf->SetTextColor(60, 60, 60);
    $pdf->MultiCell(150, 3.5, sin_acentos_mayus($invoice['simulation_chain']), 0, 'L');
    $pdf->SetXY(45, $simulationPanelY + 26);
    $pdf->SetFont('Arial', 'I', 7);
    $pdf->SetTextColor(120, 120, 120);
    $pdf->Cell(145, 4, 'No utiliza CSD ni permite validar esta factura ante el SAT.', 0, 0, 'L');

    // --- Pie de página ---
    $pdf->SetAutoPageBreak(false);
    $pdf->SetY(-22);
    $pdf->SetDrawColor(220,220,220);
    $pdf->Line(10, $pdf->GetY(), 200, $pdf->GetY());
    $pdf->SetFont('Arial','I',10); // Footer pequeño, cambia a 12 si lo prefieres
    $pdf->SetTextColor(160,160,160);
    $pdf->Cell(0,9,utf8_decode('Gracias por su preferencia. Generado con Swift Invoice.'),0,1,'C');

    $pdf->Output('D', 'factura_'.$invoice['invoice_number'].'.pdf');
    exit;
}

// === EXCEL (.xlsx) ===
if ($format === 'xlsx') {
    $spreadsheet = new \PhpOffice\PhpSpreadsheet\Spreadsheet();
    $sheet = $spreadsheet->getActiveSheet();
    $sheet->setCellValue('A1', 'FACTURA');
    $sheet->setCellValue('B1', sin_acentos_mayus($invoice['invoice_number']));
    $sheet->setCellValue('A2', 'CLIENTE');
    $sheet->setCellValue('B2', sin_acentos_mayus($invoice['client_name']));
    $sheet->setCellValue('A3', 'RFC');
    $sheet->setCellValue('B3', sin_acentos_mayus($invoice['rfc']));
    $sheet->setCellValue('A4', 'DIRECCION');
    $sheet->setCellValue('B4', sin_acentos_mayus($invoice['address']));
    $sheet->setCellValue('A5', 'TELEFONO');
    $sheet->setCellValue('B5', sin_acentos_mayus($invoice['phone']));
    $sheet->setCellValue('A6', 'CORREO');
    $sheet->setCellValue('B6', sin_acentos_mayus($invoice['email']));
    $sheet->setCellValue('A7', 'FECHA');
    $sheet->setCellValue('B7', sin_acentos_mayus($invoice['sale_date']));
    $sheet->setCellValue('A8', 'TOTAL');
    $sheet->setCellValue('B8', $invoice['total']);
    $sheet->setCellValue('A9', 'CADENA DIGITAL SIMULADA - NO FISCAL');
    $sheet->setCellValue('B9', $invoice['simulation_chain']);
    $sheet->setCellValue('C9', getInvoiceSimulationQrPayload($invoice['invoice_number'], $invoice['simulation_chain']));
    $sheet->setCellValue('A10', 'TIPO DE PERSONA');
    $sheet->setCellValue('B10', $invoice['client_type'] === 'company' ? 'PERSONA MORAL' : 'PERSONA FISICA');
    $sheet->setCellValue('C10', 'REGIMEN FISCAL');
    $sheet->setCellValue('D10', sin_acentos_mayus($invoice['tax_regime_name'] ?: 'NO REGISTRADO'));
    // Tabla de productos
    $row = 12;
    $sheet->setCellValue('A'.$row, 'PRODUCTO');
    $sheet->setCellValue('B'.$row, 'CANTIDAD');
    $sheet->setCellValue('C'.$row, 'PRECIO UNITARIO');
    $sheet->setCellValue('D'.$row, 'IVA');
    $sheet->setCellValue('E'.$row, 'SUBTOTAL');
    $row++;
    foreach ($detalles as $d) {
        $sheet->setCellValue('A'.$row, sin_acentos_mayus($d['name']));
        $sheet->setCellValue('B'.$row, $d['quantity']);
        $sheet->setCellValue('C'.$row, $d['unit_price']);
        $sheet->setCellValue('D'.$row, $d['tax_rate']);
        $sheet->setCellValue('E'.$row, $d['subtotal']);
        $row++;
    }
    $sheet->setCellValue('D'.($row+1), 'SUBTOTAL');
    $sheet->setCellValue('E'.($row+1), $invoice['subtotal']);
    $sheet->setCellValue('D'.($row+2), 'IVA ('.$invoice['tax_percentage'].'%)');
    $sheet->setCellValue('E'.($row+2), $invoice['tax_amount']);
    $sheet->setCellValue('D'.($row+3), 'TOTAL');
    $sheet->setCellValue('E'.($row+3), $invoice['total']);

    header('Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    header('Content-Disposition: attachment;filename="factura_'.$invoice['invoice_number'].'.xlsx"');
    header('Cache-Control: max-age=0');
    $writer = new \PhpOffice\PhpSpreadsheet\Writer\Xlsx($spreadsheet);
    $writer->save('php://output');
    exit;
}

// === XML ===
if ($format === 'xml') {
    $xml = '<?xml version="1.0" encoding="UTF-8"?>';
    $xml .= '<factura>';
    $xml .= '<folio>' . sin_acentos_mayus($invoice['invoice_number']) . '</folio>';
    $xml .= '<cliente>' . sin_acentos_mayus($invoice['client_name']) . '</cliente>';
    $xml .= '<rfc>' . sin_acentos_mayus($invoice['rfc']) . '</rfc>';
    $xml .= '<direccion>' . sin_acentos_mayus($invoice['address']) . '</direccion>';
    $xml .= '<telefono>' . sin_acentos_mayus($invoice['phone']) . '</telefono>';
    $xml .= '<correo>' . sin_acentos_mayus($invoice['email']) . '</correo>';
    $xml .= '<fecha>' . sin_acentos_mayus($invoice['sale_date']) . '</fecha>';
    $xml .= '<total>' . number_format($invoice['total'],2) . '</total>';
    $xml .= '<tipo_persona>' . ($invoice['client_type'] === 'company' ? 'PERSONA MORAL' : 'PERSONA FISICA') . '</tipo_persona>';
    $xml .= '<denominacion_social>' . ($invoice['client_type'] === 'company' ? sin_acentos_mayus($invoice['client_name']) : '') . '</denominacion_social>';
    $xml .= '<regimen_fiscal>' . sin_acentos_mayus($invoice['tax_regime_name'] ?: 'NO REGISTRADO') . '</regimen_fiscal>';
    $xml .= '<simulacion_no_fiscal>true</simulacion_no_fiscal>';
    $xml .= '<cadena_digital_simulada>' . $invoice['simulation_chain'] . '</cadena_digital_simulada>';
    $xml .= '<qr_payload_simulado>' . getInvoiceSimulationQrPayload($invoice['invoice_number'], $invoice['simulation_chain']) . '</qr_payload_simulado>';
    $xml .= '<productos>';
    foreach ($detalles as $d) {
        $xml .= '<producto>';
        $xml .= '<nombre>' . sin_acentos_mayus($d['name']) . '</nombre>';
        $xml .= '<cantidad>' . $d['quantity'] . '</cantidad>';
        $xml .= '<precio_unitario>' . number_format($d['unit_price'],2) . '</precio_unitario>';
        $xml .= '<iva>' . number_format($d['tax_rate'],2) . '</iva>';
        $xml .= '<subtotal>' . number_format($d['subtotal'],2) . '</subtotal>';
        $xml .= '</producto>';
    }
    $xml .= '</productos>';
    $xml .= '</factura>';
    header('Content-Type: application/xml');
    header('Content-Disposition: attachment; filename="factura_'.$invoice['invoice_number'].'.xml"');
    echo $xml;
    exit;
}

die("FORMATO NO SOPORTADO.");
?>
