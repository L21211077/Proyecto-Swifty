ALTER TABLE sales
    ADD COLUMN payment_method ENUM('cash', 'digital_transfer') NOT NULL DEFAULT 'cash'
    AFTER client_type;
