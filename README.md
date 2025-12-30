# Leavly

**Modern Vacation Management for Global Teams.**

Leavly is a powerful, multi-tenant vacation management application built with **Flutter** and **PostgreSQL**. It is specifically architected to provide high availability and reliability in regions with strict internet censorship, such as Iran, by utilizing direct cloud database connectivity through **Aiven**.

## 🚀 Key Features

- 🌍 **Regionally Optimized**: Successfully bypasses connectivity blocks (e.g., Supabase/Firebase 403 errors) using direct Aiven PostgreSQL integration.
- 🗓️ **Persian & Gregorian Calendars**: Full support for Shamsi date systems and RTL layouts (Farsi/English).
- 🔐 **Custom Authentication**: Secure, in-app password hashing (SHA-256) and persistence.
- 👥 **Advanced RBAC**: Granular role-based access for Employees, Managers, Admins, and Super Admins.
- ⚡ **Polling-based Streams**: Real-time-ish UI updates without the overhead of WebSockets.
- 📊 **Conflict Detection**: Automated overlap checks to ensure team availability.

## 🛠️ Stack

- **Frontend**: Flutter (Material 3)
- **Backend**: Aiven PostgreSQL
- **State Management**: Provider
- **Persistence**: Shared Preferences

## 📦 Setup

1. **Database**: Initialize your Aiven PostgreSQL instance.
2. **Schema**: Run the initialization SQL script found in `database_service.dart`.
3. **Environment**: Update your credentials in `lib/services/database_service.dart`.
4. **Run**: `flutter pub get` and `flutter run`.

---
*Created with ❤️ for teams that need to work without borders.*
