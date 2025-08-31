-- Account Manager App Database Schema
-- This file contains the complete database schema for the Account Manager App

-- Create custom types/enums
CREATE TYPE account_type_enum AS ENUM ('private', 'shared');
CREATE TYPE account_status_enum AS ENUM ('active', 'inactive', 'archived');
CREATE TYPE payment_status_enum AS ENUM ('paid', 'due', 'partial');
CREATE TYPE icon_type_enum AS ENUM ('emoji', 'image', 'text', 'url');
CREATE TYPE record_type_enum AS ENUM ('income', 'expense');
CREATE TYPE renewal_status_enum AS ENUM ('pending', 'renewed', 'not_renewed');

-- 1. Platforms table
CREATE TABLE platforms (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    icon_type icon_type_enum NOT NULL DEFAULT 'emoji',
    icon_data TEXT, -- emoji, image URL, text, or favicon URL
    color_hex VARCHAR(7) DEFAULT '#000000',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE
);

-- 2. Accounts table
CREATE TABLE accounts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL,
    platform_id UUID REFERENCES platforms(id),
    account_type account_type_enum NOT NULL,
    max_customers INTEGER DEFAULT 8,
    purchase_date TIMESTAMP WITH TIME ZONE NOT NULL,
    expiry_date TIMESTAMP WITH TIME ZONE NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'BDT',
    status account_status_enum DEFAULT 'active',
    login_instructions TEXT, -- Custom login guidance/credentials
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    
    UNIQUE(email, user_id)
);

-- 3. Customers table
CREATE TABLE customers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id UUID REFERENCES accounts(id) ON DELETE CASCADE,
    customer_name VARCHAR(255) NOT NULL,
    customer_email VARCHAR(255),
    customer_phone VARCHAR(20),
    purchase_date TIMESTAMP WITH TIME ZONE NOT NULL,
    duration_days INTEGER NOT NULL,
    expiry_date TIMESTAMP WITH TIME ZONE NOT NULL,
    amount_paid DECIMAL(10,2) NOT NULL,
    payment_status payment_status_enum DEFAULT 'due',
    notes TEXT,
    slot_number INTEGER NOT NULL CHECK (slot_number BETWEEN 1 AND 8),
    renewal_status renewal_status_enum DEFAULT 'pending',
    renewal_reminder_sent BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    
    UNIQUE(account_id, slot_number)
);

-- 4. Business Settings table
CREATE TABLE business_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    setting_key VARCHAR(255) NOT NULL,
    setting_value JSONB NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    
    UNIQUE(setting_key, user_id)
);

-- 5. Financial Records table
CREATE TABLE financial_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    record_type record_type_enum NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'BDT',
    description TEXT NOT NULL,
    customer_id UUID REFERENCES customers(id) ON DELETE SET NULL,
    expense_category_id UUID REFERENCES expense_categories(id) ON DELETE SET NULL,
    transaction_date TIMESTAMP WITH TIME ZONE NOT NULL,
    is_recurring BOOLEAN DEFAULT false,
    recurring_frequency VARCHAR(50), -- 'daily', 'weekly', 'monthly', 'yearly'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 7. Expenses table
CREATE TABLE expenses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id UUID REFERENCES accounts(id) ON DELETE CASCADE,
    description TEXT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    date TIMESTAMP WITH TIME ZONE NOT NULL,
    category VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE
);

-- 6. Expense Categories table
CREATE TABLE expense_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    icon_emoji VARCHAR(10),
    color_hex VARCHAR(7) DEFAULT '#000000',
    is_default BOOLEAN DEFAULT false,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    
    UNIQUE(name, user_id)
);

-- Create indexes for performance
CREATE INDEX idx_accounts_user_id ON accounts(user_id);
CREATE INDEX idx_accounts_expiry_date ON accounts(expiry_date);
CREATE INDEX idx_accounts_email ON accounts(email);
CREATE INDEX idx_accounts_status ON accounts(status);

CREATE INDEX idx_customers_account_id ON customers(account_id);
CREATE INDEX idx_customers_expiry_date ON customers(expiry_date);
CREATE INDEX idx_customers_user_id ON customers(user_id);
CREATE INDEX idx_customers_payment_status ON customers(payment_status);
CREATE INDEX idx_customers_renewal_status ON customers(renewal_status);

CREATE INDEX idx_platforms_user_id ON platforms(user_id);
CREATE INDEX idx_platforms_active ON platforms(is_active);

CREATE INDEX idx_business_settings_user_id ON business_settings(user_id);
CREATE INDEX idx_business_settings_key ON business_settings(setting_key);

CREATE INDEX idx_financial_records_user_id ON financial_records(user_id);
CREATE INDEX idx_financial_records_type ON financial_records(record_type);
CREATE INDEX idx_financial_records_date ON financial_records(transaction_date);
CREATE INDEX idx_financial_records_customer_id ON financial_records(customer_id);

CREATE INDEX idx_expenses_user_id ON expenses(user_id);
CREATE INDEX idx_expenses_account_id ON expenses(account_id);
CREATE INDEX idx_expenses_date ON expenses(date);

CREATE INDEX idx_expense_categories_user_id ON expense_categories(user_id);
CREATE INDEX idx_expense_categories_active ON expense_categories(is_active);

-- Enable Row Level Security (RLS) on all tables
ALTER TABLE accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE platforms ENABLE ROW LEVEL SECURITY;
ALTER TABLE business_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE financial_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE expense_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE expenses ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for user data isolation
CREATE POLICY "Users can only access their own accounts" ON accounts
    FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can only access their own customers" ON customers
    FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can only access their own platforms" ON platforms
    FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can only access their own settings" ON business_settings
    FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can only access their own financial records" ON financial_records
    FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can only access their own expense categories" ON expense_categories
    FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can only access their own expenses" ON expenses
    FOR ALL USING (auth.uid() = user_id);

-- Insert default expense categories
INSERT INTO expense_categories (name, description, icon_emoji, color_hex, is_default, user_id)
VALUES 
    ('Office Rent', 'Monthly office rental expenses', '🏢', '#FF6B6B', true, auth.uid()),
    ('Utilities', 'Electricity, water, internet bills', '⚡', '#4ECDC4', true, auth.uid()),
    ('Marketing', 'Advertising and promotional expenses', '📢', '#45B7D1', true, auth.uid()),
    ('Office Supplies', 'Stationery, equipment, and supplies', '📝', '#96CEB4', true, auth.uid()),
    ('Transportation', 'Travel and transportation costs', '🚗', '#FFEAA7', true, auth.uid()),
    ('Meals & Entertainment', 'Business meals and client entertainment', '🍽️', '#DDA0DD', true, auth.uid()),
    ('Software & Tools', 'Software licenses and tools', '💻', '#98D8C8', true, auth.uid()),
    ('Professional Services', 'Legal, accounting, consulting fees', '👔', '#F7DC6F', true, auth.uid()),
    ('Miscellaneous', 'Other business expenses', '📦', '#AED6F1', true, auth.uid());

-- Insert default business settings
INSERT INTO business_settings (setting_key, setting_value, description, user_id)
VALUES 
    ('duration_options', '[15, 30, 90]', 'Available subscription duration options in days', auth.uid()),
    ('default_currency', '"BDT"', 'Default currency for the application', auth.uid()),
    ('max_customers_shared', '8', 'Maximum customers allowed per shared account', auth.uid()),
    ('expiry_warning_days', '3', 'Days before expiry to send warning notifications', auth.uid()),
    ('renewal_reminder_days', '1', 'Days before expiry to send renewal reminders', auth.uid()),
    ('app_theme', '{"primary_color": "#2196F3", "secondary_color": "#FF9800"}', 'Application theme settings', auth.uid());

-- Create functions for automatic timestamp updates
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for automatic timestamp updates
CREATE TRIGGER update_accounts_updated_at BEFORE UPDATE ON accounts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_customers_updated_at BEFORE UPDATE ON customers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_platforms_updated_at BEFORE UPDATE ON platforms
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_business_settings_updated_at BEFORE UPDATE ON business_settings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_financial_records_updated_at BEFORE UPDATE ON financial_records
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_expense_categories_updated_at BEFORE UPDATE ON expense_categories
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_expenses_updated_at BEFORE UPDATE ON expenses
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Create a function to calculate days remaining until expiry
CREATE OR REPLACE FUNCTION calculate_days_remaining(expiry_date TIMESTAMP WITH TIME ZONE)
RETURNS INTEGER AS $$
BEGIN
    RETURN GREATEST(0, EXTRACT(DAY FROM (expiry_date - NOW())));
END;
$$ LANGUAGE plpgsql;

-- Create a view for customer expiry priorities
CREATE OR REPLACE VIEW customer_expiry_view AS
SELECT 
    c.*,
    calculate_days_remaining(c.expiry_date) as days_remaining,
    CASE 
        WHEN c.expiry_date < NOW() THEN 'expired'
        WHEN c.expiry_date <= NOW() + INTERVAL '3 days' THEN 'expiring_soon'
        ELSE 'active'
    END as expiry_priority
FROM customers c;

-- Create a function to get account customer count
CREATE OR REPLACE FUNCTION get_account_customer_count(account_uuid UUID)
RETURNS INTEGER AS $$
BEGIN
    RETURN (SELECT COUNT(*) FROM customers WHERE account_id = account_uuid);
END;
$$ LANGUAGE plpgsql;

-- Create a view for accounts with customer counts
CREATE OR REPLACE VIEW accounts_with_customer_count AS
SELECT 
    a.*,
    get_account_customer_count(a.id) as customer_count,
    CASE 
        WHEN a.expiry_date < NOW() THEN 'expired'
        WHEN a.expiry_date <= NOW() + INTERVAL '3 days' THEN 'expiring_soon'
        ELSE 'active'
    END as expiry_priority
FROM accounts a;

