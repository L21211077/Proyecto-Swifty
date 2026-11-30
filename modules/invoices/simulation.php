<?php
require_once __DIR__ . '/../../vendor/autoload.php';

function createInvoiceSimulationChain(string $invoiceNumber): string
{
    return '||SWIFT-DEMO|SIN-VALIDEZ-FISCAL|FOLIO=' . $invoiceNumber
        . '|TOKEN=' . strtoupper(bin2hex(random_bytes(32))) . '||';
}

function getInvoiceSimulationQrPayload(string $invoiceNumber, string $simulationChain): string
{
    return 'SWIFT_INVOICE_DEMO|NO_FISCAL_VALIDITY|FOLIO=' . $invoiceNumber
        . '|CHAIN=' . $simulationChain;
}

function generateInvoiceSimulationQrPng(string $invoiceNumber, string $simulationChain): string
{
    $result = (new \Endroid\QrCode\Builder\Builder(
        data: getInvoiceSimulationQrPayload($invoiceNumber, $simulationChain),
        size: 220,
        margin: 8
    ))->build();

    return $result->getString();
}
