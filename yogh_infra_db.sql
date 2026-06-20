-- =============================================
-- TABLE: inquiries (all website form submissions)
-- =============================================
CREATE TABLE inquiries (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  
  -- Contact Info
  full_name TEXT NOT NULL,
  company_name TEXT,
  mobile TEXT NOT NULL,
  email TEXT NOT NULL,
  country TEXT DEFAULT 'India',
  city TEXT,
  
  -- Product Requirement
  product_category TEXT NOT NULL,
  product_subcategory TEXT,
  material_grade TEXT,
  size_nb TEXT,
  pressure_class TEXT,
  standard_required TEXT,
  quantity TEXT,
  delivery_date DATE,
  
  -- Lead Management
  status TEXT DEFAULT 'new' CHECK (status IN (
    'new', 'contacted', 'qualified', 'quoted', 'negotiating', 'won', 'lost', 'spam'
  )),
  priority TEXT DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
  source TEXT DEFAULT 'website' CHECK (source IN (
    'website', 'email_campaign', 'whatsapp', 'google', 'referral', 
    'trade_fair', 'linkedin', 'justdial', 'indiamart', 'direct', 'contact-form', 'quote-form', 'product-page'
  )),
  
  -- Detailed Fields
  specification TEXT,
  notes TEXT,
  quoted_amount DECIMAL(12,2),
  quoted_currency TEXT DEFAULT 'INR',
  
  -- Admin Fields
  assigned_to TEXT,
  follow_up_date DATE,
  is_export BOOLEAN DEFAULT FALSE,
  is_archived BOOLEAN DEFAULT FALSE,
  
  -- Metadata
  ip_address TEXT,
  user_agent TEXT,
  referrer_url TEXT,
  utm_source TEXT,
  utm_medium TEXT,
  utm_campaign TEXT
);

-- =============================================
-- TABLE: inquiry_activities (timeline/notes per inquiry)
-- =============================================
CREATE TABLE inquiry_activities (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  inquiry_id UUID REFERENCES inquiries(id) ON DELETE CASCADE,
  activity_type TEXT NOT NULL CHECK (activity_type IN (
    'note', 'call', 'email_sent', 'whatsapp', 'quote_sent', 
    'status_change', 'system', 'meeting'
  )),
  content TEXT NOT NULL,
  performed_by TEXT DEFAULT 'Admin',
  old_status TEXT,
  new_status TEXT
);

-- =============================================
-- TABLE: products (product catalogue CMS)
-- =============================================
CREATE TABLE products (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  
  -- Basic Info
  name TEXT NOT NULL,
  slug TEXT UNIQUE NOT NULL,
  category TEXT NOT NULL,
  short_description TEXT,
  full_description TEXT,
  
  -- Specifications (stored as JSONB for flexibility)
  specifications JSONB DEFAULT '{}',
  material_grades JSONB DEFAULT '[]',
  types_available JSONB DEFAULT '[]',
  standards JSONB DEFAULT '[]',
  size_range TEXT,
  pressure_class TEXT,
  
  -- Media
  primary_image_url TEXT,
  image_public_id TEXT,
  gallery_images JSONB DEFAULT '[]',
  
  -- SEO
  meta_title TEXT,
  meta_description TEXT,
  keywords JSONB DEFAULT '[]',
  
  -- Admin
  is_featured BOOLEAN DEFAULT FALSE,
  is_published BOOLEAN DEFAULT TRUE,
  sort_order INTEGER DEFAULT 0
);

-- =============================================
-- TABLE: admin_users (simple admin auth)
-- =============================================
CREATE TABLE admin_users (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  email TEXT UNIQUE NOT NULL,
  name TEXT,
  role TEXT DEFAULT 'admin' CHECK (role IN ('super_admin', 'admin', 'viewer')),
  is_active BOOLEAN DEFAULT TRUE,
  last_login TIMESTAMPTZ
);

-- =============================================
-- TABLE: email_campaigns (track email marketing)
-- =============================================
CREATE TABLE email_campaigns (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  campaign_name TEXT NOT NULL,
  utm_campaign TEXT UNIQUE NOT NULL,
  sent_count INTEGER DEFAULT 0,
  open_count INTEGER DEFAULT 0,
  click_count INTEGER DEFAULT 0,
  inquiry_count INTEGER DEFAULT 0
);

-- =============================================
-- ROW LEVEL SECURITY
-- =============================================
ALTER TABLE inquiries ENABLE ROW LEVEL SECURITY;
ALTER TABLE inquiry_activities ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;

-- Public can INSERT inquiries (form submissions)
CREATE POLICY "Anyone can submit inquiry" ON inquiries
  FOR INSERT WITH CHECK (true);

-- Only service role can read/update inquiries
CREATE POLICY "Service role full access inquiries" ON inquiries
  USING (auth.role() = 'service_role');

-- Products are publicly readable
CREATE POLICY "Products are public" ON products
  FOR SELECT USING (is_published = true);

-- =============================================
-- INDEXES for performance
-- =============================================
CREATE INDEX idx_inquiries_status ON inquiries(status);
CREATE INDEX idx_inquiries_created ON inquiries(created_at DESC);
CREATE INDEX idx_inquiries_email ON inquiries(email);
CREATE INDEX idx_inquiries_source ON inquiries(source);
CREATE INDEX idx_inquiries_is_export ON inquiries(is_export);
CREATE INDEX idx_products_slug ON products(slug);
CREATE INDEX idx_products_category ON products(category);

-- =============================================
-- FUNCTION: auto-update updated_at
-- =============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN NEW.updated_at = NOW(); RETURN NEW; END;
$$ language 'plpgsql';

CREATE TRIGGER update_inquiries_updated_at 
  BEFORE UPDATE ON inquiries 
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_products_updated_at 
  BEFORE UPDATE ON products 
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =============================================
-- TABLE: posts (blog)
-- =============================================
CREATE TABLE posts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  slug TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  excerpt TEXT,
  content TEXT,
  cover_image TEXT,
  cover_image_public_id TEXT,
  author TEXT DEFAULT 'YOGH INFRA',
  published BOOLEAN DEFAULT FALSE,
  meta_title TEXT,
  meta_description TEXT
);

-- =============================================
-- POSTS ROW LEVEL SECURITY & INDEXES
-- =============================================
ALTER TABLE posts ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Posts are public" ON posts
  FOR SELECT USING (published = true);

CREATE POLICY "Service role full access posts" ON posts
  USING (auth.role() = 'service_role');

CREATE INDEX idx_posts_slug ON posts(slug);
CREATE INDEX idx_inquiries_follow_up ON inquiries(follow_up_date);
CREATE INDEX idx_products_featured ON products(is_featured);

CREATE TRIGGER update_posts_updated_at 
  BEFORE UPDATE ON posts 
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
-- ============================================================
-- YOGH INFRA -- Products Database SQL
-- Run this in Supabase SQL Editor to seed the product catalog
-- Fixes: uses meta_title/meta_description and JSONB arrays
-- ============================================================

-- ============================================================
-- 1. SS/Carbon Steel FLANGES
-- ============================================================
INSERT INTO public.products (
  name, slug, category, short_description, full_description,
  specifications, material_grades, types_available, standards,
  size_range, pressure_class, primary_image_url,
  is_published, is_featured, sort_order,
  meta_title, meta_description
) VALUES (
  'Stainless Steel/Carbon Steel Flanges',
  'ss-flanges',
  'ss-flanges',
  'Premium SS/Carbon Steel 304/316L flanges in all ASME types - Slip-On, Weld Neck, Blind, Socket Weld, and Lap Joint for critical industrial applications.',
  E'## Stainless Steel/Carbon Steel Flanges\n\nYOGH INFRA manufactures and exports a comprehensive range of Stainless Steel/Carbon Steel Flanges conforming to ASME B16.5 and ASME B16.47 standards.\n\n### Types Available\n- Slip On Flanges: Easy installation, suitable for low-pressure applications\n- Weld Neck Flanges: Highest integrity, ideal for high-pressure/high-temperature service\n- Blind Flanges: Used to blank off pipe ends or valve openings\n- Socket Weld Flanges: For small bore, high-pressure piping\n- Lap Joint Flanges: Used with stub ends for easy alignment\n- Threaded Flanges: For low-pressure, non-critical service\n\n### Standards\nASME B16.5, ASME B16.47 with Mill Test Certificates (MTC 3.1/3.2), IBR and NACE MR0175 compliance available.',
  '{"Size Range": "1/2 NB to 60 NB", "Pressure Class": "150# to 2500#", "Finish": "RF, FF, RTJ, BW", "Thickness": "As per ASME B16.5", "Test": "Hydrostatic, Radiography, UT"}'::jsonb,
  '["SS/Carbon Steel 304", "SS/Carbon Steel 304L", "SS/Carbon Steel 316", "SS/Carbon Steel 316L", "SS/Carbon Steel 316Ti", "SS/Carbon Steel 321", "SS/Carbon Steel 347", "Duplex 2205", "Super Duplex 2507"]'::jsonb,
  '["Slip On Flange", "Weld Neck Flange", "Blind Flange", "Socket Weld Flange", "Lap Joint Flange", "Threaded Flange", "Orifice Flange", "Long Weld Neck Flange"]'::jsonb,
  '["ASME B16.5", "ASME B16.47", "ASME B16.36", "ASTM A182", "DIN 2631-2638", "EN 1092-1", "BS 4504", "IBR"]'::jsonb,
  '1/2 NB to 60 NB',
  '150# to 2500#',
  NULL,
  true, true, 1,
  'SS/Carbon Steel 304/316L Flanges Manufacturer in Ahmedabad | ASME B16.5 | Yogh Infra',
  'YOGH INFRA - ISO certified manufacturer & exporter of Stainless Steel/Carbon Steel Flanges (SS/Carbon Steel 304, 316L, Duplex) in all ASME B16.5 types. 30+ countries exported.'
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  short_description = EXCLUDED.short_description,
  full_description = EXCLUDED.full_description,
  specifications = EXCLUDED.specifications,
  material_grades = EXCLUDED.material_grades,
  types_available = EXCLUDED.types_available,
  standards = EXCLUDED.standards,
  size_range = EXCLUDED.size_range,
  pressure_class = EXCLUDED.pressure_class,
  is_published = EXCLUDED.is_published,
  meta_title = EXCLUDED.meta_title,
  meta_description = EXCLUDED.meta_description;

-- ============================================================
-- 2. BUTT WELD FITTINGS
-- ============================================================
INSERT INTO public.products (
  name, slug, category, short_description, full_description,
  specifications, material_grades, types_available, standards,
  size_range, pressure_class, primary_image_url,
  is_published, is_featured, sort_order,
  meta_title, meta_description
) VALUES (
  'Butt Weld Pipe Fittings',
  'butt-weld-fittings',
  'butt-weld-fittings',
  'ASME B16.9 stainless steel/carbon steel butt weld fittings - Elbows, Tees, Reducers, Caps, and Crosses in SS/Carbon Steel 304/316L grades.',
  E'## Stainless Steel/Carbon Steel Butt Weld Fittings\n\nWe manufacture and export a complete range of ASME B16.9 Butt Weld Fittings in various grades of Stainless Steel/Carbon Steel.\n\n### Types Available\n- Elbow 90 / 45 degrees: Short radius and long radius\n- Equal Tee / Reducing Tee: For branching flow\n- Concentric Reducer / Eccentric Reducer: Flow direction changes\n- End Cap: For blanking pipe ends\n- Stub End: Used with lap joint flanges\n\n### Quality Standards\nFull material traceability, PMI testing, Hydrostatic testing, Dimensional inspection per ASME B16.9.',
  '{"Size Range": "1/2 to 48 NB", "Wall Thickness": "SCH 5S to SCH XXS", "End": "Beveled end as per ASME B16.25", "Test": "Hydrostatic, PMI, UT, RT available"}'::jsonb,
  '["SS/Carbon Steel 304", "SS/Carbon Steel 304L", "SS/Carbon Steel 316", "SS/Carbon Steel 316L", "SS/Carbon Steel 316Ti", "SS/Carbon Steel 321", "SS/Carbon Steel 347", "Duplex 2205", "Super Duplex 2507", "Alloy 20"]'::jsonb,
  '["90 Degree Elbow LR/SR", "45 Degree Elbow", "Equal Tee", "Reducing Tee", "Concentric Reducer", "Eccentric Reducer", "End Cap", "Stub End", "Cross"]'::jsonb,
  '["ASME B16.9", "ASTM A403", "ASTM A815", "MSS SP-43", "DIN 2605-2617", "EN 10253"]'::jsonb,
  '1/2 NB to 48 NB',
  'SCH 5S to SCH XXS',
  NULL,
  true, true, 2,
  'SS/Carbon Steel Butt Weld Fittings Manufacturer | ASME B16.9 | YOGH INFRA Ahmedabad',
  'Manufacturer & exporter of SS/Carbon Steel 304/316L Butt Weld Fittings - Elbows, Tees, Reducers per ASME B16.9. YOGH INFRA, Ahmedabad.'
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  short_description = EXCLUDED.short_description,
  full_description = EXCLUDED.full_description,
  specifications = EXCLUDED.specifications,
  material_grades = EXCLUDED.material_grades,
  types_available = EXCLUDED.types_available,
  standards = EXCLUDED.standards,
  size_range = EXCLUDED.size_range,
  pressure_class = EXCLUDED.pressure_class,
  is_published = EXCLUDED.is_published,
  meta_title = EXCLUDED.meta_title,
  meta_description = EXCLUDED.meta_description;

-- ============================================================
-- 3. FORGED FITTINGS
-- ============================================================
INSERT INTO public.products (
  name, slug, category, short_description, full_description,
  specifications, material_grades, types_available, standards,
  size_range, pressure_class, primary_image_url,
  is_published, is_featured, sort_order,
  meta_title, meta_description
) VALUES (
  'Forged Pipe Fittings',
  'forged-fittings',
  'forged-fittings',
  'High-pressure ASME B16.11 forged SS/Carbon Steel fittings - Couplings, Elbows, Tees, Unions, and Plugs in 3000# to 9000# class.',
  E'## Stainless Steel/Carbon Steel Forged Fittings\n\nOur Stainless Steel/Carbon Steel Forged Pipe Fittings are manufactured per ASME B16.11 for high-pressure, high-temperature service. Available in threaded (NPT/BSP) and socket weld ends.\n\n### Pressure Classes Available\n- 3000# (Class 3000): For standard high-pressure service\n- 6000# (Class 6000): For medium-high pressure\n- 9000# (Class 9000): For extreme pressure service\n\n### End Connections\n- Threaded (NPT): ASME B1.20.1\n- Threaded (BSP): BS 21\n- Socket Weld (SW): ASME B16.11',
  '{"Size Range": "1/8 to 4 NB", "Pressure Class": "3000#, 6000#, 9000#", "End": "SW, NPT, BSP", "Test": "Hydrostatic, Hardness, UT"}'::jsonb,
  '["SS/Carbon Steel 304", "SS/Carbon Steel 304L", "SS/Carbon Steel 316", "SS/Carbon Steel 316L", "SS/Carbon Steel 321", "Duplex 2205", "Super Duplex 2507", "Monel 400", "Inconel 600"]'::jsonb,
  '["Elbow 90/45 Degree", "Equal Tee", "Cross", "Full Coupling", "Half Coupling", "Reducing Coupling", "Cap", "Plug", "Bushing", "Union"]'::jsonb,
  '["ASME B16.11", "ASTM A182", "MSS SP-83", "MSS SP-97", "BS 3799"]'::jsonb,
  '1/8 NB to 4 NB',
  '3000# to 9000#',
  NULL,
  true, true, 3,
  'SS/Carbon Steel Forged Fittings Manufacturer ASME B16.11 | 3000# 6000# 9000# | Yogh Infra Ahmedabad',
  'SS/Carbon Steel 304/316L Forged Fittings in 3000#, 6000#, 9000# class. ASME B16.11 manufacturer YOGH INFRA, Ahmedabad. Export to 30+ countries.'
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  short_description = EXCLUDED.short_description,
  full_description = EXCLUDED.full_description,
  specifications = EXCLUDED.specifications,
  material_grades = EXCLUDED.material_grades,
  types_available = EXCLUDED.types_available,
  standards = EXCLUDED.standards,
  size_range = EXCLUDED.size_range,
  pressure_class = EXCLUDED.pressure_class,
  is_published = EXCLUDED.is_published,
  meta_title = EXCLUDED.meta_title,
  meta_description = EXCLUDED.meta_description;

-- ============================================================
-- 4. PIPES AND TUBES
-- ============================================================
INSERT INTO public.products (
  name, slug, category, short_description, full_description,
  specifications, material_grades, types_available, standards,
  size_range, pressure_class, primary_image_url,
  is_published, is_featured, sort_order,
  meta_title, meta_description
) VALUES (
  'Stainless Steel/Carbon Steel Pipes & Tubes',
  'pipes-and-tubes',
  'pipes-and-tubes',
  'Seamless and welded SS/Carbon Steel pipes & tubes in 304/316L grades. Supplied in instrumentation, structural, and industrial grades per ASTM A312/A269.',
  E'## Stainless Steel/Carbon Steel Pipes & Tubes\n\nYogh Infra supplies seamless and welded Stainless Steel/Carbon Steel Pipes and Tubes for industrial, instrumentation, hydraulic, and structural applications.\n\n### Pipe Types\n- Seamless Pipes: No weld seam, ideal for high-pressure applications\n- Welded/ERW Pipes: Cost-effective for medium-pressure service\n- Electropolished Tubes: For pharmaceutical/food grade\n- Hydraulic Tubes: Precision bore for hydraulic/pneumatic systems\n\n### Tube Types\n- Instrumentation Tubes: For control line, impulse line\n- Heat Exchanger Tubes: U-bend, straight, finned\n- Capillary Tubes: For precise flow control',
  '{"OD Range": "6mm to 610mm", "Wall": "0.5mm to 20mm", "Length": "6m / 12m / Random / Cut to size", "Surface": "2B, BA, No.4, No.8, EP", "Test": "Hydrostatic, Eddy Current, UT"}'::jsonb,
  '["SS/Carbon Steel 304", "SS/Carbon Steel 304L", "SS/Carbon Steel 316", "SS/Carbon Steel 316L", "SS/Carbon Steel 316Ti", "SS/Carbon Steel 321", "SS/Carbon Steel 347", "SS/Carbon Steel 904L", "Duplex 2205", "Super Duplex 2507"]'::jsonb,
  '["Seamless Pipe", "Welded Pipe", "Instrumentation Tube", "Heat Exchanger Tube", "Hydraulic Tube", "Electropolished Tube", "Capillary Tube"]'::jsonb,
  '["ASTM A312", "ASTM A213", "ASTM A269", "ASTM A249", "ASTM A358", "EN 10216-5", "DIN 11850", "ISO 1127"]'::jsonb,
  '6mm OD to 610mm OD',
  'SCH 5S to SCH 160',
  NULL,
  true, true, 4,
  'SS/Carbon Steel Pipes & Tubes Manufacturer | ASTM A312/A269 | Seamless & Welded | Yogh Infra',
  'SS/Carbon Steel 304/316L Seamless & Welded Pipes and Tubes. ASTM A312, A269, A213 standards. YOGH INFRA, Ahmedabad - exporting to 30+ countries.'
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  short_description = EXCLUDED.short_description,
  full_description = EXCLUDED.full_description,
  specifications = EXCLUDED.specifications,
  material_grades = EXCLUDED.material_grades,
  types_available = EXCLUDED.types_available,
  standards = EXCLUDED.standards,
  size_range = EXCLUDED.size_range,
  pressure_class = EXCLUDED.pressure_class,
  is_published = EXCLUDED.is_published,
  meta_title = EXCLUDED.meta_title,
  meta_description = EXCLUDED.meta_description;

-- ============================================================
-- 5. FASTENERS
-- ============================================================
INSERT INTO public.products (
  name, slug, category, short_description, full_description,
  specifications, material_grades, types_available, standards,
  size_range, pressure_class, primary_image_url,
  is_published, is_featured, sort_order,
  meta_title, meta_description
) VALUES (
  'Stainless Steel/Carbon Steel Fasteners',
  'fasteners',
  'fasteners',
  'Full range of SS/Carbon Steel 304/316L fasteners - Bolts, Studs, Nuts, and Washers per ASTM A193/A194. Available in all grades including Duplex and Inconel.',
  E'## Stainless Steel/Carbon Steel Fasteners\n\nWe supply a comprehensive range of Stainless Steel/Carbon Steel Fasteners including bolts, studs, nuts, and washers for flanged joint assemblies and structural applications.\n\n### Product Range\n- Stud Bolts: Fully threaded, with two heavy hex nuts\n- Hex Bolts: Partial or full thread\n- Hex Nuts / Heavy Hex Nuts: Standard or heavy pattern\n- Flat Washers / Spring Washers\n\n### Special Services\n- Custom lengths and thread forms (UNC, UNF, Metric, BSPP)\n- Xylan coated, PTFE coated options\n- Complete kits for flanged joints',
  '{"Thread": "UNC, UNF, BSW, Metric", "Size": "M6 to M100", "Length": "Custom up to 6000mm", "Coating": "Plain, Xylan, PTFE, HDG", "Test": "Hardness, Tensile, PMI"}'::jsonb,
  '["SS/Carbon Steel 304", "SS/Carbon Steel 304L", "SS/Carbon Steel 316", "SS/Carbon Steel 316L", "SS/Carbon Steel 316Ti", "SS/Carbon Steel 321", "SS/Carbon Steel 347", "Duplex 2205", "Super Duplex 2507", "Inconel 625", "Monel 400"]'::jsonb,
  '["Stud Bolt", "Hex Bolt", "Allen Bolt", "U-Bolt", "Eye Bolt", "Heavy Hex Nut", "Hex Nut", "Lock Nut", "Flat Washer", "Spring Washer"]'::jsonb,
  '["ASTM A193", "ASTM A194", "ASTM A307", "DIN 933", "DIN 934", "ISO 4014", "BS 1769"]'::jsonb,
  'M6 to M100',
  'B7, B8, B8M Classes',
  NULL,
  true, false, 5,
  'SS/Carbon Steel 304/316L Fasteners Manufacturer | ASTM A193/A194 | Stud Bolts & Nuts | Yogh Infra',
  'Stainless Steel/Carbon Steel Fasteners - Stud Bolts, Hex Bolts, Nuts in SS/Carbon Steel 304, 316L, Duplex per ASTM A193/A194. YOGH INFRA, Ahmedabad.'
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  short_description = EXCLUDED.short_description,
  full_description = EXCLUDED.full_description,
  specifications = EXCLUDED.specifications,
  material_grades = EXCLUDED.material_grades,
  types_available = EXCLUDED.types_available,
  standards = EXCLUDED.standards,
  size_range = EXCLUDED.size_range,
  pressure_class = EXCLUDED.pressure_class,
  is_published = EXCLUDED.is_published,
  meta_title = EXCLUDED.meta_title,
  meta_description = EXCLUDED.meta_description;

-- ============================================================
-- 6. SHEETS, PLATES & COILS
-- ============================================================
INSERT INTO public.products (
  name, slug, category, short_description, full_description,
  specifications, material_grades, types_available, standards,
  size_range, pressure_class, primary_image_url,
  is_published, is_featured, sort_order,
  meta_title, meta_description
) VALUES (
  'Stainless Steel/Carbon Steel Sheets, Plates & Coils',
  'sheets-plates-coils',
  'sheets-plates-coils',
  'SS/Carbon Steel 304/316L/321 sheets, plates, and coils in 2B, BA, No.4 and No.8 mirror finishes. Cut to size available.',
  E'## SS/Carbon Steel Sheets, Plates & Coils\n\nYogh Infra supplies Stainless Steel/Carbon Steel Sheets, Plates, and Coils in a wide range of grades and finishes.\n\n### Surface Finishes\n- 2B: Cold rolled, bright - General purpose\n- BA: Bright annealed - Reflective, decorative\n- No.4: Brushed/satin - Architectural, kitchen\n- No.8: Mirror polished - Decorative, cosmetic\n- HR: Hot rolled - Structural, heavy equipment\n\n### Plate Products\n- Floor Plates (Chequered): For non-slip surfaces\n- Perforated Sheets: For filtration, ventilation\n- Custom Cut Pieces: Laser cut, waterjet cut',
  '{"Thickness": "0.3mm to 150mm", "Width": "1000mm to 3000mm", "Length": "2000mm to 6000mm / Coil", "Finish": "2B, BA, No.4, No.8, HR, HL", "Test": "Tensile, Bend, Hardness, UT for plates"}'::jsonb,
  '["SS/Carbon Steel 304", "SS/Carbon Steel 304L", "SS/Carbon Steel 316", "SS/Carbon Steel 316L", "SS/Carbon Steel 316Ti", "SS/Carbon Steel 321", "SS/Carbon Steel 310S", "SS/Carbon Steel 430", "Duplex 2205", "SS/Carbon Steel 904L"]'::jsonb,
  '["Sheet (0.3mm-6mm)", "Plate (6mm-150mm)", "HR Plate", "Coil/Strip", "Chequered Plate", "Perforated Sheet", "Cut to Size"]'::jsonb,
  '["ASTM A240", "ASTM A167", "EN 10088-2", "JIS G4304", "IS 6911"]'::jsonb,
  '0.3mm to 150mm thick, up to 3000mm wide',
  'As per ASTM A240',
  NULL,
  true, false, 6,
  'SS/Carbon Steel Sheets Plates & Coils Manufacturer Ahmedabad | 2B BA Mirror Finish | Yogh Infra',
  'SS/Carbon Steel 304/316L Sheets, Plates & Coils in 2B, BA, Mirror finish. Cut-to-size available. YOGH INFRA, Ahmedabad - exporter to 30+ countries.'
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  short_description = EXCLUDED.short_description,
  full_description = EXCLUDED.full_description,
  specifications = EXCLUDED.specifications,
  material_grades = EXCLUDED.material_grades,
  types_available = EXCLUDED.types_available,
  standards = EXCLUDED.standards,
  size_range = EXCLUDED.size_range,
  pressure_class = EXCLUDED.pressure_class,
  is_published = EXCLUDED.is_published,
  meta_title = EXCLUDED.meta_title,
  meta_description = EXCLUDED.meta_description;

-- ============================================================
-- 7. INSTRUMENTATION FITTINGS
-- ============================================================
INSERT INTO public.products (
  name, slug, category, short_description, full_description,
  specifications, material_grades, types_available, standards,
  size_range, pressure_class, primary_image_url,
  is_published, is_featured, sort_order,
  meta_title, meta_description
) VALUES (
  'Instrumentation Tube Fittings',
  'instrumentation-fittings',
  'instrumentation-fittings',
  'Precision SS/Carbon Steel instrumentation fittings - Compression fittings, Swagelok-type, and Parker-type. Rated for 6000 PSI in 316L SS/Carbon Steel.',
  E'## Stainless Steel/Carbon Steel Instrumentation Fittings\n\nOur Instrumentation Tube Fittings provide leak-tight connections for control lines, instrument impulse lines, and hydraulic systems.\n\n### Product Types\n- Compression Fittings (Ferrule type): Single or twin ferrule, 6000 PSI rated\n- NPT / BSP Adapters: For connection to threaded ports\n- Instrumentation Valves: Needle valves, ball valves, check valves\n- Manifolds: 2-valve, 3-valve, 5-valve process manifolds\n\n### Compatible With\n- Swagelok-type (2 ferrule)\n- Parker / Hoke / Ham-Let compatible dimensions',
  '{"Tube OD": "3mm to 50mm", "Pressure": "Up to 6000 PSI (414 bar)", "Temp": "-196C to +600C", "Thread": "NPT, BSP, Metric", "Leak Test": "He leak test, Hydrostatic"}'::jsonb,
  '["SS/Carbon Steel 316L", "SS/Carbon Steel 304L", "Duplex 2205", "Monel 400", "Hastelloy C-276"]'::jsonb,
  '["Union", "Elbow", "Tee", "Cross", "Reducer", "Adapter NPT/BSP", "Bulkhead Union", "Needle Valve", "Ball Valve", "2/3/5 Valve Manifold"]'::jsonb,
  '["ASTM A269", "ASTM A213", "NACE MR0175", "BS 5200", "DIN 2353"]'::jsonb,
  '3mm to 50mm OD tubing',
  'Up to 6000 PSI',
  NULL,
  true, false, 7,
  'SS/Carbon Steel Instrumentation Fittings Manufacturer India | Swagelok Type | Yogh Infra Ahmedabad',
  'SS/Carbon Steel 316L Instrumentation Tube Fittings - Compression, NPT adapters, Manifolds. 6000 PSI rated. YOGH INFRA, Ahmedabad. NACE compliant available.'
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  short_description = EXCLUDED.short_description,
  full_description = EXCLUDED.full_description,
  specifications = EXCLUDED.specifications,
  material_grades = EXCLUDED.material_grades,
  types_available = EXCLUDED.types_available,
  standards = EXCLUDED.standards,
  size_range = EXCLUDED.size_range,
  pressure_class = EXCLUDED.pressure_class,
  is_published = EXCLUDED.is_published,
  meta_title = EXCLUDED.meta_title,
  meta_description = EXCLUDED.meta_description;

-- ============================================================
-- 8. DAIRY FITTINGS
-- ============================================================
INSERT INTO public.products (
  name, slug, category, short_description, full_description,
  specifications, material_grades, types_available, standards,
  size_range, pressure_class, primary_image_url,
  is_published, is_featured, sort_order,
  meta_title, meta_description
) VALUES (
  'Dairy & Sanitary Fittings',
  'dairy-fittings',
  'dairy-fittings',
  'Hygienic SS/Carbon Steel 316L dairy fittings - Tri-Clamp, DIN 11851, and SMS connections. Electropolished to Ra < 0.4 micron for CIP/SIP systems.',
  E'## Stainless Steel/Carbon Steel Dairy & Sanitary Fittings\n\nYogh Infra supplies a complete range of Sanitary Stainless Steel/Carbon Steel Fittings for dairy, food & beverage, pharmaceutical, and biotechnology industries.\n\n### Key Features\n- Electropolished finish: Ra 0.4 micron - required for FDA/GMP compliance\n- Zero dead legs: Smooth internal bore prevents bacterial harborage\n- CIP/SIP ready: Designed for Clean-in-Place and Steam-in-Place\n- Full material certification: EN 10204 3.1 MTC\n\n### Connection Types\n- Tri-Clamp (TC): ISO 2852 / DIN 32676 - most popular in pharma/biotech\n- DIN 11851: Traditional dairy connection (milk union)\n- SMS: Scandinavian Milk Standard for European dairy\n- IDF: International Dairy Federation standard',
  '{"Size": "DN15 to DN100", "Surface": "Internal Ra 0.4 micron EP", "Clamp": "Tri-Clamp ISO 2852", "Seal": "EPDM, Silicone, PTFE", "Test": "PMI, Ra measurement, Hydrostatic"}'::jsonb,
  '["SS/Carbon Steel 316L", "SS/Carbon Steel 304L", "SS/Carbon Steel 316 Electropolished"]'::jsonb,
  '["Tri-Clamp Ferrule", "Elbow 90/45 Degree", "Equal Tee", "Reducing Tee", "Concentric Reducer", "Cap", "Cross", "Hygienic Clamp", "DIN 11851 Union", "SMS Union", "IDF Union"]'::jsonb,
  '["3-A Sanitary Standards", "DIN 11850", "DIN 11851", "ISO 2852", "DIN 32676", "SMS 1145", "FDA 21 CFR", "EU 1935/2004"]'::jsonb,
  '1/2 inch to 4 inch (DN15 to DN100)',
  'Up to 10 bar (145 PSI)',
  NULL,
  true, false, 8,
  'SS/Carbon Steel Dairy & Sanitary Fittings Manufacturer India | Tri-Clamp DIN 11851 | Yogh Infra',
  'SS/Carbon Steel 316L Dairy & Sanitary Fittings - Tri-Clamp, DIN 11851, SMS. Electropolished Ra 0.4 micron. 3-A, FDA compliant. YOGH INFRA, Ahmedabad.'
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  short_description = EXCLUDED.short_description,
  full_description = EXCLUDED.full_description,
  specifications = EXCLUDED.specifications,
  material_grades = EXCLUDED.material_grades,
  types_available = EXCLUDED.types_available,
  standards = EXCLUDED.standards,
  size_range = EXCLUDED.size_range,
  pressure_class = EXCLUDED.pressure_class,
  is_published = EXCLUDED.is_published,
  meta_title = EXCLUDED.meta_title,
  meta_description = EXCLUDED.meta_description;

-- ============================================================
-- Verify all seeded products
-- ============================================================
SELECT 
  sort_order,
  name,
  slug,
  is_published,
  is_featured,
  jsonb_array_length(material_grades) AS grade_count,
  jsonb_array_length(types_available) AS type_count,
  jsonb_array_length(standards) AS standard_count
FROM public.products 
WHERE slug IN (
  'ss-flanges','butt-weld-fittings','forged-fittings',
  'pipes-and-tubes','fasteners','sheets-plates-coils',
  'instrumentation-fittings','dairy-fittings'
)
ORDER BY sort_order ASC;
-- ============================================================
-- YOGH INFRA -- Pending Products Import
-- ============================================================

INSERT INTO products (
    name, 
    slug, 
    category, 
    short_description, 
    full_description, 
    specifications, 
    material_grades, 
    types_available, 
    standards, 
    meta_title, 
    meta_description, 
    keywords,
    is_published,
    sort_order
) VALUES
-- ==========================================
-- FLANGES
-- ==========================================
(
    'Plate Flange (PL)', 'plate-flange', 'flanges',
    'Flat circular steel plates used to seal the end of pipe systems.',
    'Plate flanges (PL) are widely used in lower pressure and temperature applications. They slip over the pipe and are welded inside and out to provide sufficient strength and prevent leakage.',
    '[]',
    '["SS/Carbon Steel 304", "SS/Carbon Steel 316L", "Carbon Steel", "Duplex"]'::jsonb,
    '["Plate"]'::jsonb,
    '["ASME B16.5", "EN 1092-1", "DIN"]'::jsonb,
    'Plate Flange Manufacturer | SS/Carbon Steel Plate Flanges',
    'Premium quality stainless steel/carbon steel plate flanges for low-pressure piping systems.',
    '[]', true, 10
),
(
    'Lap Joint Flange (LJ)', 'lap-joint-flange', 'flanges',
    'Used with stub ends, lap joint flanges slide directly over the pipe for easy alignment.',
    'Lap joint flanges are primarily used in piping systems that require frequent dismantling for inspection and cleaning. Because the flange can rotate freely over the stub end, bolting alignment is greatly simplified.',
    '[]',
    '["SS/Carbon Steel 304", "SS/Carbon Steel 316L", "Alloy Steel"]'::jsonb,
    '["Lap Joint"]'::jsonb,
    '["ASME B16.5"]'::jsonb,
    'Lap Joint Flange Manufacturer | LJ Flanges',
    'High-quality Lap Joint Flanges for easy bolt alignment and frequent dismantling.',
    '[]', true, 10
),
(
    'Welding Neck Flange (WN)', 'welding-neck-flange', 'flanges',
    'Engineered for severe, high-pressure, and high-temperature service conditions.',
    'Welding Neck Flanges feature a long tapered hub that provides an important reinforcement for use in several applications involving high pressures, sub-zero and/or elevated temperatures. The smooth transition from flange thickness to pipe wall thickness prevents stress concentration.',
    '[]',
    '["SS/Carbon Steel 304/304L", "SS/Carbon Steel 316/316L", "Duplex 2205", "Super Duplex"]'::jsonb,
    '["Weld Neck"]'::jsonb,
    '["ASME B16.5", "ASME B16.47"]'::jsonb,
    'Welding Neck Flange | WN Flanges Manufacturer',
    'High-pressure Welding Neck Flanges manufactured to ASME B16.5 standards.',
    '[]', true, 10
),
(
    'Threaded Flange (TH)', 'threaded-flange', 'flanges',
    'Flanges with internal threads for quick assembly without welding.',
    'Threaded flanges can be attached to the pipe without welding, making them ideal for highly explosive environments or systems where welding is not permitted. Usually restricted to lower pressure and smaller pipe sizes.',
    '[]',
    '["SS/Carbon Steel 304", "SS/Carbon Steel 316L", "Carbon Steel"]'::jsonb,
    '["Threaded"]'::jsonb,
    '["ASME B16.5"]'::jsonb,
    'Threaded Flange Manufacturer | TH Flanges',
    'Stainless steel threaded flanges for safe, weld-free piping connections.',
    '[]', true, 10
),
(
    'Blind Flange (BL)', 'blind-flange', 'flanges',
    'Solid flanges used to seal the ends of piping systems or pressure vessel openings.',
    'Blind flanges are manufactured without a bore and are used to blank off the ends of piping, valves, and pressure vessel openings. From the standpoint of internal pressure and bolt loading, blind flanges are the most highly stressed flange types.',
    '[]',
    '["SS/Carbon Steel 304", "SS/Carbon Steel 316L", "Inconel", "Monel"]'::jsonb,
    '["Blind"]'::jsonb,
    '["ASME B16.5", "EN 1092-1"]'::jsonb,
    'Blind Flange Manufacturer | SS/Carbon Steel Blind Flanges',
    'Heavy-duty blind flanges for sealing high-pressure pipelines and vessels.',
    '[]', true, 10
),
(
    'Tube Sheet Flange (TS)', 'tube-sheet-flange', 'flanges',
    'Precision-drilled circular plates used as structural components in heat exchangers.',
    'Tube sheets hold tubes in place within heat exchangers and boilers. They are highly customized and precision-machined to ensure perfect tube-to-tubesheet joints and withstand massive pressure differentials.',
    '[]',
    '["SS/Carbon Steel 316L", "Duplex", "Titanium"]'::jsonb,
    '["Tube Sheet"]'::jsonb,
    '["TEMA", "ASME"]'::jsonb,
    'Tube Sheet Flange | Heat Exchanger Components',
    'Precision-machined Tube Sheet flanges for heat exchangers and pressure vessels.',
    '[]', true, 10
),
(
    'Ring Type Joint Flange (RTJ)', 'ring-type-joint-flange', 'flanges',
    'Flanges with specialized grooves designed for high-pressure, high-temperature leak-proof seals.',
    'RTJ flanges feature a machined groove into which a metal ring gasket rests. As the flange bolts are tightened, the gasket is compressed, creating a highly reliable metal-to-metal seal ideal for severe refinery and petrochemical services.',
    '[]',
    '["SS/Carbon Steel 316L", "Duplex 2205", "Carbon Steel"]'::jsonb,
    '["RTJ Facing"]'::jsonb,
    '["ASME B16.5"]'::jsonb,
    'RTJ Flange Manufacturer | Ring Type Joint',
    'High-pressure Ring Type Joint (RTJ) flanges for critical petrochemical applications.',
    '[]', true, 10
),
(
    'Orifice Flange (OF)', 'orifice-flange', 'flanges',
    'Specialized flanges equipped with pressure tapings for measuring fluid flow.',
    'Orifice flanges are used in conjunction with orifice meters for measuring the flow rate of liquids or gases in pipelines. Pairs of pressure "tappings" are machined directly into the flange, eliminating the need for separate orifice carriers.',
    '[]',
    '["SS/Carbon Steel 304", "SS/Carbon Steel 316L"]'::jsonb,
    '["Orifice"]'::jsonb,
    '["ASME B16.36"]'::jsonb,
    'Orifice Flange Manufacturer | Flow Measurement',
    'Orifice flanges with precision pressure tappings for flow metering systems.',
    '[]', true, 10
),
(
    'Spectacle Blind (SB)', 'spectacle-blind', 'flanges',
    'Reversible safety devices used to positively isolate sections of a pipeline.',
    'Also known as figure-8 blanks, spectacle blinds consist of a solid ring and a hollow ring connected by a web. They can be rotated to completely block flow (solid side) or allow full flow (hollow side) during maintenance.',
    '[]',
    '["SS/Carbon Steel 316L", "Carbon Steel"]'::jsonb,
    '["Spectacle Blind", "Spade", "Spacer"]'::jsonb,
    '["ASME B16.48"]'::jsonb,
    'Spectacle Blind | Figure 8 Blank Flange',
    'Spectacle blinds and figure-8 blanks for positive pipeline isolation.',
    '[]', true, 10
),
(
    'Orifice Plate (OP)', 'orifice-plate', 'flanges',
    'Precision-bored thin plates used for flow measurement or flow restriction.',
    'Inserted between orifice flanges, the orifice plate restricts flow to create a measurable pressure drop proportional to the flow rate. Manufactured with extreme precision to ensure accurate metering.',
    '[]',
    '["SS/Carbon Steel 316L", "Monel 400", "Hastelloy C276"]'::jsonb,
    '["Orifice Plate"]'::jsonb,
    '["ISO 5167", "ASME MFC-3M"]'::jsonb,
    'Orifice Plate Manufacturer | Flow Restriction',
    'Precision-machined orifice plates for accurate flow metering and restriction.',
    '[]', true, 10
),

-- ==========================================
-- BUTT WELD FITTINGS
-- ==========================================
(
    'Butt Weld 45° Elbow', 'butt-weld-45-elbow', 'butt-weld-fittings',
    'Changes the direction of fluid flow by 45 degrees with minimum friction.',
    'Butt weld 45° elbows are used in piping systems to change the direction of flow by 45 degrees. They provide a smooth inner surface, resulting in less pressure drop and minimal turbulence.',
    '[]',
    '["SS/Carbon Steel 304", "SS/Carbon Steel 316L", "Duplex"]'::jsonb,
    '["Seamless", "Welded"]'::jsonb,
    '["ASME B16.9"]'::jsonb,
    'Butt Weld 45 Degree Elbow | SS/Carbon Steel Fittings',
    'High-quality seamless and welded 45-degree butt weld elbows.',
    '[]', true, 20
),
(
    'Butt Weld 180° Elbow', 'butt-weld-180-elbow', 'butt-weld-fittings',
    'U-bend fittings used to completely reverse the direction of fluid flow.',
    'Commonly referred to as return bends, 180° elbows are frequently used in heat exchanger coils, vent systems, and specialized pipeline routing to completely reverse flow direction in a compact space.',
    '[]',
    '["SS/Carbon Steel 304L", "SS/Carbon Steel 316L"]'::jsonb,
    '["Seamless", "Welded"]'::jsonb,
    '["ASME B16.9"]'::jsonb,
    'Butt Weld 180 Degree Elbow | Return Bend',
    'Stainless steel 180-degree return bends and butt weld elbows for heat exchangers.',
    '[]', true, 20
),
(
    'Butt Weld Equal Tee', 'butt-weld-equal-tee', 'butt-weld-fittings',
    'T-shaped fittings used to split or combine fluid flow equally.',
    'Equal tees feature a main run and a branch of the exact same diameter. They are used to distribute flow equally in two directions or combine two streams into one.',
    '[]',
    '["SS/Carbon Steel 304L", "SS/Carbon Steel 316L", "Super Duplex"]'::jsonb,
    '["Seamless", "Welded"]'::jsonb,
    '["ASME B16.9"]'::jsonb,
    'Butt Weld Equal Tee | SS/Carbon Steel Pipe Tee',
    'Seamless and ERW stainless steel/carbon steel equal tees for reliable pipeline branching.',
    '[]', true, 20
),
(
    'Butt Weld Reducing Tee', 'butt-weld-reducing-tee', 'butt-weld-fittings',
    'Tees with a smaller branch diameter for distributing flow to smaller pipes.',
    'Reducing tees feature a branch port that is smaller than the main run ports. This allows for direct connection of a smaller pipe to the main header without needing an additional reducer fitting.',
    '[]',
    '["SS/Carbon Steel 304L", "SS/Carbon Steel 316L", "Carbon Steel"]'::jsonb,
    '["Seamless", "Welded"]'::jsonb,
    '["ASME B16.9"]'::jsonb,
    'Butt Weld Reducing Tee | Branch Fitting',
    'High-quality butt weld reducing tees for connecting different pipe sizes.',
    '[]', true, 20
),
(
    'Butt Weld Equal Cross', 'butt-weld-equal-cross', 'butt-weld-fittings',
    'Four-way fittings used to split flow into three directions.',
    'Equal crosses have one inlet and three outlets (or three inlets and one outlet) all of the same diameter. They are used in fire sprinkler systems and complex header manifolds.',
    '[]',
    '["SS/Carbon Steel 316L", "Duplex"]'::jsonb,
    '["Seamless", "Welded"]'::jsonb,
    '["ASME B16.9"]'::jsonb,
    'Butt Weld Equal Cross | 4-Way Pipe Fitting',
    'Stainless steel equal crosses for 4-way pipeline distribution systems.',
    '[]', true, 20
),
(
    'Butt Weld Reducing Cross', 'butt-weld-reducing-cross', 'butt-weld-fittings',
    'Four-way fittings with smaller branch outlets.',
    'Reducing crosses function identically to equal crosses, but the two branch outlets have a smaller diameter than the main run, allowing integration of smaller lines into the main header.',
    '[]',
    '["SS/Carbon Steel 316L"]'::jsonb,
    '["Seamless", "Welded"]'::jsonb,
    '["ASME B16.9"]'::jsonb,
    'Butt Weld Reducing Cross | SS/Carbon Steel Pipe Cross',
    'Seamless reducing crosses for complex piping manifolds and headers.',
    '[]', true, 20
),
(
    'Butt Weld Concentric Reducer', 'butt-weld-concentric-reducer', 'butt-weld-fittings',
    'Cone-shaped fittings used to transition between pipe sizes while maintaining a central axis.',
    'Concentric reducers join two pipes of different diameters on the same central axis. They are generally used in vertical piping systems or where the build-up of gas or liquid is not a concern.',
    '[]',
    '["SS/Carbon Steel 304L", "SS/Carbon Steel 316L", "Alloy Steel"]'::jsonb,
    '["Seamless", "Welded"]'::jsonb,
    '["ASME B16.9"]'::jsonb,
    'Butt Weld Concentric Reducer | Pipe Reducer',
    'Stainless steel concentric reducers for inline pipe size transitions.',
    '[]', true, 20
),
(
    'Butt Weld Eccentric Reducer', 'butt-weld-eccentric-reducer', 'butt-weld-fittings',
    'Reducers with an offset center to maintain a flat bottom or top pipe profile.',
    'Eccentric reducers have an asymmetrical shape that keeps one side of the pipe straight (usually the bottom). This prevents the pooling of liquids or trapping of gas bubbles, making them essential for horizontal pump suction lines.',
    '[]',
    '["SS/Carbon Steel 304L", "SS/Carbon Steel 316L", "Duplex 2205"]'::jsonb,
    '["Seamless", "Welded"]'::jsonb,
    '["ASME B16.9"]'::jsonb,
    'Butt Weld Eccentric Reducer | Pump Suction Fitting',
    'Eccentric reducers designed to prevent cavitation in pump suction lines.',
    '[]', true, 20
),
(
    'Butt Weld Cap', 'butt-weld-cap', 'butt-weld-fittings',
    'Hemispherical or semi-ellipsoidal end caps used to permanently seal a pipe end.',
    'Pipe caps are welded directly to the end of a pipe to act as a permanent dead-end. They are designed to withstand the full pressure rating of the corresponding pipe schedule.',
    '[]',
    '["SS/Carbon Steel 304L", "SS/Carbon Steel 316L"]'::jsonb,
    '["Seamless"]'::jsonb,
    '["ASME B16.9"]'::jsonb,
    'Butt Weld Pipe Cap | End Cap Manufacturer',
    'High-pressure seamless stainless steel/carbon steel end caps for pipeline termination.',
    '[]', true, 20
),
(
    'Lap Joint Stub End', 'lap-joint-stub-end', 'stub-ends',
    'Used in combination with lap joint flanges to create a flanged connection.',
    'Stub ends are welded directly to the pipe, while a backing lap joint flange rotates freely around it. This is highly cost-effective for exotic materials, as the backing flange can be made of cheaper carbon steel while the wetted stub end is stainless steel/carbon steel.',
    '[]',
    '["SS/Carbon Steel 316L", "Duplex", "Titanium"]'::jsonb,
    '["Seamless", "Welded"]'::jsonb,
    '["ASME B16.9", "MSS SP-43"]'::jsonb,
    'Lap Joint Stub End | MSS SP-43 Type A/B',
    'Premium quality short and long pattern stub ends for lap joint flange connections.',
    '[]', true, 30
),

-- ==========================================
-- FORGED FITTINGS
-- ==========================================
(
    'Socket Weld 90° Elbow', 'socket-weld-90-elbow', 'forged-fittings',
    'High-pressure forged 90-degree elbows with socket weld ends.',
    'Socket weld 90° elbows feature recessed sockets into which the pipe is inserted before fillet welding. They provide excellent structural strength and are used primarily for small-bore (under 2 inch) high-pressure piping.',
    '[]',
    '["SS/Carbon Steel 316/316L", "A105 Carbon Steel", "Alloy Steel"]'::jsonb,
    '["Forged"]'::jsonb,
    '["ASME B16.11"]'::jsonb,
    'Socket Weld 90 Degree Elbow | Forged Fittings',
    'Class 3000 and 6000 socket weld 90-degree elbows for high-pressure systems.',
    '[]', true, 40
),
(
    'Socket Weld 45° Elbow', 'socket-weld-45-elbow', 'forged-fittings',
    'High-pressure forged 45-degree elbows with socket weld ends.',
    'Similar to the 90-degree version but provides a 45-degree change in flow direction for high-pressure, small-diameter piping systems.',
    '[]',
    '["SS/Carbon Steel 316/316L", "A105 Carbon Steel"]'::jsonb,
    '["Forged"]'::jsonb,
    '["ASME B16.11"]'::jsonb,
    'Socket Weld 45 Degree Elbow | SW Fittings',
    'Forged stainless steel/carbon steel socket weld 45-degree elbows.',
    '[]', true, 40
),
(
    'Socket Weld Equal Tee', 'socket-weld-equal-tee', 'forged-fittings',
    'Forged tees with socket weld ends for branching high-pressure lines.',
    'Used to split small-bore pipelines equally at 90 degrees. The socket weld design allows for quick alignment and strong fillet welds.',
    '[]',
    '["SS/Carbon Steel 316/316L", "Duplex 2205"]'::jsonb,
    '["Forged"]'::jsonb,
    '["ASME B16.11"]'::jsonb,
    'Socket Weld Equal Tee | Forged Tee Manufacturer',
    'Class 3000 socket weld equal tees for rigorous high-pressure industrial applications.',
    '[]', true, 40
),
(
    'Socket Weld Reducing Tee', 'socket-weld-reducing-tee', 'forged-fittings',
    'Forged tees with a smaller socket weld branch port.',
    'Allows branching off a high-pressure main line to a smaller diameter line without requiring additional reducing inserts.',
    '[]',
    '["SS/Carbon Steel 316L", "A105"]'::jsonb,
    '["Forged"]'::jsonb,
    '["ASME B16.11"]'::jsonb,
    'Socket Weld Reducing Tee | SW Branch Fitting',
    'Forged reducing tees for compact, high-pressure branch connections.',
    '[]', true, 40
),
(
    'Socket Weld Equal Cross', 'socket-weld-equal-cross', 'forged-fittings',
    'Forged 4-way cross fittings with socket weld ends.',
    'Used for manifold and distribution applications in instrumentation and high-pressure hydraulic lines.',
    '[]',
    '["SS/Carbon Steel 316/316L"]'::jsonb,
    '["Forged"]'::jsonb,
    '["ASME B16.11"]'::jsonb,
    'Socket Weld Cross | Forged 4-Way Fitting',
    'High-strength forged socket weld crosses for hydraulic and instrumentation lines.',
    '[]', true, 40
),
(
    'Socket Weld Reducer', 'socket-weld-reducer', 'forged-fittings',
    'Forged reducing inserts for transitioning pipe sizes in socket weld systems.',
    'These inserts (Type 1 and Type 2) are used inside standard socket weld fittings to reduce the port size, acting as a compact reducer.',
    '[]',
    '["SS/Carbon Steel 316L", "A105"]'::jsonb,
    '["Forged Insert"]'::jsonb,
    '["MSS SP-79", "ASME B16.11"]'::jsonb,
    'Socket Weld Reducer Insert | SW Reducer',
    'Forged socket weld reducing inserts per MSS SP-79 standards.',
    '[]', true, 40
),
(
    'Socket Weld Cap', 'socket-weld-cap', 'forged-fittings',
    'Forged end caps to seal small-bore pipe ends.',
    'The pipe is inserted into the cap socket and fillet welded, providing a permanent and highly secure termination for high-pressure lines.',
    '[]',
    '["SS/Carbon Steel 316/316L"]'::jsonb,
    '["Forged"]'::jsonb,
    '["ASME B16.11"]'::jsonb,
    'Socket Weld Pipe Cap | SW End Cap',
    'Class 3000 and 6000 socket weld end caps for pipeline termination.',
    '[]', true, 40
),
(
    'Socket Weld Coupling', 'socket-weld-coupling', 'forged-fittings',
    'Forged couplings used to join two pipes in a straight line.',
    'Available as full couplings (connecting two pipes) or half couplings (welded directly to a vessel or header to act as a branch connection).',
    '[]',
    '["SS/Carbon Steel 316L", "Duplex", "A105"]'::jsonb,
    '["Forged"]'::jsonb,
    '["ASME B16.11"]'::jsonb,
    'Socket Weld Coupling | Full & Half Couplings',
    'Forged socket weld full and half couplings for high-pressure piping.',
    '[]', true, 40
),
(
    'Socket Weld Union', 'socket-weld-union', 'forged-fittings',
    'Three-piece forged fittings allowing for easy pipeline disconnection.',
    'Unlike couplings which are permanently welded to both pipes, a union contains a threaded nut that can be unscrewed, allowing the pipeline to be broken apart for maintenance without cutting.',
    '[]',
    '["SS/Carbon Steel 316/316L", "A105"]'::jsonb,
    '["Forged"]'::jsonb,
    '["MSS SP-83"]'::jsonb,
    'Socket Weld Union | Forged Pipe Union',
    'High-pressure socket weld unions per MSS SP-83 for maintainable piping systems.',
    '[]', true, 40
),
(
    'Threaded 90° Elbow', 'threaded-90-elbow', 'forged-fittings',
    'Forged 90-degree elbows with internal female threads.',
    'Used for high-pressure lines where welding is prohibited or impossible. Provides a 90-degree flow change with a secure threaded connection.',
    '[]',
    '["SS/Carbon Steel 316/316L", "Carbon Steel"]'::jsonb,
    '["Forged"]'::jsonb,
    '["ASME B16.11"]'::jsonb,
    'Threaded 90 Degree Elbow | Screwed Elbow',
    'Forged threaded 90-degree elbows for weld-free high-pressure piping.',
    '[]', true, 40
),
(
    'Threaded Equal Tee', 'threaded-equal-tee', 'forged-fittings',
    'Forged T-shaped fittings with internal threads.',
    'Provides equal branching in high-pressure threaded piping systems. Easy to install and dismantle.',
    '[]',
    '["SS/Carbon Steel 316L", "A105"]'::jsonb,
    '["Forged"]'::jsonb,
    '["ASME B16.11"]'::jsonb,
    'Threaded Equal Tee | Screwed Pipe Tee',
    'Class 3000 threaded equal tees for reliable, weld-free branching.',
    '[]', true, 40
),
(
    'Threaded Coupling', 'threaded-coupling', 'forged-fittings',
    'Forged female-threaded cylinders used to connect two threaded pipes.',
    'Available in full couplings to join two pipes, and half couplings for branch tap connections.',
    '[]',
    '["SS/Carbon Steel 316L", "Duplex"]'::jsonb,
    '["Forged"]'::jsonb,
    '["ASME B16.11"]'::jsonb,
    'Threaded Coupling | Screwed Full & Half Coupling',
    'Forged threaded full and half couplings for high-pressure NPT systems.',
    '[]', true, 40
),
(
    'Threaded Bushing', 'threaded-bushing', 'forged-fittings',
    'Hex or flush-type bushings used to reduce the size of a female threaded opening.',
    'Bushings have male threads on the outside and smaller female threads on the inside, serving as a compact reducer for threaded connections.',
    '[]',
    '["SS/Carbon Steel 316L", "A105"]'::jsonb,
    '["Forged"]'::jsonb,
    '["ASME B16.11"]'::jsonb,
    'Threaded Bushing | Hex Bushing Manufacturer',
    'Precision machined hex and flush threaded bushings for pipe size reduction.',
    '[]', true, 40
),
(
    'Threaded Union', 'threaded-union', 'forged-fittings',
    'Three-piece threaded fittings for easy disconnection of pipes.',
    'Provides a secure, high-pressure seal that can be easily unscrewed for maintenance, without rotating the attached pipes.',
    '[]',
    '["SS/Carbon Steel 316L"]'::jsonb,
    '["Forged"]'::jsonb,
    '["MSS SP-83"]'::jsonb,
    'Threaded Union | Screwed Pipe Union',
    'Class 3000 threaded unions for easily maintainable high-pressure systems.',
    '[]', true, 40
),
(
    'Hex Head Plug', 'hex-head-plug', 'forged-fittings',
    'Solid forged plugs with male threads and a hexagonal head.',
    'Used to temporarily or permanently seal off the end of a female threaded fitting or valve port. The hex head allows for easy tightening with a wrench.',
    '[]',
    '["SS/Carbon Steel 316L", "Carbon Steel"]'::jsonb,
    '["Forged"]'::jsonb,
    '["ASME B16.11"]'::jsonb,
    'Hex Head Plug | Threaded Pipe Plug',
    'Forged hex head plugs for sealing high-pressure threaded ports.',
    '[]', true, 40
),

-- ==========================================
-- OLETS
-- ==========================================
(
    'Weldolet', 'weldolet', 'olets',
    'The most common branch connection, providing a butt-weld connection to the branch pipe.',
    'Weldolets are welded to the run pipe and provide a beveled end to butt-weld the branch pipe. They provide full reinforcement to the branch hole and minimize stress concentrations.',
    '[]',
    '["SS/Carbon Steel 316L", "A105", "Duplex"]'::jsonb,
    '["Forged Branch"]'::jsonb,
    '["MSS SP-97"]'::jsonb,
    'Weldolet Manufacturer | MSS SP-97 Branch Connection',
    'Forged weldolets for high-integrity, reinforced butt-weld branch connections.',
    '[]', true, 50
),
(
    'Sockolet', 'sockolet', 'olets',
    'Branch connections providing a socket-weld port for the branch pipe.',
    'Sockolets are welded to the run pipe and provide a recessed socket for inserting and fillet welding a small-bore branch pipe (typically under 2 inches).',
    '[]',
    '["SS/Carbon Steel 316L", "A105"]'::jsonb,
    '["Forged Branch"]'::jsonb,
    '["MSS SP-97"]'::jsonb,
    'Sockolet Manufacturer | Socket Weld Olet',
    'Class 3000 and 6000 sockolets for reliable small-bore branch connections.',
    '[]', true, 50
),
(
    'Threadolet', 'threadolet', 'olets',
    'Branch connections providing a female threaded port for the branch pipe.',
    'Threadolets are welded to the main run pipe and feature an internal NPT or BSPT thread, allowing quick, weld-free attachment of instruments or small-bore branch pipes.',
    '[]',
    '["SS/Carbon Steel 316L", "Alloy Steel"]'::jsonb,
    '["Forged Branch"]'::jsonb,
    '["MSS SP-97"]'::jsonb,
    'Threadolet Manufacturer | Threaded Branch Connection',
    'Forged threadolets for weld-free instrument and small-bore branch tapings.',
    '[]', true, 50
),

-- ==========================================
-- VALVES
-- ==========================================
(
    'Gate Valve', 'gate-valve', 'valves',
    'Linear motion valves used to completely start or stop fluid flow.',
    'Gate valves operate by lifting a rectangular or circular gate out of the path of the fluid. They offer very little resistance to flow when fully open and are ideal for isolation (on/off) applications rather than flow regulation.',
    '[]',
    '["SS/Carbon Steel 316 (CF8M)", "WCB Carbon Steel", "Duplex"]'::jsonb,
    '["Cast", "Forged"]'::jsonb,
    '["API 600", "API 602", "ASME B16.34"]'::jsonb,
    'Gate Valve Manufacturer | SS/Carbon Steel Industrial Valves',
    'High-performance API 600 / 602 gate valves for absolute flow isolation.',
    '[]', true, 60
),
(
    'Globe Valve', 'globe-valve', 'valves',
    'Linear motion valves designed specifically for regulating and throttling flow.',
    'Unlike gate valves, globe valves force the fluid to change direction through an S-shaped pathway. This causes higher pressure drop but provides excellent flow control and throttling capabilities without damaging the valve seat.',
    '[]',
    '["SS/Carbon Steel 316 (CF8M)", "WCB Carbon Steel"]'::jsonb,
    '["Cast", "Forged"]'::jsonb,
    '["BS 1873", "API 602"]'::jsonb,
    'Globe Valve Manufacturer | Flow Throttling Valves',
    'Precision globe valves designed for accurate flow regulation and throttling.',
    '[]', true, 60
),
(
    'Check Valve (Non-Return Valve)', 'check-valve', 'valves',
    'Automatic valves designed to allow flow in only one direction and prevent backflow.',
    'Check valves operate automatically using the flow and pressure of the fluid. We manufacture swing check, lift check, and dual plate check valves to protect pumps and compressors from reverse flow damage.',
    '[]',
    '["SS/Carbon Steel 316 (CF8M)", "WCB", "Bronze"]'::jsonb,
    '["Cast", "Forged"]'::jsonb,
    '["API 594", "BS 1868"]'::jsonb,
    'Check Valve Manufacturer | Non Return Valves (NRV)',
    'Reliable check valves and NRVs to prevent backflow and protect critical equipment.',
    '[]', true, 60
),
(
    'Ball Valve', 'ball-valve', 'valves',
    'Quarter-turn rotary valves using a hollow, perforated ball to control flow.',
    'Ball valves provide quick, tight shut-off with a simple 90-degree turn of the handle. They are incredibly durable, providing bubble-tight sealing even after years of disuse, making them excellent for isolation and control.',
    '[]',
    '["SS/Carbon Steel 316 (CF8M)", "Carbon Steel"]'::jsonb,
    '["Floating Ball", "Trunnion Mounted"]'::jsonb,
    '["API 6D", "ISO 17292"]'::jsonb,
    'Ball Valve Manufacturer | Industrial SS/Carbon Steel Ball Valves',
    'High-performance floating and trunnion-mounted ball valves for zero-leakage isolation.',
    '[]', true, 60
),

-- ==========================================
-- PIPES AND TUBES
-- ==========================================
(
    'Seamless Steel Pipe', 'seamless-steel-pipe', 'pipes-and-tubes',
    'Manufactured without a weld seam for superior pressure resistance and uniformity.',
    'Seamless pipes are extruded from a solid steel billet, resulting in a pipe with no longitudinal weld seam. This makes them significantly stronger and more reliable under extreme pressures, temperatures, and corrosive environments.',
    '[]',
    '["SS/Carbon Steel 304/304L", "SS/Carbon Steel 316/316L", "Carbon Steel (A106)"]'::jsonb,
    '["Seamless (SMLS)"]'::jsonb,
    '["ASTM A312", "ASTM A106", "API 5L"]'::jsonb,
    'Seamless Steel Pipe Manufacturer | High Pressure Tubes',
    'Premium quality seamless stainless and carbon steel pipes for critical pressure applications.',
    '[]', true, 70
),
(
    'ERW Steel Pipe', 'erw-steel-pipe', 'pipes-and-tubes',
    'Electric Resistance Welded pipes manufactured from steel coils.',
    'ERW pipes are formed by rolling a strip of steel into a tube and welding the edges using electric resistance. They provide excellent dimensional accuracy and are highly cost-effective for low to medium pressure applications.',
    '[]',
    '["Carbon Steel (API 5L Gr.B)", "SS/Carbon Steel 304"]'::jsonb,
    '["Welded (ERW)"]'::jsonb,
    '["ASTM A53", "API 5L"]'::jsonb,
    'ERW Steel Pipe Supplier | Welded Pipes',
    'High-quality ERW (Electric Resistance Welded) steel pipes for structural and fluid transport.',
    '[]', true, 70
);
-- Schema creation and policies are already handled by 001_initial_schema.sql

-- =============================================
-- INSERT POST 1
-- =============================================
INSERT INTO posts (
  slug,
  title,
  excerpt,
  content,
  author,
  published,
  meta_title,
  meta_description,
  cover_image
) VALUES (
  'ss-304-vs-ss-316l-pipe-fittings-grade-selection-guide',

  'SS/Carbon Steel 304 vs SS/Carbon Steel 316L Pipe Fittings: Complete Grade Selection Guide for Engineers',

  'Choosing the wrong stainless steel/carbon steel grade costs money, causes failures, and risks shutdowns. This definitive guide explains when to use SS/Carbon Steel 304, SS/Carbon Steel 316, SS/Carbon Steel 316L, and Duplex steel in pipe fittings — with real application examples from pharma, oil & gas, and chemical industries.',

  '# SS/Carbon Steel 304 vs SS/Carbon Steel 316L Pipe Fittings: Complete Grade Selection Guide for Engineers

**Published by YOGH INFRA, Ahmedabad | Technical Resource**

---

The single most common mistake engineers make when specifying stainless steel/carbon steel pipe fittings is treating grade selection as an afterthought. They pick SS/Carbon Steel 304 because it is cheaper, or SS/Carbon Steel 316L because it "sounds better" — without understanding why one grade outperforms the other in specific environments. This guide eliminates that guesswork.

At YOGH INFRA, we manufacture and export SS/Carbon Steel pipe fittings, flanges, and forged components from Ahmedabad to 30+ countries. Every week, our technical team answers the same question from procurement engineers across India, UAE, Singapore, and the UK: *"Which grade should I specify for this application?"*

This article gives you the engineering answer — clearly, without jargon.

---

## What Makes SS/Carbon Steel 304, SS/Carbon Steel 316, and SS/Carbon Steel 316L Different?

All three grades are austenitic stainless steel/carbon steels — they share the same face-centred cubic crystal structure, non-magnetic properties (when annealed), and good ductility. The differences come down to chemical composition.

### SS/Carbon Steel 304 — The Universal Grade

SS/Carbon Steel 304 contains approximately 18% chromium and 8% nickel. This is why it is also called the "18/8" grade. The chromium forms a passive oxide layer on the surface that resists oxidation and moderate corrosion.

**Chemical composition (ASTM A182):**
- Carbon: max 0.08%
- Chromium: 18.0–20.0%
- Nickel: 8.0–10.5%
- Molybdenum: None

SS/Carbon Steel 304 is the workhorse of the stainless steel/carbon steel industry. It handles most clean water systems, food and beverage processing lines, general chemical storage, dairy equipment, and architectural applications perfectly well. In India, the majority of hospital furniture, food processing equipment, and pharmaceutical vessel exteriors use SS/Carbon Steel 304.

### SS/Carbon Steel 316 — The Molybdenum Upgrade

SS/Carbon Steel 316 adds 2–3% molybdenum to the SS/Carbon Steel 304 formula. This single addition dramatically changes performance in aggressive environments. Molybdenum stabilises the passive oxide layer against chloride attack — the primary cause of pitting corrosion in stainless steel/carbon steel.

**Chemical composition (ASTM A182):**
- Carbon: max 0.08%
- Chromium: 16.0–18.0%
- Nickel: 10.0–14.0%
- Molybdenum: 2.0–3.0%

The practical result: SS/Carbon Steel 316 pipe fittings can handle seawater, marine atmospheres, chlorinated cleaning agents, dilute hydrochloric acid, sulphuric acid, and phosphoric acid — environments where SS/Carbon Steel 304 would pit and fail within months.

### SS/Carbon Steel 316L — The Weld-Safe Version

The "L" in SS/Carbon Steel 316L stands for Low carbon. The maximum carbon content drops from 0.08% to 0.03%. This matters because carbon causes a phenomenon called **sensitisation** during welding — carbon migrates to grain boundaries and forms chromium carbide, depleting the chromium available to form the protective oxide layer. The result is intergranular corrosion at weld joints.

By reducing carbon below 0.03%, SS/Carbon Steel 316L virtually eliminates sensitisation risk. This makes SS/Carbon Steel 316L the mandatory choice for any application involving site welding, multi-pass welding, or welded assemblies that cannot be solution-annealed after fabrication.

**In practice:** In India, pharmaceutical plants, dairy processing lines, and chemical reactors almost universally specify SS/Carbon Steel 316L for all welded pipe fittings and flanges. The additional cost over SS/Carbon Steel 316 is negligible compared to the risk of weld zone corrosion failures.

---

## Head-to-Head Comparison Table

| Property | SS/Carbon Steel 304 | SS/Carbon Steel 316 | SS/Carbon Steel 316L |
|---|---|---|---|
| Chromium % | 18–20 | 16–18 | 16–18 |
| Nickel % | 8–10.5 | 10–14 | 10–14 |
| Molybdenum % | None | 2–3 | 2–3 |
| Carbon % max | 0.08 | 0.08 | **0.03** |
| Corrosion resistance | Good | Excellent | Excellent |
| Chloride resistance | Moderate | High | High |
| Weldability | Good | Good | **Excellent** |
| Sensitisation risk | Low | Low | **None** |
| Cost (relative) | ₹ | ₹₹ | ₹₹ |
| ASTM Forged Fittings | A182 F304 | A182 F316 | A182 F316L |
| ASTM Butt Weld | A403 WP304 | A403 WP316 | A403 WP316L |

---

## Industry-by-Industry Selection Guide

### Pharmaceutical Industry (India — Dahej, Ankleshwar, Vapi)

**Specify: SS/Carbon Steel 316L for all process pipe fittings, flanges, and valves**

Pharmaceutical manufacturing requires high-purity piping. Clean-In-Place (CIP) and Sterilisation-In-Place (SIP) systems use hot caustic solutions and steam — both of which attack SS/Carbon Steel 304 over time. More critically, CIP chemicals often contain chlorinated compounds that cause chloride pitting in SS/Carbon Steel 304.

SS/Carbon Steel 316L is mandated by cGMP guidelines for product contact surfaces. The low carbon content ensures no contamination from sensitised weld zones, which is critical for injectable and API manufacturing lines.

*YOGH INFRA supplies SS/Carbon Steel 316L butt weld fittings, flanges, and forged fittings to several pharmaceutical SEZs in Gujarat, including Dahej and Jambusar.*

### Chemical Industry (Gujarat — Ankleshwar, Nandesari, Vapi)

**Specify: SS/Carbon Steel 316L for most applications; Duplex 2205 for high-chloride and high-pressure services**

Gujarat''s chemical belt processes everything from acetic acid and caustic soda to chlorine compounds and sulphuric acid. The correct grade depends on the specific chemical and its concentration:

- Dilute sulphuric acid (< 10%): SS/Carbon Steel 316L
- Phosphoric acid: SS/Carbon Steel 316L
- Chlorine compounds or hydrochloric acid: Duplex 2205 or Hastelloy C276
- Acetic acid: SS/Carbon Steel 316L
- Caustic soda: SS/Carbon Steel 304 or SS/Carbon Steel 316L (both perform well)
- Nitric acid: SS/Carbon Steel 304 (316 performs worse in concentrated nitric acid)

### Oil & Gas Industry (ONGC Hazira, Reliance Jamnagar)

**Specify: Duplex 2205 or SS/Carbon Steel 316L depending on service**

For offshore and sour service applications containing hydrogen sulphide and CO₂, duplex stainless steel/carbon steel (UNS S31803) is the preferred choice. SS/Carbon Steel 316L is used for utility services, instrument tubing, and non-sour process lines.

### Dairy & Food Processing (Gujarat — Mehsana, Anand)

**Specify: SS/Carbon Steel 316L for product contact; SS/Carbon Steel 304 for structural and non-contact**

Food-grade piping requires smooth, crevice-free internal surfaces that can withstand CIP chemicals. SS/Carbon Steel 316L is standard for milk lines, fermenter connections, and heat exchanger headers. SS/Carbon Steel 304 is acceptable for water services and structural supports.

### Water Treatment Plants

**Specify: SS/Carbon Steel 304 for clean water; SS/Carbon Steel 316L for brackish or seawater**

Municipal water treatment (chlorination levels < 0.5 ppm) is well handled by SS/Carbon Steel 304. Desalination plants, coastal water treatment, or systems using aggressive chlorinated biocides should use SS/Carbon Steel 316L as the minimum, with Duplex 2205 for high-temperature services.

---

## The 5-Question Grade Selection Checklist

Before specifying any SS/Carbon Steel pipe fitting or flange, answer these five questions:

**1. Is chloride present in the fluid or environment?**
Yes → Use SS/Carbon Steel 316L minimum. High chloride (> 200 ppm) or marine environment → Duplex 2205.

**2. Will any fittings be field welded without post-weld heat treatment?**
Yes → Specify "L" grade (316L, 304L) to prevent sensitisation.

**3. Does the application involve temperature above 400°C?**
Yes → Use SS/Carbon Steel 321 (titanium-stabilised) or SS/Carbon Steel 347 (niobium-stabilised) instead — they handle high-temperature cycling without carbide precipitation.

**4. Is the fluid highly oxidising (concentrated nitric acid)?**
Yes → SS/Carbon Steel 304 or SS/Carbon Steel 310 performs better than SS/Carbon Steel 316 in this specific case.

**5. Is cost the primary constraint with benign environment?**
Yes → SS/Carbon Steel 304 is entirely appropriate and significantly more economical.

---

## Mill Test Certificate: What to Check

When procuring SS/Carbon Steel pipe fittings or flanges, always demand a Mill Test Certificate (MTC). For SS/Carbon Steel 316L, verify:

- Carbon content is listed as ≤ 0.03% (not just "316L" written without test data)
- Molybdenum is between 2.0% and 3.0%
- Heat number is traceable to the original mill
- PMI (Positive Material Identification) test report matches MTC data

At YOGH INFRA, every consignment is dispatched with full MTC traceability, spectroscopy test reports, and dimensional inspection certificates.

---

## Summary: Quick Reference

| Application | Recommended Grade |
|---|---|
| General water, food, structural | SS/Carbon Steel 304 |
| Welded assemblies, general corrosive | SS/Carbon Steel 304L |
| Chemical processing, marine, CIP | SS/Carbon Steel 316L |
| Pharmaceutical process lines | SS/Carbon Steel 316L |
| High temperature > 400°C | SS/Carbon Steel 321 |
| Very high temperature / furnace | SS/Carbon Steel 310 |
| Offshore, high chloride, high pressure | Duplex 2205 |
| Extreme chloride, HCl, seawater high temp | Super Duplex 2507 |
| Hydrochloric acid, strong acids | Hastelloy C276 |

---

## Get the Right Grade for Your Project

YOGH INFRA manufactures and stocks all the grades listed in this guide — from SS/Carbon Steel 304 to Super Duplex 2507 — in butt weld fittings, flanges, forged fittings, pipes, and fasteners. Our technical team in Ahmedabad provides free grade recommendation for your specific application.

**Call us:** +91 9662679224
**Email:** angelmetalalloys@gmail.com
**WhatsApp:** +91 9662679224

*YOGH INFRA, B-820 Sun West Bank, Ahmedabad – 380013, Gujarat, India*',

  'YOGH INFRA — Technical Team',
  true,
  'SS/Carbon Steel 304 vs SS/Carbon Steel 316L Pipe Fittings Grade Selection Guide | Yogh Infra Ahmedabad',
  'Complete engineer''s guide to choosing SS/Carbon Steel 304, SS/Carbon Steel 316, SS/Carbon Steel 316L, or Duplex for pipe fittings and flanges. Industry-specific recommendations for pharma, chemical, oil & gas. By YOGH INFRA, Ahmedabad.',
  'https://res.cloudinary.com/doudwrrwz/image/upload/q_auto/f_auto/v1779702120/Gemini_Generated_Image_6xzswf6xzswf6xzs_r4spwk.png'
) ON CONFLICT (slug) DO UPDATE SET 
  title = EXCLUDED.title,
  excerpt = EXCLUDED.excerpt,
  content = EXCLUDED.content,
  author = EXCLUDED.author,
  published = EXCLUDED.published,
  meta_title = EXCLUDED.meta_title,
  meta_description = EXCLUDED.meta_description,
  cover_image = EXCLUDED.cover_image;

-- =============================================
-- INSERT POST 2
-- =============================================
INSERT INTO posts (
  slug,
  title,
  excerpt,
  content,
  author,
  published,
  meta_title,
  meta_description,
  cover_image
) VALUES (
  'asme-b16-5-flange-pressure-class-selection-guide',

  'ASME B16.5 Flange Pressure Class Guide: How to Choose Class 150, 300, 600, 900, 1500 or 2500',

  'Specifying the wrong pressure class flange is one of the most dangerous — and expensive — mistakes in piping engineering. This practical guide explains ASME B16.5 pressure classes, how temperature affects ratings, and a step-by-step selection method used by plant engineers in India and globally.',

  '# ASME B16.5 Flange Pressure Class Guide: How to Choose Class 150, 300, 600, 900, 1500 or 2500

**Published by YOGH INFRA, Ahmedabad | Technical Resource**

---

A plant in Gujarat once specified Class 150 flanges on a 250 psig steam line — because someone calculated that Class 150 rated "up to 275 psi" at ambient temperature. The steam service ran at 400°F. After several thermal cycles, multiple joints began leaking. Root cause: nobody accounted for temperature de-rating. The fix required replacing hundreds of flanges across the plant.

This guide ensures you never make that mistake.

---

## What Is ASME B16.5?

ASME B16.5 is the American Society of Mechanical Engineers standard titled *Pipe Flanges and Flanged Fittings, NPS ½ through NPS 24*. It governs:

- Dimensional requirements (OD, thickness, bolt circle, bolt holes)
- Pressure-temperature ratings for 7 pressure classes
- Facing types (Raised Face, Flat Face, Ring Type Joint)
- Material groups and their allowable pressures at each temperature
- Bolt and gasket requirements

ASME B16.5 is the most widely referenced flange standard globally and is accepted by engineering specifications in India, the Middle East, Southeast Asia, Europe, and the Americas. When an Indian engineer receives a Purchase Order from a UAE refinery or a Singapore petrochemical plant, ASME B16.5 compliance is almost always required.

---

## The 7 Pressure Classes — What They Actually Mean

ASME B16.5 defines 7 pressure class designations:

**Class 150 — Class 300 — Class 400 — Class 600 — Class 900 — Class 1500 — Class 2500**

> **Critical point that engineers frequently misunderstand:** The class number is NOT a pressure value in psi or bar. Class 150 does NOT mean the flange is rated for 150 psi. The class number is a dimensionless designator that points to a pressure-temperature rating table. The actual allowable pressure depends on both the temperature AND the material group.

### Class 150 Flanges

Class 150 is the lowest and most common pressure class. At ambient temperature (-29°C to 38°C), a Class 150 SS/Carbon Steel 316L flange (Material Group 2.2 per ASME B16.5) has an allowable working pressure of approximately **19.6 bar (285 psi).**

As temperature rises, this drops significantly:
- At 100°C: ~17.7 bar
- At 200°C: ~15.1 bar
- At 300°C: ~13.2 bar
- At 400°C: ~12.1 bar

**Typical applications:** Low-pressure water lines, utility services, instrument air, cooling water, and atmospheric storage tank nozzles. Most water treatment plants and utility systems in India use Class 150.

### Class 300 Flanges

Class 300 flanges are heavier, have more bolt holes, and handle significantly higher pressures than Class 150. At ambient temperature, a Class 300 SS/Carbon Steel 316L flange is rated at approximately **51.1 bar (741 psi)** — nearly 2.5 times more than Class 150.

**Note:** Class 400 exists in ASME B16.5 but is rarely specified in modern projects. When in doubt, jump from Class 300 to Class 600.

**Typical applications:** Low-to-medium pressure process piping, steam systems below 200°C, chemical dosing lines, and general plant piping where Class 150 is marginal.

### Class 600 Flanges

Class 600 represents the transition into high-pressure territory. At ambient temperature, a Class 600 SS/Carbon Steel 316L flange is rated at approximately **102.1 bar (1480 psi).**

**Typical applications:** High-pressure steam systems, oil & gas process lines, reactor inlet/outlet connections, high-pressure chemical injection systems, and power plant main steam lines.

### Class 900 Flanges

Class 900 is used for very high-pressure services. At ambient, a Class 900 SS/Carbon Steel 316L flange handles approximately **153.2 bar (2220 psi).**

**Typical applications:** High-pressure oil & gas wellheads and manifolds, main steam lines in power boilers, high-pressure chemical reactors, and HP hydraulic systems.

### Class 1500 and Class 2500 Flanges

These are the highest pressure classes in ASME B16.5. Class 1500 flanges handle approximately **255.3 bar (3700 psi)** and Class 2500 approximately **425.5 bar (6170 psi)** at ambient for SS/Carbon Steel 316L.

Note: Class 2500 is limited to NPS ½ through NPS 12 in ASME B16.5. Larger sizes require ASME B16.47.

**Typical applications:** Subsea equipment, HP gas compressor nozzles, ultra-high-pressure chemical reactors, and critical HPHT (High Pressure High Temperature) wellhead connections.

---

## The Temperature De-Rating Effect — Never Ignore This

This is where most specification errors occur. Every material loses pressure-carrying capacity as temperature rises. The relationship is non-linear and material-specific.

### Example: SS/Carbon Steel 316L Flanges, Class 150

| Temperature | Allowable Pressure |
|---|---|
| -29°C to 38°C | 19.6 bar (285 psi) |
| 100°C | 17.7 bar (257 psi) |
| 150°C | 15.8 bar (229 psi) |
| 200°C | 15.1 bar (219 psi) |
| 300°C | 13.2 bar (191 psi) |
| 400°C | 12.1 bar (176 psi) |
| 500°C | 10.2 bar (148 psi) |

A 250°C steam line at 14 bar pressure looks safe with Class 150 at first glance — the ambient rating is 19.6 bar. But at 250°C, the allowable pressure has dropped to approximately 14.4 bar, leaving almost zero safety margin. The correct specification would be Class 300.

### ASME B16.5 Material Groups

ASME B16.5 divides flange materials into material groups. Each group has its own pressure-temperature table. The key groups relevant to Indian manufacturing:

- **Group 1.1** — Carbon Steel (A105, A350 LF2) — highest pressure capacity at ambient
- **Group 1.10** — Carbon Steel high yield (A694 F52, F60)
- **Group 2.1** — SS/Carbon Steel 304, SS/Carbon Steel 304L — moderate capacity
- **Group 2.2** — SS/Carbon Steel 316, SS/Carbon Steel 316L, SS/Carbon Steel 317, SS/Carbon Steel 321 — moderate capacity, better at temperature
- **Group 2.3** — SS/Carbon Steel 347 — good high-temperature stability
- **Group 3.1–3.4** — Nickel alloys, Inconel, Hastelloy — speciality high-temperature service

**Important:** Carbon steel A105 flanges carry significantly higher working pressure than SS/Carbon Steel 316L flanges of the same class at ambient temperature. This is why carbon steel flanges dominate in oil & gas where stainless is not required.

---

## ASME B16.5 vs DIN/EN Flanges — Can You Mix Them?

Many Indian projects involve European clients or EPC contractors who specify DIN PN flanges. The ASME and DIN systems are NOT directly interchangeable, even though approximate equivalences exist:

| ASME Class | DIN PN Equivalent |
|---|---|
| Class 150 | PN 20 |
| Class 300 | PN 50 |
| Class 600 | PN 100 |
| Class 900 | PN 150 |
| Class 1500 | PN 250 |
| Class 2500 | PN 420 |

These are approximate equivalences only. Bolt hole patterns, face-to-face dimensions, and facing dimensions differ between ASME and DIN flanges. Never bolt an ASME B16.5 flange directly to a DIN EN 1092-1 flange without verifying dimensional compatibility and pressure-temperature ratings independently for each standard.

YOGH INFRA manufactures flanges to both ASME B16.5 and DIN standards — clearly marked and certified separately. Specify which standard you need in your purchase order.

---

## Step-by-Step Pressure Class Selection Method

Use this process for every new piping line:

**Step 1 — Define the design conditions**
Get the maximum operating pressure (MOP) and maximum operating temperature (MOT) from the Process Datasheet or P&ID. Add the appropriate safety factor per your company piping specification (typically 10–15% above MOP).

**Step 2 — Identify the fluid and material**
Determine the fluid being handled and select the appropriate material grade (see our SS/Carbon Steel 304 vs 316L guide). Identify the ASME B16.5 material group for your chosen grade.

**Step 3 — Look up the pressure-temperature table**
In ASME B16.5 (purchase the latest edition from ASME at asme.org), find the P-T rating table for your material group. Start with Class 150 at your design temperature.

**Step 4 — Check if Class 150 meets the requirement**
If the Class 150 allowable pressure at your design temperature exceeds your design pressure — you can use Class 150. Move to Step 6.

**Step 5 — Step up the class until you find a fit**
If Class 150 is insufficient, check Class 300. If still insufficient, check Class 600, and so on. Select the lowest class that meets or exceeds the design pressure at the design temperature.

**Step 6 — Check transient and upset conditions**
Do not only check steady-state. Steam-out conditions, thermal shock, pressure surges, and start-up/shutdown scenarios can briefly exceed steady-state pressure. Ensure the selected class handles these transients with margin.

**Step 7 — Check NPS limitation**
Class 2500 is limited to NPS 12. For larger diameters at very high pressure, check ASME B16.47 Series A or Series B.

---

## Common Errors in Flange Class Specification

**Error 1 — Treating class as direct psi rating**
Class 150 ≠ 150 psi. Always use the P-T tables for your material group at design temperature.

**Error 2 — Ignoring temperature de-rating**
The most dangerous error. Always check the P-T table at design temperature, not ambient.

**Error 3 — Mixing Class 150 and Class 300 in the same piping system**
Both flanges will physically bolt together (same bolt pattern within some NPS ranges) but the Class 150 flange limits the system. Never mix classes without documenting the design basis.

**Error 4 — Buying to ASME B16.5 but using DIN bolting**
ASME B16.5 bolt patterns require ASTM A193 B7 stud bolts with ASTM A194 2H heavy hex nuts for most classes. Using metric DIN bolts on ASME flanges is non-compliant and potentially unsafe.

**Error 5 — Not verifying facing compatibility**
Raised Face (RF) is standard for Class 150 and above in most services. Ring Type Joint (RTJ) is required for Class 600 and above in oil & gas services per most company specifications. Check the project specification.

---

## Quick Reference: Flange Class by Industry

| Industry / Service | Typical Class |
|---|---|
| Municipal water, utility air | Class 150 |
| Low pressure steam (< 10 bar) | Class 150 |
| General plant process piping | Class 150 or 300 |
| Medium pressure steam (10–50 bar) | Class 300 |
| Chemical reactor lines | Class 300 to 600 |
| High pressure steam (50–100 bar) | Class 600 |
| Oil & gas process lines | Class 300 to 900 |
| High pressure gas compressors | Class 900 to 1500 |
| HPHT wellheads, subsea | Class 1500 to 2500 |
| Boiler main steam (IBR) | Class 600 to 1500 |

---

## YOGH INFRA: Certified to ASME B16.5

YOGH INFRA manufactures and stocks SS/Carbon Steel flanges in all seven ASME B16.5 pressure classes, in sizes ½" NB to 24" NB, in all material grades from SS/Carbon Steel 304 to Super Duplex 2507. Every flange is dispatched with:

- Mill Test Certificate (MTC) with full chemical and mechanical traceability
- Dimensional inspection report per ASME B16.5
- PMI (Positive Material Identification) report on request
- Hydrostatic test certificate on request
- IBR certification for steam service flanges (on request)

Our experienced team can review your line list or P&ID and recommend the correct class and grade for every line — at no charge.

**Call us:** +91 9662679224
**Email:** angelmetalalloys@gmail.com
**Request Quote:** angelmetalalloys.com/request-quote

*YOGH INFRA, B-820 Sun West Bank, Opp Rajasthan Hospital, Ahmedabad – 380013, Gujarat, India. Est. 2007. Exporting to 30+ countries.*',
  'YOGH INFRA — Technical Team',
  true,
  'ASME B16.5 Flange Pressure Class Selection Guide: 150 to 2500 | Yogh Infra Ahmedabad',
  'Practical ASME B16.5 flange pressure class selection guide — Class 150, 300, 600, 900, 1500, 2500. Includes temperature de-rating tables, step-by-step selection method, and industry applications. By YOGH INFRA, Ahmedabad.',
  'https://res.cloudinary.com/doudwrrwz/image/upload/q_auto/f_auto/v1779702120/Gemini_Generated_Image_zb6v2azb6v2azb6v_bhjvgb.png'
) ON CONFLICT (slug) DO UPDATE SET 
  title = EXCLUDED.title,
  excerpt = EXCLUDED.excerpt,
  content = EXCLUDED.content,
  author = EXCLUDED.author,
  published = EXCLUDED.published,
  meta_title = EXCLUDED.meta_title,
  meta_description = EXCLUDED.meta_description,
  cover_image = EXCLUDED.cover_image;

-- =============================================
-- VERIFY INSERTION
-- =============================================
SELECT slug, title, published, LENGTH(content) as content_length 
FROM posts 
ORDER BY created_at DESC 
LIMIT 2;
