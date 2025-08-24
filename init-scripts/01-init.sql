-- Save this as init-scripts/01-init.sql
-- This script will run automatically when PostgreSQL starts for the first time
-- Note: The database 'cdc_test' is already created by POSTGRES_DB environment variable

-- We're already connected to cdc_test database, so no need to create or connect

-- Create sample tables
CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(id),
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL,
    status VARCHAR(50) DEFAULT 'pending'
);

CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INTEGER REFERENCES orders(id),
    product_name VARCHAR(100) NOT NULL,
    quantity INTEGER NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert some sample data
INSERT INTO customers (name, email) VALUES 
    ('John Doe', 'john.doe@example.com'),
    ('Jane Smith', 'jane.smith@example.com'),
    ('Bob Johnson', 'bob.johnson@example.com');

INSERT INTO orders (customer_id, total_amount, status) VALUES 
    (1, 150.00, 'completed'),
    (2, 89.99, 'pending'),
    (1, 200.00, 'shipped');

INSERT INTO order_items (order_id, product_name, quantity, price) VALUES 
    (1, 'Laptop', 1, 150.00),
    (2, 'Mouse', 2, 44.99),
    (3, 'Keyboard', 1, 75.00),
    (3, 'Monitor', 1, 125.00);

-- Create a trigger function to update the updated_at column
CREATE OR REPLACE FUNCTION update_modified_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Add triggers to automatically update the updated_at column
CREATE TRIGGER update_customers_updated_at 
    BEFORE UPDATE ON customers 
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();

-- Create indexes for better performance
CREATE INDEX idx_customers_email ON customers(email);
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);

-- Grant necessary permissions for replication
ALTER USER postgres WITH REPLICATION;

-- Enable logical replication for specific tables (optional, can be done via connector config)
-- ALTER TABLE customers REPLICA IDENTITY FULL;
-- ALTER TABLE orders REPLICA IDENTITY FULL;
-- ALTER TABLE order_items REPLICA IDENTITY FULL;

COMMIT;