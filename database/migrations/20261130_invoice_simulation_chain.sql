ALTER TABLE invoices
    ADD COLUMN simulation_chain VARCHAR(255) NULL
    AFTER invoice_number;

UPDATE invoices
SET simulation_chain = CONCAT(
    '||SWIFT-DEMO|SIN-VALIDEZ-FISCAL|FOLIO=',
    invoice_number,
    '|TOKEN=',
    UPPER(REPLACE(UUID(), '-', '')),
    '||'
)
WHERE simulation_chain IS NULL;

ALTER TABLE invoices
    MODIFY simulation_chain VARCHAR(255) NOT NULL;
