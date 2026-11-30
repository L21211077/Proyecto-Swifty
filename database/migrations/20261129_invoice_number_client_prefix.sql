UPDATE invoices AS i
INNER JOIN sales AS s ON s.id = i.sale_id
SET i.invoice_number = CONCAT(
    CASE WHEN s.client_type = 'company' THEN 'M' ELSE 'F' END,
    CASE
        WHEN LEFT(i.invoice_number, 1) IN ('F', 'M') THEN SUBSTRING(i.invoice_number, 2)
        ELSE i.invoice_number
    END
)
WHERE (s.client_type = 'company' AND LEFT(i.invoice_number, 1) <> 'M')
   OR (s.client_type = 'person' AND LEFT(i.invoice_number, 1) <> 'F');
