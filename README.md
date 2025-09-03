# Account Manager 📊

A comprehensive Flutter-based business management application designed to streamline account management, customer tracking, and financial reporting for small to medium businesses.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-181818?style=for-the-badge&logo=supabase&logoColor=white)

## 🚀 What This App Does

Account Manager is a full-featured business management solution that helps you:

- **Manage Business Accounts**: Track subscription services, renewals, and account details
- **Customer Management**: Organize customer information with smart slot allocation
- **Interactive Notes System**: Add timestamped notes to customers with real-time updates
- **Financial Tracking**: Monitor expenses, payments, and revenue streams
- **Analytics & Reporting**: Generate insights with beautiful charts and reports
- **Multi-platform Access**: Works seamlessly on mobile, web, and desktop

## ✨ Key Features I'm Proud Of

### 🎯 **Smart Customer Notes System**
- **Real-time Note Management**: Add, edit, and delete customer notes instantly
- **Timestamp Display**: Shows both precise time (14:30) and relative time (2h ago)
- **Offline-First Architecture**: Notes work even without internet connection
- **Automatic Sync**: Seamlessly syncs between devices when online

### 📱 **Modern Flutter Architecture**
- **Clean Architecture Pattern**: Separation of concerns with domain, data, and presentation layers
- **State Management**: Powered by Riverpod for reactive, scalable state handling
- **Local-First Design**: Hive database for lightning-fast offline performance
- **Real-time Sync**: Supabase integration for cloud synchronization

### 🔧 **Professional Development Practices**
- **Type Safety**: Full Dart null safety implementation
- **Code Generation**: Automated serialization and provider generation
- **Comprehensive Logging**: Detailed debug logging for troubleshooting
- **Error Handling**: Robust error management with user-friendly messages

## 🛠️ Technologies Used

### **Frontend & Framework**
- **Flutter 3.1+** - Cross-platform UI framework
- **Dart** - Programming language with null safety
- **Material Design 3** - Modern, adaptive UI components

### **State Management & Architecture**
- **Riverpod** - Reactive state management with code generation
- **Go Router** - Type-safe declarative routing
- **Clean Architecture** - Domain-driven design patterns

### **Backend & Data**
- **Supabase** - Backend-as-a-Service with PostgreSQL
- **Hive** - Fast, local NoSQL database for offline storage
- **Row Level Security (RLS)** - Secure data access policies

### **Additional Features**
- **OneSignal** - Push notifications
- **Syncfusion Charts** - Professional data visualization
- **UUID Generation** - Unique identifier management
- **JSON Serialization** - Type-safe data handling

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.1.0 or higher
- Dart SDK
- A Supabase account (free tier available)
- OneSignal account for notifications (optional)

### Installation

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd account_manager
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code files**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Set up environment variables**
   Create a `.env` file with your Supabase credentials:
   ```env
   SUPABASE_URL=your_supabase_url
   SUPABASE_ANON_KEY=your_supabase_anon_key
   ONESIGNAL_APP_ID=your_onesignal_app_id
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

## 📱 How to Use

### **Account Management**
1. **Create Accounts**: Add business accounts with subscription details
2. **Track Expiry**: Monitor account expiration dates with visual indicators
3. **Manage Customers**: Allocate customer slots within shared accounts

### **Customer Notes System**
1. **Tap any customer** to open their notes interface
2. **Add notes** using the text input and submit button
3. **View timestamped history** with precise and relative time display
4. **Delete notes** with confirmation dialog for data safety

### **Financial Tracking**
1. Navigate to the **Expenses** section
2. Record business expenses by account
3. Generate **reports** for financial analysis
4. View **charts** for visual insights

### **Analytics Dashboard**
- Access comprehensive **reports** section
- View **charts and graphs** of your business metrics
- Export data for external analysis

## 🎨 Screenshots

*Add screenshots of your app here showing:*
- Main accounts dashboard
- Customer notes interface
- Charts/analytics view
- Mobile responsive design

## 🤝 Contributing

This is a personal project, but I'm always open to feedback and suggestions! If you find any bugs or have ideas for improvements, please feel free to reach out.

## 📝 Development Notes

This project showcases several advanced Flutter concepts:
- **Repository Pattern** with local and remote data sources
- **Result Type** for functional error handling
- **Provider-based Dependency Injection**
- **Offline-first architecture** with sync capabilities
- **Real-time UI updates** with reactive programming

## 📄 License

This project is available under the MIT License. See the LICENSE file for more details.

---

**Built with ❤️ using Flutter**

*Perfect for small businesses, freelancers, and entrepreneurs who need efficient account and customer management.*
