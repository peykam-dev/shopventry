# Shopventry - Stock Management App

A 100% free, local-first mobile application built with Flutter for small-scale sellers and community members to track product stock levels, calculate profit margins, and manage simple sales.

## Features

✨ **Complete Inventory Management**
- Add, edit, and delete products
- Track stock levels with real-time updates
- Calculate profit margins automatically (Buy vs. Sell price)
- Search and filter products instantly

📊 **Dashboard Overview**
- View total profit and stock value at a glance
- Low stock alerts with customizable threshold
- Recent transaction history
- Business health metrics

💰 **Sales Tracking**
- Record sales with automatic profit calculation
- Historical sales data sorted by date
- Profit analysis and revenue tracking
- Filter sales by date range

👤 **User Profile & Settings**
- Google Sign-in authentication
- Dark mode support (Light/Dark themes)
- Multi-language support (English, Russian, Turkish, French, Spanish)
- Pi Network wallet integration
- Pi Wallet address storage with one-click copy

📱 **Responsive Design**
- Material 3 Design System
- Optimized for all screen sizes
- Bottom navigation for easy access
- Card-based modern UI

🌐 **Multi-Language Support**
- English (Default)
- Russian (Русский)
- Turkish (Türkçe)
- French (Français)
- Spanish (Español)

## Tech Stack

- **Framework**: Flutter
- **Backend**: Firebase
  - Authentication: Firebase Auth (Google Sign-in)
  - Database: Cloud Firestore
  - Storage: Firebase Storage
- **State Management**: Provider
- **Localization**: easy_localization
- **Additional**: 
  - shared_preferences for theme/language persistence
  - connectivity_plus for internet checks
  - cached_network_image for image caching

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── firebase_options.dart     # Firebase configuration
├── models/                   # Data models
│   ├── product.dart         # Product model
│   ├── sale.dart            # Sale/Transaction model
│   └── user_model.dart      # User profile model
├── services/                # Firebase & business logic
│   ├── auth_service.dart    # Authentication
│   ├── product_service.dart # Product management
│   └── sales_service.dart   # Sales tracking
├── provider/                # State management
│   ├── auth_provider.dart   # Auth state
│   ├── product_provider.dart # Product state
│   ├── sales_provider.dart  # Sales state
│   └── theme_provider.dart  # Theme state
├── screens/                 # UI Screens
│   ├── splash_screen.dart   # Loading screen
│   ├── onboarding_screen.dart # First time user
│   ├── auth_screen.dart     # Login screen
│   ├── home_screen.dart     # Main navigation
│   ├── dashboard_screen.dart # Overview
│   ├── inventory_screen.dart # Products list
│   ├── add_product_screen.dart
│   ├── edit_product_screen.dart
│   ├── sales_screen.dart    # Sales history
│   ├── record_sale_screen.dart
│   └── support_screen.dart  # Settings & profile
├── theme/                   # UI Theme
│   └── app_theme.dart       # Colors and styling
└── l10n/                    # Localization files
    ├── en.json              # English
    ├── ru.json              # Russian
    ├── tr.json              # Turkish
    ├── fr.json              # French
    └── es.json              # Spanish
```

## Color Palette

- **Primary**: #2D5A27 (Forest Green)
- **Secondary**: #4C6644 (Olive Green)
- **Tertiary**: #7A7A42 (Khaki)
- **Neutral**: #F8FAF7 (Off-white)

## Getting Started

### Prerequisites
- Flutter SDK (>=3.10.7)
- Android SDK or iOS SDK
- Firebase project setup
- Google Cloud Console project (for Google Sign-in)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository_url>
   cd shopventry
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Place `google-services.json` in `android/app/`
   - Place `GoogleService-Info.plist` in `ios/Runner/`
   - Update `firebase_options.dart` with your Firebase config

4. **Configure Google Sign-in**
   - Get OAuth 2.0 credentials from Google Cloud Console
   - Add SHA-1 fingerprint to Firebase console

5. **Run the app**
   ```bash
   flutter run
   ```

## App Navigation

```
Splash Screen
    ↓
[First Time] → Onboarding → Authentication
    ↓
Home Screen (Tab Navigation)
├── Dashboard (Overview)
├── Inventory (Products Management)
├── Sales (History & Analytics)
└── Support (Settings & Profile)
```

## Key Screens

### 1. Splash Screen
- Shows app logo and name
- Checks authentication state
- Routes to onboarding or home

### 2. Onboarding
- 3-page swipable carousel
- Highlights key features
- Ads-free app emphasis
- Community-driven messaging

### 3. Authentication
- Google Sign-in button
- Apple Sign-in button (placeholder)
- Error handling and loading states

### 4. Dashboard
- Total Profit Card
- Stock Value Card
- Low Stock Alerts list
- Recent Transactions

### 5. Inventory
- Product list with search
- Stock status indicators
- Profit margin display
- Add/Edit/Delete functionality
- SKU and category tracking

### 6. Sales
- Chronological sales history
- Grouped by date
- Profit made per transaction
- Record new sale button
- Sale amount and quantity tracking

### 7. Support
- User profile display
- Theme toggle (Dark/Light)
- Language selection
- Pi Wallet address management
- Export to CSV button
- App version info
- Share app functionality

## Models

### Product
- `id`, `name`, `category`, `sku`
- `quantity` (current stock)
- `buyPrice`, `sellPrice`
- `profitPerUnit`, `profitMargin` (calculated)
- `totalValue` (calculated)
- `imageUrl`, `userId`
- `createdAt`, `updatedAt`

### Sale
- `id`, `productId`, `productName`
- `quantity`, `salePrice`
- `totalAmount`, `profitMade`
- `saleDate`, `userId`

### User
- `uid`, `email`, `displayName`
- `phoneNumber`, `photoUrl`
- `piWalletAddress`
- `hasCompletedOnboarding`
- `createdAt`

## Firebase Security Rules

The app uses Firebase with proper security rules:
- Users can only access their own data
- Public read access restricted
- Write access limited to authenticated users

## Localization

All UI text is localized. To add a new language:
1. Create a new JSON file in `lib/l10n/` (e.g., `de.json`)
2. Add locale to `supported locales` in `main.dart`
3. Translate all keys from `en.json`

## State Management

Uses Provider pattern for:
- **AuthProvider**: User authentication and profile
- **ProductProvider**: Product CRUD and search
- **SalesProvider**: Sales history and analytics
- **ThemeProvider**: Theme and language preferences

## Error Handling

The app includes comprehensive error handling:
- Network errors with retry options
- Firebase errors with user-friendly messages
- Form validation with error messages
- Graceful fallbacks for missing data

## Performance Optimizations

- Lazy loading of images
- Local caching with SharedPreferences
- Efficient Firestore queries
- Provider-based state updates
- Shimmer loading indicators

## Future Enhancements

- [ ] Export data to CSV
- [ ] Advanced analytics and reports
- [ ] Barcode scanning
- [ ] Backup/Sync across devices
- [ ] Offline mode support
- [ ] Push notifications
- [ ] Multi-user support (team accounts)
- [ ] SKU barcode generation
- [ ] Product images storage
- [ ] Invoice generation

## Contributing

This is a community-driven project. Contributions are welcome!

## License

This project is free and open-source.

## Support

For issues and feature requests, please create an issue in the repository.

## About

**Shopventry** supports the Pi Network ecosystem through an optional donation model. The app is completely ad-free and designed with small-scale sellers and community members in mind.

---

**Version**: 1.0.0  
**Last Updated**: March 2026
