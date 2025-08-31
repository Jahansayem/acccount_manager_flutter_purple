# Project Brief: Account Manager

## Project Overview
**Account Manager** is a comprehensive Flutter-based mobile application designed for business account management, customer tracking, financial reporting, and business analytics.

## Core Requirements
- **Business Account Management**: Track and manage business accounts across different platforms
- **Customer Management**: Handle customer subscriptions, renewals, and tracking within accounts
- **Financial Tracking**: Monitor expenses, revenue, and financial records
- **Reporting & Analytics**: Generate business insights and financial reports
- **Multi-platform Support**: Flutter app with cross-platform capabilities
- **Real-time Notifications**: Push notifications for account expirations and renewals

## Key Features
1. **Account Management**
   - Support for shared and individual account types
   - Platform integration (Netflix, Spotify, etc.)
   - Account expiry tracking and notifications
   - Login instructions and notes

2. **Customer Tracking**
   - Customer subscription management
   - Payment status tracking
   - Renewal reminders
   - Slot-based customer allocation for shared accounts

3. **Financial Management**
   - Expense tracking and categorization
   - Financial record management
   - Revenue and profit calculations
   - Multi-currency support (default: BDT)

4. **Reporting & Analytics**
   - Financial reports and charts
   - Account performance analytics
   - Customer insights
   - Business metrics visualization

## Technical Stack
- **Frontend**: Flutter (Dart)
- **Backend**: Supabase (PostgreSQL)
- **State Management**: Riverpod
- **Local Storage**: Hive
- **Navigation**: GoRouter
- **Charts**: FL Chart & Syncfusion Charts
- **Notifications**: OneSignal
- **Authentication**: Supabase Auth

## Business Rules
- Shared accounts can have maximum 8 customers
- Account expiry warnings sent 3 days before expiration
- Renewal reminders sent 1 day before expiry
- Default currency is BDT (Bangladeshi Taka)
- Default duration options: 15, 30, 90 days

## Target Users
- Small to medium business owners
- Service providers managing subscription-based businesses
- Entrepreneurs tracking customer accounts and finances
- Business managers requiring financial oversight

## Success Criteria
- Efficient account and customer management
- Accurate financial tracking and reporting
- Timely notifications for renewals and expirations
- Intuitive user interface for business operations
- Reliable data synchronization between local and cloud storage




