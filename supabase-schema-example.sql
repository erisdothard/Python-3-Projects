-- ============================================
-- ProLoads Database Schema for Supabase
-- ============================================
-- This is an example schema for storing driver load information
-- Modify according to your specific requirements

-- Create driver_loads table
CREATE TABLE IF NOT EXISTS driver_loads (
    -- Primary Key
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,

    -- Driver Information
    driver_id VARCHAR(50) NOT NULL, -- Format: DRV-XXXXX
    driver_name VARCHAR(255),
    driver_phone VARCHAR(20),
    driver_email VARCHAR(255),

    -- Load Identification
    load_id VARCHAR(100) NOT NULL UNIQUE,
    load_number VARCHAR(50),

    -- Status
    status VARCHAR(50) DEFAULT 'pending',
    -- Possible values: pending, assigned, picked_up, in_transit, delivered, cancelled

    -- Origin Information
    origin_name VARCHAR(255),
    origin_address VARCHAR(500),
    origin_city VARCHAR(100),
    origin_state VARCHAR(2),
    origin_zip VARCHAR(10),
    origin_country VARCHAR(50) DEFAULT 'USA',
    origin_latitude DECIMAL(10, 8),
    origin_longitude DECIMAL(11, 8),

    -- Destination Information
    dest_name VARCHAR(255),
    dest_address VARCHAR(500),
    dest_city VARCHAR(100),
    dest_state VARCHAR(2),
    dest_zip VARCHAR(10),
    dest_country VARCHAR(50) DEFAULT 'USA',
    dest_latitude DECIMAL(10, 8),
    dest_longitude DECIMAL(11, 8),

    -- Pickup Information
    pickup_date DATE,
    pickup_time TIME,
    pickup_window_start TIMESTAMP,
    pickup_window_end TIMESTAMP,
    pickup_reference VARCHAR(100),
    pickup_instructions TEXT,

    -- Delivery Information
    delivery_date DATE,
    delivery_time TIME,
    delivery_window_start TIMESTAMP,
    delivery_window_end TIMESTAMP,
    delivery_reference VARCHAR(100),
    delivery_instructions TEXT,

    -- Broker/Customer Information
    broker_id VARCHAR(50),
    broker_name VARCHAR(255),
    broker_company VARCHAR(255),
    broker_phone VARCHAR(20),
    broker_email VARCHAR(255),
    broker_mc_number VARCHAR(50),

    -- Load Details
    commodity VARCHAR(255),
    weight DECIMAL(10, 2), -- In pounds
    pieces INTEGER,
    equipment_type VARCHAR(100), -- dry_van, reefer, flatbed, etc.
    temperature_min DECIMAL(5, 2),
    temperature_max DECIMAL(5, 2),
    hazmat BOOLEAN DEFAULT FALSE,

    -- Financial
    rate DECIMAL(10, 2), -- Total rate
    rate_per_mile DECIMAL(5, 2),
    total_miles DECIMAL(10, 2),
    fuel_surcharge DECIMAL(10, 2),
    additional_charges DECIMAL(10, 2),
    detention_rate DECIMAL(10, 2), -- Per hour

    -- Documents
    bol_number VARCHAR(100), -- Bill of Lading
    pro_number VARCHAR(100),
    po_number VARCHAR(100), -- Purchase Order

    -- Notes and Comments
    notes TEXT,
    special_instructions TEXT,
    dispatcher_notes TEXT,

    -- Tracking
    actual_pickup_time TIMESTAMP,
    actual_delivery_time TIMESTAMP,
    current_location_lat DECIMAL(10, 8),
    current_location_lng DECIMAL(11, 8),
    last_location_update TIMESTAMP,

    -- Timestamps
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    assigned_at TIMESTAMP,
    completed_at TIMESTAMP,

    -- Metadata
    created_by VARCHAR(100),
    updated_by VARCHAR(100)
);

-- Create indexes for better query performance
CREATE INDEX idx_driver_loads_driver_id ON driver_loads(driver_id);
CREATE INDEX idx_driver_loads_status ON driver_loads(status);
CREATE INDEX idx_driver_loads_load_id ON driver_loads(load_id);
CREATE INDEX idx_driver_loads_pickup_date ON driver_loads(pickup_date);
CREATE INDEX idx_driver_loads_delivery_date ON driver_loads(delivery_date);
CREATE INDEX idx_driver_loads_created_at ON driver_loads(created_at);

-- Create composite index for common queries
CREATE INDEX idx_driver_status_pickup ON driver_loads(driver_id, status, pickup_date);

-- Enable Row Level Security (RLS)
ALTER TABLE driver_loads ENABLE ROW LEVEL SECURITY;

-- Create policy: Drivers can only see their own loads
CREATE POLICY "Drivers can view own loads"
    ON driver_loads
    FOR SELECT
    USING (driver_id = current_setting('request.jwt.claims', true)::json->>'driver_id');

-- Create policy: System can insert/update loads
CREATE POLICY "System can manage loads"
    ON driver_loads
    FOR ALL
    USING (true)
    WITH CHECK (true);

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to automatically update updated_at
CREATE TRIGGER update_driver_loads_updated_at
    BEFORE UPDATE ON driver_loads
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- Sample Data for Testing
-- ============================================

INSERT INTO driver_loads (
    driver_id,
    driver_name,
    load_id,
    status,
    origin_name,
    origin_address,
    origin_city,
    origin_state,
    origin_zip,
    dest_name,
    dest_address,
    dest_city,
    dest_state,
    dest_zip,
    pickup_date,
    pickup_time,
    delivery_date,
    delivery_time,
    broker_name,
    broker_phone,
    broker_email,
    commodity,
    weight,
    equipment_type,
    rate,
    total_miles,
    notes
) VALUES
(
    'DRV-12345',
    'John Doe',
    'LD-789456',
    'in_transit',
    'ABC Warehouse',
    '123 Industrial Blvd',
    'Dallas',
    'TX',
    '75201',
    'XYZ Distribution Center',
    '456 Commerce Dr',
    'Phoenix',
    'AZ',
    '85001',
    '2026-01-15',
    '08:00:00',
    '2026-01-16',
    '14:00:00',
    'Swift Logistics',
    '555-0100',
    'dispatch@swiftlogistics.com',
    'Electronic Equipment',
    25000.00,
    'dry_van',
    2500.00,
    1050.00,
    'Deliver to dock #5. Contact receiver 30 minutes before arrival.'
),
(
    'DRV-12345',
    'John Doe',
    'LD-789457',
    'assigned',
    'Fresh Foods Depot',
    '789 Cold Storage Rd',
    'Phoenix',
    'AZ',
    '85002',
    'Grocery Warehouse',
    '321 Distribution Way',
    'Los Angeles',
    'CA',
    '90001',
    '2026-01-17',
    '06:00:00',
    '2026-01-18',
    '10:00:00',
    'ColdChain Express',
    '555-0200',
    'dispatch@coldchain.com',
    'Refrigerated Food Products',
    30000.00,
    'reefer',
    3200.00,
    380.00,
    'Maintain temperature at 35-38°F. Time-sensitive delivery.'
),
(
    'DRV-99999',
    'Jane Smith',
    'LD-789458',
    'picked_up',
    'Steel Mill',
    '555 Industrial Pkwy',
    'Pittsburgh',
    'PA',
    '15201',
    'Construction Site',
    '999 Builder Ave',
    'Columbus',
    'OH',
    '43201',
    '2026-01-14',
    '10:00:00',
    '2026-01-15',
    '16:00:00',
    'Heavy Haul Inc',
    '555-0300',
    'ops@heavyhaul.com',
    'Steel Beams',
    45000.00,
    'flatbed',
    4500.00,
    320.00,
    'Requires tarps and chains. Oversized load permit already obtained.'
);

-- ============================================
-- Useful Queries for n8n Integration
-- ============================================

-- Get all active loads for a driver
-- SELECT * FROM driver_loads
-- WHERE driver_id = 'DRV-12345'
-- AND status IN ('assigned', 'picked_up', 'in_transit')
-- ORDER BY pickup_date ASC;

-- Get next pickup for a driver
-- SELECT * FROM driver_loads
-- WHERE driver_id = 'DRV-12345'
-- AND status IN ('assigned', 'picked_up')
-- ORDER BY pickup_date ASC, pickup_time ASC
-- LIMIT 1;

-- Get upcoming delivery
-- SELECT * FROM driver_loads
-- WHERE driver_id = 'DRV-12345'
-- AND status IN ('picked_up', 'in_transit')
-- ORDER BY delivery_date ASC, delivery_time ASC
-- LIMIT 1;

-- Get broker contact for current load
-- SELECT broker_name, broker_phone, broker_email, load_id
-- FROM driver_loads
-- WHERE driver_id = 'DRV-12345'
-- AND status IN ('assigned', 'picked_up', 'in_transit')
-- ORDER BY pickup_date ASC
-- LIMIT 1;

-- Get load history for a driver
-- SELECT * FROM driver_loads
-- WHERE driver_id = 'DRV-12345'
-- ORDER BY created_at DESC
-- LIMIT 50;

-- Update load status
-- UPDATE driver_loads
-- SET status = 'delivered',
--     actual_delivery_time = NOW(),
--     completed_at = NOW()
-- WHERE load_id = 'LD-789456';

-- ============================================
-- Views for Common Queries
-- ============================================

-- View: Active loads with formatted details
CREATE OR REPLACE VIEW active_loads_formatted AS
SELECT
    driver_id,
    driver_name,
    load_id,
    status,
    CONCAT(origin_city, ', ', origin_state) AS origin,
    CONCAT(dest_city, ', ', dest_state) AS destination,
    TO_CHAR(pickup_date, 'Mon DD, YYYY') AS pickup_date_formatted,
    TO_CHAR(pickup_time, 'HH12:MI AM') AS pickup_time_formatted,
    TO_CHAR(delivery_date, 'Mon DD, YYYY') AS delivery_date_formatted,
    TO_CHAR(delivery_time, 'HH12:MI AM') AS delivery_time_formatted,
    broker_name,
    broker_phone,
    broker_email,
    commodity,
    weight,
    rate,
    notes
FROM driver_loads
WHERE status IN ('assigned', 'picked_up', 'in_transit')
ORDER BY pickup_date ASC, pickup_time ASC;

-- View: Driver load summary
CREATE OR REPLACE VIEW driver_load_summary AS
SELECT
    driver_id,
    driver_name,
    COUNT(*) AS total_loads,
    SUM(CASE WHEN status = 'assigned' THEN 1 ELSE 0 END) AS assigned_count,
    SUM(CASE WHEN status = 'picked_up' THEN 1 ELSE 0 END) AS picked_up_count,
    SUM(CASE WHEN status = 'in_transit' THEN 1 ELSE 0 END) AS in_transit_count,
    SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END) AS delivered_count,
    SUM(rate) AS total_revenue,
    SUM(total_miles) AS total_miles
FROM driver_loads
GROUP BY driver_id, driver_name;

-- ============================================
-- Notes for Implementation
-- ============================================
-- 1. Update Supabase connection in n8n with your credentials
-- 2. Create API keys in Supabase dashboard
-- 3. Configure Row Level Security policies based on your auth system
-- 4. Add additional fields as needed for your business logic
-- 5. Create indexes for any custom queries you frequently run
-- 6. Set up database backups and monitoring
-- 7. Consider adding audit logging for sensitive operations

-- ============================================
-- Security Recommendations
-- ============================================
-- 1. Never expose Supabase service role key to client
-- 2. Use JWT tokens for authentication
-- 3. Implement rate limiting on webhook endpoints
-- 4. Validate and sanitize all inputs in n8n
-- 5. Use environment variables for sensitive data
-- 6. Enable SSL/TLS for all connections
-- 7. Regularly rotate API keys and passwords
-- 8. Monitor for suspicious activity
-- 9. Implement proper error handling to avoid data leaks
-- 10. Use prepared statements to prevent SQL injection
