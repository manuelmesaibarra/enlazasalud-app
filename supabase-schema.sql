-- ===== ENLAZASALUD DATABASE SCHEMA =====

-- Pharmacies table
CREATE TABLE IF NOT EXISTS pharmacies (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  initials TEXT NOT NULL,
  address TEXT,
  phone TEXT,
  rating NUMERIC DEFAULT 0,
  distance NUMERIC DEFAULT 0,
  open BOOLEAN DEFAULT true,
  close_time TEXT,
  recommended BOOLEAN DEFAULT false,
  insurance_accepted TEXT[] DEFAULT '{}',
  delivery_options TEXT[] DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Medicine Requests table
CREATE TABLE IF NOT EXISTS medicine_requests (
  id TEXT PRIMARY KEY,
  pharm_id TEXT REFERENCES pharmacies(id),
  pharm_initials TEXT,
  pharm_name TEXT,
  pharm_open BOOLEAN DEFAULT true,
  pharm_close_time TEXT,
  request_date TEXT,
  social_coverage TEXT DEFAULT 'None',
  med_count INTEGER DEFAULT 0,
  medicines TEXT[] DEFAULT '{}',
  med_ids TEXT[] DEFAULT '{}',
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'cancelled')),
  timer TEXT,
  status_text TEXT,
  has_substitution BOOLEAN DEFAULT false,
  substitution_options TEXT[] DEFAULT '{}',
  substitution_choice TEXT DEFAULT 'no',
  user_id UUID,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Medicine Orders table
CREATE TABLE IF NOT EXISTS medicine_orders (
  id TEXT PRIMARY KEY,
  items TEXT,
  pharm_name TEXT,
  total TEXT,
  status TEXT DEFAULT 'preparing' CHECK (status IN ('preparing', 'transit', 'delivered')),
  status_label TEXT DEFAULT 'Preparando',
  delivery_method TEXT,
  payment_method TEXT,
  user_id UUID,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Medications catalog
CREATE TABLE IF NOT EXISTS medications (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  generic_name TEXT,
  date TEXT,
  problem TEXT,
  physician TEXT,
  company TEXT,
  administration TEXT,
  pharm_id TEXT REFERENCES pharmacies(id),
  price NUMERIC DEFAULT 0,
  discount NUMERIC DEFAULT 0,
  amount NUMERIC DEFAULT 0
);

-- Enable Row Level Security
ALTER TABLE pharmacies ENABLE ROW LEVEL SECURITY;
ALTER TABLE medicine_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE medicine_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE medications ENABLE ROW LEVEL SECURITY;

-- Public read policies (anyone can read pharmacies and medications)
CREATE POLICY "Public read pharmacies" ON pharmacies FOR SELECT USING (true);
CREATE POLICY "Public read medications" ON medications FOR SELECT USING (true);
CREATE POLICY "Public read requests" ON medicine_requests FOR SELECT USING (true);
CREATE POLICY "Public read orders" ON medicine_orders FOR SELECT USING (true);
CREATE POLICY "Public insert requests" ON medicine_requests FOR INSERT WITH CHECK (true);
CREATE POLICY "Public insert orders" ON medicine_orders FOR INSERT WITH CHECK (true);
CREATE POLICY "Public update requests" ON medicine_requests FOR UPDATE USING (true);
CREATE POLICY "Public update orders" ON medicine_orders FOR UPDATE USING (true);
CREATE POLICY "Public delete requests" ON medicine_requests FOR DELETE USING (true);

-- ===== SEED DATA =====

-- Insert pharmacies
INSERT INTO pharmacies (id, name, initials, address, phone, rating, distance, open, close_time, recommended, insurance_accepted, delivery_options) VALUES
('fc', 'Farmacia Carol', 'FC', 'Av. Abraham Lincoln #305, Piantini, Santo Domingo', '(809) 567-1234', 4.8, 0.5, true, '11:00 pm', true, ARRAY['SeNaSa', 'ARS Humano', 'ARS Palic Salud', 'ARS Universal'], ARRAY['Same-day Delivery', 'Regular Delivery', 'Store Pickup']),
('fs', 'Farmacia San Martín', 'FS', 'Calle José Contreras #42, Gazcue, Santo Domingo', '(809) 221-5678', 4.5, 1.2, true, '8:00 pm', false, ARRAY['SeNaSa', 'Humano'], ARRAY['Store Pickup']),
('fn', 'Farmacia Nacional', 'FN', 'Av. 27 de Febrero #15, Naco, Santo Domingo', '(809) 333-9012', 4.3, 2.1, true, '9:00 pm', false, ARRAY['SeNaSa', 'ARS Humano'], ARRAY['Regular Delivery', 'Store Pickup']),
('fp', 'Farmacia del Pueblo', 'FP', 'Calle El Conde #89, Zona Colonial, Santo Domingo', '(809) 444-3456', 4.0, 3.0, true, '7:00 pm', false, ARRAY['SeNaSa'], ARRAY['Store Pickup']),
('fl', 'Las Higueras', 'LH', 'Av. Lope de Vega #33, Ensanche Naco, Santo Domingo', '(809) 555-7890', 4.6, 1.8, true, '10:00 pm', false, ARRAY['ARS Humano', 'Palic'], ARRAY['Same-day Delivery', 'Store Pickup']),
('fb', 'Farmavalue', 'FV', 'Av. Winston Churchill #72, Piantini, Santo Domingo', '(809) 666-2345', 4.2, 2.5, true, '11:00 pm', false, ARRAY['SeNaSa', 'Palic', 'ARS Universal'], ARRAY['Same-day Delivery', 'Regular Delivery', 'Store Pickup'])
ON CONFLICT (id) DO NOTHING;

-- Insert medications
INSERT INTO medications (id, name, generic_name, date, problem, physician, company, administration, pharm_id, price, discount, amount) VALUES
('m1', 'Metformina 850mg', 'Metformin HCl', 'Jan 15, 2026', 'Type 2 Diabetes', 'Dr. María Santos', 'Laboratorios Alfa', 'Oral – 1 tablet twice daily with meals', 'fc', 245, 245, 2000),
('m2', 'Losartán 50mg', 'Losartan Potassium', 'Feb 10, 2026', 'Hypertension', 'Dr. Carlos Reyes', 'Medica del Caribe', 'Oral – 1 tablet daily', 'fc', 320, 320, 2500),
('m3', 'Omeprazol 20mg', 'Omeprazole', 'Mar 01, 2026', 'Gastric Reflux', 'Dr. Ana Pérez', 'Pharma Labs RD', 'Oral – 1 capsule before breakfast', 'fc', 180, 180, 1500),
('m4', 'Atorvastatina 20mg', 'Atorvastatin Calcium', 'Dec 20, 2025', 'High Cholesterol', 'Dr. Carlos Reyes', 'Laboratorios Alfa', 'Oral – 1 tablet at bedtime', 'fc', 410, 410, 3200),
('m5', 'Amoxicilina 500mg', 'Amoxicillin', 'Mar 10, 2026', 'Bacterial Infection', 'Dr. Luis Hernández', 'BioFarma RD', 'Oral – 1 capsule every 8 hours', 'fs', 150, 150, 1200),
('m6', 'Ibuprofeno 400mg', 'Ibuprofen', 'Mar 05, 2026', 'Pain / Inflammation', 'Dr. Ana Pérez', 'Medica del Caribe', 'Oral – 1 tablet every 6-8 hours', 'fs', 95, 95, 800),
('m7', 'Amlodipino 5mg', 'Amlodipine Besylate', 'Feb 28, 2026', 'Hypertension', 'Dr. Carlos Reyes', 'Laboratorios Alfa', 'Oral – 1 tablet daily', 'fn', 275, 275, 2200),
('m8', 'Simvastatina 20mg', 'Simvastatin', 'Mar 12, 2026', 'High Cholesterol', 'Dr. Carlos Reyes', 'BioFarma RD', 'Oral – 1 tablet at bedtime', 'fn', 380, 380, 3000)
ON CONFLICT (id) DO NOTHING;

-- Insert sample requests
INSERT INTO medicine_requests (id, pharm_id, pharm_initials, pharm_name, pharm_open, pharm_close_time, request_date, social_coverage, med_count, medicines, status, timer, status_text, user_id) VALUES
('#P01267555', 'fc', 'FC', 'Farmacia Carol', true, '10:00 pm', 'Sun, Mar 22 / 11:43 PM', 'None', 3, ARRAY['Tab. Bizoran 20mg','Tab. Montene 10mg','Tab. Ocarnix 330mg'], 'pending', '5h:43m:14s', 'Waiting for response by Pharmacist', NULL),
('#P08834210', 'fc', 'KP', 'King''s Pharmacy', true, '10:00 pm', 'Wed, May 04 / 04:30 PM', 'None', 5, ARRAY['Tab. Bizoran 20mg','Cap. Omeprazol 20mg','Tab. Losartán 50mg','Tab. Metformina 850mg','Cap. Amoxicilina 500mg'], 'pending', '5h:07m:31s', 'Waiting for response by Pharmacist', NULL),
('#P05519374', 'fn', 'FN', 'Farmacia Nacional', true, '9:00 pm', 'Mon, Mar 20 / 02:15 PM', 'SeNaSa', 2, ARRAY['Tab. Atorvastatina 20mg','Tab. Simvastatina 20mg'], 'pending', '3h:22m:05s', 'Waiting for response by Pharmacist', NULL),
('#P07762801', 'fs', 'FS', 'Farmacia San Martín', true, '8:00 pm', 'Tue, Mar 18 / 09:30 AM', 'Humano', 1, ARRAY['Tab. Losartán 50mg'], 'pending', '1h:15m:42s', 'Waiting for response by Pharmacist', NULL),
('#P03345689', 'fc', 'FC', 'Farmacia Carol', true, '10:00 pm', 'Fri, Mar 15 / 03:00 PM', 'None', 2, ARRAY['Tab. Ibuprofeno 400mg','Cap. Omeprazol 20mg'], 'accepted', NULL, 'Accepted by Pharmacist', NULL),
('#P09918276', 'fb', 'FV', 'Farmavalue', true, '11:00 pm', 'Thu, Mar 14 / 01:45 PM', 'Palic', 3, ARRAY['Tab. Metformina 850mg','Tab. Amlodipino 5mg','Tab. Atorvastatina 20mg'], 'accepted', NULL, 'Accepted by Pharmacist', NULL)
ON CONFLICT (id) DO NOTHING;

-- Insert sample orders
INSERT INTO medicine_orders (id, items, pharm_name, total, status, status_label, user_id) VALUES
('ORD-2024-001', 'Metformina 850mg x2, Losartán 50mg x1', 'Farmacia Carol', 'RD$1,250', 'transit', 'En Tránsito', NULL),
('ORD-2024-002', 'Omeprazol 20mg x3', 'Farmacia Nacional', 'RD$780', 'delivered', 'Entregado', NULL),
('ORD-2024-003', 'Atorvastatina 20mg x1, Ibuprofeno 400mg x2', 'Farmacia San Martín', 'RD$1,560', 'preparing', 'Preparando', NULL)
ON CONFLICT (id) DO NOTHING;
