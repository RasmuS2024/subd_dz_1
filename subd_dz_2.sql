-- Бренды грузовиков
CREATE TABLE truck_brands (
    brand_id SERIAL PRIMARY KEY,
    brand_name VARCHAR(100) UNIQUE NOT NULL
);

-- Модели грузовиков
CREATE TABLE truck_models (
    model_id SERIAL PRIMARY KEY,
    brand_id INT NOT NULL REFERENCES truck_brands(brand_id),
    model_name VARCHAR(100) NOT NULL
);

-- Грузовики
CREATE TABLE trucks (
    truck_id SERIAL PRIMARY KEY,
    model_id INT NOT NULL REFERENCES truck_models(model_id),
    license_plate VARCHAR(20) UNIQUE NOT NULL
);

-- Водители
CREATE TABLE drivers (
    driver_id SERIAL PRIMARY KEY,
    full_name VARCHAR(200) NOT NULL,
    phone VARCHAR(20) UNIQUE,
    license_number VARCHAR(50) UNIQUE
);

-- Клиенты
CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    full_name VARCHAR(200) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(120),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- Перевозки
CREATE TABLE shipments (
    shipment_id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(client_id),
    driver_id INT REFERENCES drivers(driver_id),
    truck_id INT REFERENCES trucks(truck_id),
    pickup_address VARCHAR(300) NOT NULL,
    delivery_address VARCHAR(300) NOT NULL,
    cargo_description TEXT NOT NULL,
    weight_kg DECIMAL(10,2) CHECK (weight_kg > 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    status VARCHAR(20) DEFAULT 'pending'
);
