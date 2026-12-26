# Electricity Billing System — ER Model

Entity-Relationship diagram generated from [`mysql-project/mysql.sql`](../mysql-project/mysql.sql).

```mermaid
erDiagram
    CUSTOMERS ||--o{ METERS : owns
    TARIFF_PLANS ||--o{ METERS : applies_to
    METERS ||--o{ METER_READINGS : records
    METER_READINGS ||--|| BILLS : generates

    CUSTOMERS {
        int customer_id PK
        varchar full_name
        varchar address
        varchar phone UK
        varchar email UK
        date connection_date
        enum customer_type "RESIDENTIAL, COMMERCIAL, INDUSTRIAL"
        timestamp created_at
    }

    TARIFF_PLANS {
        int tariff_id PK
        varchar plan_name UK
        enum customer_type "RESIDENTIAL, COMMERCIAL, INDUSTRIAL"
        decimal rate_per_unit
        decimal fixed_charge
    }

    METERS {
        int meter_id PK
        int customer_id FK
        int tariff_id FK
        varchar meter_number UK
        date installation_date
        enum meter_status "ACTIVE, INACTIVE, FAULTY"
    }

    METER_READINGS {
        int reading_id PK
        int meter_id FK
        date reading_month "UK with meter_id"
        decimal previous_reading
        decimal current_reading
        decimal units_consumed "GENERATED STORED"
        date reading_date
    }

    BILLS {
        int bill_id PK
        int reading_id FK, UK
        date bill_date
        date due_date
        decimal units_consumed
        decimal rate_per_unit
        decimal fixed_charge
        decimal energy_charge
        decimal total_amount
        decimal amount_paid
        enum payment_status "UNPAID, PARTIALLY_PAID, PAID"
    }
```

## Relationships & Cardinality

| Relationship | Cardinality | Description |
| :--- | :--- | :--- |
| `CUSTOMERS` → `METERS` | **1 : N** | One customer can have multiple electricity meters. |
| `TARIFF_PLANS` → `METERS` | **1 : N** | One tariff plan can be assigned to many meters. |
| `METERS` → `METER_READINGS` | **1 : N** | Each meter records monthly readings over time. |
| `METER_READINGS` → `BILLS` | **1 : 1** | Each monthly reading generates exactly one bill. |

## Key Constraints

* **Primary Keys (`PK`):** `customer_id`, `tariff_id`, `meter_id`, `reading_id`, `bill_id` (`AUTO_INCREMENT`).
* **Unique Constraints (`UK`):**
  * `customers.phone`, `customers.email`
  * `tariff_plans.plan_name`
  * `meters.meter_number`
  * `meter_readings (meter_id, reading_month)` — prevents duplicate monthly readings for the same meter.
  * `bills.reading_id` — ensures one bill per meter reading.
* **Check Constraints:**
  * Non-negative `rate_per_unit`, `fixed_charge`, `previous_reading`, `units_consumed`, and `total_amount`.
  * `current_reading >= previous_reading`
  * `due_date >= bill_date`
  * `amount_paid >= 0 AND amount_paid <= total_amount`
* **Generated Column:** `meter_readings.units_consumed` is automatically stored as `current_reading - previous_reading`.
