# 💊 Village Pharmacy

A Flutter-based pharmacy application that connects customers with nearby pharmacies and helps pharmacists manage medicine orders through a role-based mobile experience.

## 📱 Overview

Village Pharmacy is designed to simplify the process of requesting medicines and managing pharmacy orders.

The application provides separate experiences for customers and pharmacists, with authentication, location-based pharmacy discovery, prescription uploads, and order management.

## ✨ Features

### 👤 Customer

- Register and log in.
- Discover nearby pharmacies using device location.
- Create medicine orders.
- Upload prescription images.
- View personal order history.
- Follow order progress.
- Confirm order delivery.

### 💊 Pharmacist

- Register and manage pharmacy information.
- Update pharmacy availability status.
- View incoming customer orders.
- Accept orders with price and estimated delivery time.
- Reject orders with a reason.
- Update order preparation status.
- Monitor pharmacy orders through periodic polling.

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Flutter & Dart | Cross-platform mobile development |
| flutter_bloc / Cubit | State management |
| Dio | REST API communication |
| Flutter Secure Storage | Secure token and user data storage |
| Geolocator | Device location and nearby pharmacy discovery |
| Image Picker | Prescription image selection |
| Flutter ScreenUtil | Responsive UI sizing |
| Equatable | State and entity comparisons |

## 🏗️ Project Structure

The project follows a feature-first structure with separated presentation, data, and domain responsibilities where applicable.

```text
lib/
├── core/
│   ├── helpers/
│   ├── network/
│   ├── routing/
│   ├── theme/
│   └── widget/
│
├── features/
│   ├── auth/
│   ├── dashboard_pharmacy/
│   ├── home/
│   ├── new_order/
│   ├── order_status/
│   ├── setting_pharmacy/
│   └── user_profile/
│
└── main.dart

test/
├── core/
└── features/
```

## 🔐 Authentication & Token Management

The application uses token-based authentication.

- Access Token and Refresh Token handling.
- Secure token storage using Flutter Secure Storage.
- Dio Interceptor for attaching the access token to API requests.
- Automatic token refresh when an authenticated request returns HTTP 401.
- Retry of the original request after successful token refresh.
- Protection against multiple simultaneous refresh requests.

## 📡 API Integration

The Flutter application communicates with a REST API built separately from the mobile application.

**Backend Base URL:**

`https://pharmacy-nu-ivory.vercel.app/api/v1`

The API is used for authentication, pharmacy management, nearby pharmacy discovery, and order operations.

## 🔄 Order Updates

Incoming pharmacy orders are currently refreshed using periodic polling through the REST API.

The pharmacist dashboard uses a five-second polling interval to check for updated orders.

**Note:** WebSocket-based real-time communication is not currently implemented.

## 🧪 Testing

The project includes tests covering:

- Login Cubit initial, success, and error states.
- User role helper methods.
- User-friendly error message handling.
- Basic Flutter test environment configuration.

Run the tests using:

```bash
flutter test
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- An Android emulator or physical device

### Installation

1. Clone the repository:

```bash
git clone https://github.com/AbdelrahmanElkholy41/vill_pharmacy.git
```

2. Navigate to the project directory:

```bash
cd vill_pharmacy
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

## 👨‍💻 Developer

**Abdelrahman Elkholy**

Flutter Developer

- GitHub: [AbdelrahmanElkholy41](https://github.com/AbdelrahmanElkholy41)

---

*Built with Flutter and Dart.*
