

-- 1. CUSTOMER DETAILS
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE,
    email VARCHAR(120) UNIQUE,
    connection_date DATE NOT NULL,
    customer_type ENUM('RESIDENTIAL', 'COMMERCIAL', 'INDUSTRIAL')
        NOT NULL DEFAULT 'RESIDENTIAL',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. TARIFF PLANS
CREATE TABLE tariff_plans (
    tariff_id INT AUTO_INCREMENT PRIMARY KEY,
    plan_name VARCHAR(80) NOT NULL UNIQUE,
    customer_type ENUM('RESIDENTIAL', 'COMMERCIAL', 'INDUSTRIAL') NOT NULL,
    rate_per_unit DECIMAL(10,2) NOT NULL,
    fixed_charge DECIMAL(10,2) NOT NULL DEFAULT 0,
    CHECK (rate_per_unit >= 0),
    CHECK (fixed_charge >= 0)
);

-- 3. ELECTRICITY METERS
CREATE TABLE meters (
    meter_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    tariff_id INT NOT NULL,
    meter_number VARCHAR(40) NOT NULL UNIQUE,
    installation_date DATE NOT NULL,
    meter_status ENUM('ACTIVE', 'INACTIVE', 'FAULTY')
        NOT NULL DEFAULT 'ACTIVE',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (tariff_id) REFERENCES tariff_plans(tariff_id)
);

-- 4. MONTHLY METER READINGS
CREATE TABLE meter_readings (
    reading_id INT AUTO_INCREMENT PRIMARY KEY,
    meter_id INT NOT NULL,
    reading_month DATE NOT NULL COMMENT 'Use the first day of the billing month',
    previous_reading DECIMAL(12,2) NOT NULL,
    current_reading DECIMAL(12,2) NOT NULL,
    units_consumed DECIMAL(12,2)
        GENERATED ALWAYS AS (current_reading - previous_reading) STORED,
    reading_date DATE NOT NULL,
    FOREIGN KEY (meter_id) REFERENCES meters(meter_id),
    UNIQUE (meter_id, reading_month),
    CHECK (previous_reading >= 0),
    CHECK (current_reading >= previous_reading)
);

-- 5. MONTHLY BILLS
CREATE TABLE bills (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    reading_id INT NOT NULL UNIQUE,
    bill_date DATE NOT NULL,
    due_date DATE NOT NULL,
    units_consumed DECIMAL(12,2) NOT NULL,
    rate_per_unit DECIMAL(10,2) NOT NULL,
    fixed_charge DECIMAL(10,2) NOT NULL DEFAULT 0,
    energy_charge DECIMAL(12,2) NOT NULL,
    total_amount DECIMAL(12,2) NOT NULL,
    amount_paid DECIMAL(12,2) NOT NULL DEFAULT 0,
    payment_status ENUM('UNPAID', 'PARTIALLY_PAID', 'PAID')
        NOT NULL DEFAULT 'UNPAID',
    FOREIGN KEY (reading_id) REFERENCES meter_readings(reading_id),
    CHECK (due_date >= bill_date),
    CHECK (units_consumed >= 0),
    CHECK (total_amount >= 0),
        CHECK (amount_paid >= 0 AND amount_paid <= total_amount)
);

SELECT 'Electricity billing tables created successfully' AS result;
