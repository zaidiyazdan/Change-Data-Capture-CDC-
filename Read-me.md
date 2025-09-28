# CDC Framework

This is a **Change Data Capture (CDC) framework** that reads data in real-time from PostgreSQL database logs and streams the changes into Kafka topics. It enables near real-time analytics, ETL pipelines, and event-driven applications.

---
## Architecture Overview

* **PostgreSQL**: Source database with CDC enabled.
* **Debezium**: Captures changes from PostgreSQL.
* **Kafka**: Message broker for streaming change events.
* **Schema Registry**: Manages message schemas (optional in current setup).
* **Kafka UI**: Web interface for monitoring Kafka topics and messages.
* **Debezium UI**: Web interface for connector management.
* **pgAdmin**: PostgreSQL administration interface.

---

## Prerequisites

* Docker and Docker Compose installed.
* Basic understanding of PostgreSQL and Kafka.

---

## Setup Instructions

### 1. Start the CDC Framework

```bash
docker-compose up -d
```

Check if all services are running:

```bash
docker-compose ps
```

### 2. Access Web Interfaces

* **pgAdmin**: `http://localhost:5050` (Use configured username/password)
* **Kafka UI**: `http://localhost:8080`
* **Debezium UI**: `http://localhost:8090`

### 3. Deploy the Debezium Connector

The database contains initial tables and data, but changes are **not yet in Kafka**. Deploy the connector via API or Debezium UI.

**API method:**

```bash
curl -X POST \
  -H "Content-Type: application/json" \
  --data @connector-configs/postgres-connector.json \
  http://localhost:8083/connectors
```

* Check connector status:

```bash
curl http://localhost:8083/connectors/postgres-cdc-connector/status
```

* Once deployed, corresponding Kafka topics will be created and **initial data will appear in these topics**.

### 4. Test CDC Functionality

1. Insert or update data in PostgreSQL via pgAdmin or psql:

```sql
INSERT INTO customers (id, name, email) VALUES (1, 'Alice', 'alice@example.com');
UPDATE customers SET email = 'alice@newdomain.com' WHERE id = 1;
DELETE FROM customers WHERE id = 1;
```

2. Check the respective Kafka topic in Kafka UI; you should see the CDC events:

   * `c` → create/insert
   * `u` → update
   * `d` → delete

3. Add new tables if required:

   * Update the connector configuration with new tables.
   * Redeploy the connector.
   * Changes from the new tables will stream into Kafka topics.

### 5. Next Steps

* Build **Spark Streaming jobs** on top of Kafka topics to:

  * Read real-time events.
  * Transform the data.
  * Load into a **data warehouse** or downstream system.

---

## Notes

* Schema Registry is included but optional.
* The framework can be extended to multiple databases and Kafka clusters.
* Debezium UI simplifies connector management compared to direct API calls.

---

## Kafka Topics Mapping (Example)

| PostgreSQL Table   | Kafka Topic |
| ------------------ | ----------- |
| public.customers   | customers   |
| public.orders      | orders      |
| public.order_items | order_items |

---