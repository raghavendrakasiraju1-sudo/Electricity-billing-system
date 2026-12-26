# Electricity Billing System — ER Model (Chen Notation)

Entity-Relationship diagram with traditional ER shapes generated from [`mysql-project/mysql.sql`](../mysql-project/mysql.sql).

## Shape Legend

* **Rectangle** — Entity (`CUSTOMERS`, `TARIFF_PLANS`, `METERS`, `METER_READINGS`, `BILLS`)
* **Diamond** — Relationship (`owns`, `applies_to`, `records`, `generates`)
* **Oval** — Attribute
* **Dashed Oval** — Derived attribute (`units_consumed`)
* **PK / UK / FK** — Primary Key / Unique Key / Foreign Key

## ER Diagram

```mermaid
flowchart TD
    %% Entities (Rectangles)
    CUSTOMERS["CUSTOMERS"]
    TARIFF_PLANS["TARIFF_PLANS"]
    METERS["METERS"]
    METER_READINGS["METER_READINGS"]
    BILLS["BILLS"]

    %% Relationships (Diamonds)
    R_OWNS{"owns"}
    R_APPLIES{"applies_to"}
    R_RECORDS{"records"}
    R_GENERATES{"generates"}

    %% Entity - Relationship Connections with Cardinality
    CUSTOMERS ---|"1"| R_OWNS
    R_OWNS ---|"N"| METERS

    TARIFF_PLANS ---|"1"| R_APPLIES
    R_APPLIES ---|"N"| METERS

    METERS ---|"1"| R_RECORDS
    R_RECORDS ---|"N"| METER_READINGS

    METER_READINGS ---|"1"| R_GENERATES
    R_GENERATES ---|"1"| BILLS

    %% CUSTOMERS Attributes (Ovals)
    c_id(["customer_id (PK)"]) --- CUSTOMERS
    c_name(["full_name"]) --- CUSTOMERS
    c_addr(["address"]) --- CUSTOMERS
    c_phone(["phone (UK)"]) --- CUSTOMERS
    c_email(["email (UK)"]) --- CUSTOMERS
    c_date(["connection_date"]) --- CUSTOMERS
    c_type(["customer_type"]) --- CUSTOMERS
    c_created(["created_at"]) --- CUSTOMERS

    %% TARIFF_PLANS Attributes (Ovals)
    t_id(["tariff_id (PK)"]) --- TARIFF_PLANS
    t_name(["plan_name (UK)"]) --- TARIFF_PLANS
    t_type(["customer_type"]) --- TARIFF_PLANS
    t_rate(["rate_per_unit"]) --- TARIFF_PLANS
    t_fixed(["fixed_charge"]) --- TARIFF_PLANS

    %% METERS Attributes (Ovals)
    m_id(["meter_id (PK)"]) --- METERS
    m_num(["meter_number (UK)"]) --- METERS
    m_date(["installation_date"]) --- METERS
    m_status(["meter_status"]) --- METERS
    m_cid(["customer_id (FK)"]) --- METERS
    m_tid(["tariff_id (FK)"]) --- METERS

    %% METER_READINGS Attributes (Ovals)
    mr_id(["reading_id (PK)"]) --- METER_READINGS
    mr_mid(["meter_id (FK)"]) --- METER_READINGS
    mr_month(["reading_month (UK)"]) --- METER_READINGS
    mr_prev(["previous_reading"]) --- METER_READINGS
    mr_curr(["current_reading"]) --- METER_READINGS
    mr_units(["units_consumed (derived)"]) --- METER_READINGS
    mr_date(["reading_date"]) --- METER_READINGS

    %% BILLS Attributes (Ovals)
    b_id(["bill_id (PK)"]) --- BILLS
    b_rid(["reading_id (FK, UK)"]) --- BILLS
    b_bdate(["bill_date"]) --- BILLS
    b_ddate(["due_date"]) --- BILLS
    b_units(["units_consumed"]) --- BILLS
    b_rate(["rate_per_unit"]) --- BILLS
    b_fixed(["fixed_charge"]) --- BILLS
    b_energy(["energy_charge"]) --- BILLS
    b_total(["total_amount"]) --- BILLS
    b_paid(["amount_paid"]) --- BILLS
    b_status(["payment_status"]) --- BILLS

    %% Styling
    classDef entity fill:#dbeafe,stroke:#1d4ed8,stroke-width:2px,color:#1e3a8a
    classDef rel fill:#fef3c7,stroke:#d97706,stroke-width:2px,color:#78350f
    classDef attr fill:#f8fafc,stroke:#475569,stroke-width:1px,color:#0f172a
    classDef pk fill:#dcfce7,stroke:#15803d,stroke-width:2px,color:#14532d
    classDef derived fill:#f3e8ff,stroke:#7e22ce,stroke-width:1.5px,stroke-dasharray:5 5,color:#4c1d95

    class CUSTOMERS,TARIFF_PLANS,METERS,METER_READINGS,BILLS entity
    class R_OWNS,R_APPLIES,R_RECORDS,R_GENERATES rel
    class c_name,c_addr,c_phone,c_email,c_date,c_type,c_created,t_name,t_type,t_rate,t_fixed,m_num,m_date,m_status,m_cid,m_tid,mr_mid,mr_month,mr_prev,mr_curr,mr_date,b_rid,b_bdate,b_ddate,b_units,b_rate,b_fixed,b_energy,b_total,b_paid,b_status attr
    class c_id,t_id,m_id,mr_id,b_id pk
    class mr_units derived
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
