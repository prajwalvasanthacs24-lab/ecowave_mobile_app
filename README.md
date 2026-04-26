# 🌊 Ecowave — Sustainable Marketplace

A production-ready Flutter mobile app for buying and selling used and eco-friendly items. Promotes sustainability through carbon savings tracking and charity-based shipping.

## ✨ Features

| Feature | Description |
|---------|-------------|
| 🔐 **Authentication** | Email/password login & signup, Google sign-in (mock), user profiles |
| 🏠 **Home Screen** | Product feed, category filters, search, featured eco deals |
| 📦 **Product Listing** | Upload items with images, category, condition, sustainability tags |
| 🌍 **Eco Impact** | CO₂ saved per product, dashboard with charts, trees equivalent |
| 📍 **Smart Shipping** | Distance-based fees (free ≤3km), charity donation messaging |
| 💳 **Checkout** | Order summary, price breakdown, mock payment, confirmation |
| 💬 **Chat** | Buyer ↔ seller messaging with simulated real-time replies |
| ⭐ **Ratings** | Star ratings and reviews for sellers |
| 📊 **Profile Dashboard** | Listings, purchases, eco impact stats with pie charts |
| 🔔 **Notifications** | Messages, order updates, eco milestones |

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.x (tested with 3.41.6)
- Android Studio / VS Code
- Android device or emulator

### Run the app

```bash
# 1. Get dependencies
flutter pub get

# 2. Run on connected device/emulator
flutter run

# 3. Build debug APK
flutter build apk --debug

# 4. Build release APK
flutter build apk --release

# 5. Install on device
adb install build/app/outputs/flutter-apk/app-release.apk
```

## 🧪 Testing

The app comes pre-loaded with dummy data:
- **3 demo users** (auto-login as Arjun Kumar)
- **13 products** across 7 categories
- **Sample chat conversations** with simulated replies
- **Reviews and notifications**

To log in, enter any email/password (min 6 chars) or tap Google sign-in.

## 📁 Project Structure

```
lib/
├── main.dart                      # Entry point
├── app.dart                       # Auth routing & bottom nav shell
├── core/
│   ├── theme/                     # Colors, typography, Material 3 theme
│   ├── constants/                 # Categories, CO₂ rates, shipping config
│   ├── utils/                     # Eco calculator, distance calc, validators
│   └── widgets/                   # Reusable UI components
├── features/
│   ├── auth/                      # Login, signup, user model, auth provider
│   ├── home/                      # Home screen with feed & categories
│   ├── products/                  # Product CRUD, detail, add screens
│   ├── eco_impact/                # CO₂ tracking, stats model, provider
│   ├── shipping/                  # Distance-based shipping model
│   ├── checkout/                  # Order flow, payment, confirmation
│   ├── chat/                      # Real-time messaging system
│   ├── ratings/                   # Star ratings & review dialog
│   ├── profile/                   # User dashboard with eco charts
│   └── notifications/             # In-app notification system
└── data/
    └── dummy_data.dart            # All mock data for testing
```

## 🎨 Design System

- **Theme**: Material 3 with custom green eco palette
- **Colors**: Forest Green (#2D6A4F), Sage (#52B788), Mint (#95D5B2)
- **Typography**: Outfit (headings) + Inter (body) via Google Fonts
- **Animations**: Smooth transitions using flutter_animate

## 📦 Key Dependencies

| Package | Purpose |
|---------|---------|
| `provider` | State management |
| `google_fonts` | Custom typography |
| `flutter_animate` | Smooth animations |
| `cached_network_image` | Image loading & caching |
| `fl_chart` | Eco impact pie charts |
| `flutter_rating_bar` | Star ratings |
| `intl` | Number/date formatting |
| `uuid` | Unique ID generation |
| `shimmer` | Loading skeletons |

## 🌱 CO₂ Calculation Logic

| Category | CO₂ Saved |
|----------|-----------|
| Electronics | 50 kg |
| Furniture | 80 kg |
| Kitchen | 30 kg |
| Garden | 25 kg |
| Sports | 20 kg |
| Fashion | 15 kg |
| Other | 10 kg |
| Books | 5 kg |

## 📍 Shipping Fee Logic

- **≤ 3 km**: FREE shipping
- **> 3 km**: ₹10 per km
- All shipping fees are donated to environmental charities

## 🔮 Future Enhancements

- Firebase/Supabase backend integration
- Real Google Sign-In with OAuth
- Push notifications via FCM
- Image upload to cloud storage
- Payment gateway integration (Razorpay/Stripe)
- Dark mode support
- Map view for nearby sellers

## License

MIT
