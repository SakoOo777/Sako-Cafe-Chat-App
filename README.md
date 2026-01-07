# 🛡️ SakoOo Cafe - Secure Hybrid-Encrypted Chat Application

SakoOo Cafe is a sophisticated real-time messaging platform built with **Flutter** and **Firebase**. It is designed to demonstrate advanced cryptographic concepts, focusing on secure communication within a community-driven environment.

## 🏗️ Architecture (Clean Architecture & DDD)

The project strictly follows **Clean Architecture** combined with **Domain-Driven Design (DDD)** to ensure code independence, scalability, and testability:

- **Domain Layer:** Contains Business Logic (Use Cases) and Entities.
- **Data Layer:** Handles Firebase interactions, repositories implementation, and data sources.
- **Presentation Layer:** Managed by **BLoC/Cubit** for robust and predictable State Management.

## 🔐 Advanced Security Features

This project implements a high-level security infrastructure:

- **Hybrid Encryption:** Message content is encrypted using **AES-256** (Symmetric) for speed and efficiency.
- **Key Exchange (RSA):** AES keys are encrypted using **RSA Public Keys** for both the recipient and the admin, ensuring only authorized parties can decrypt the data.
- **Secure Storage:** Private keys are never stored in plain text; they are kept within **Flutter Secure Storage** (OS-level encrypted sandbox).
- **Key Escrow System:** A professional implementation allowing administrative access for legal/compliance necessity without compromising system-wide integrity.

## 🛠️ Tech Stack

- **Framework:** Flutter (Dart)
- **Backend:** Firebase (Auth, Firestore, Cloud Storage)
- **State Management:** Flutter BLoC
- **Dependency Injection:** Get_it
- **Security Libraries:** Encrypt, PointyCastle
- **Authentication:** Google Sign-In Integration

## 💡 Project Philosophy & Focus

> **Note on UI/UX:** While the current user interface provides a functional experience, the primary focus of this project was **not on aesthetic perfection**. The core objective was to master and implement complex architectural patterns, secure data flow, and the integration of cryptographic protocols between the mobile client and the cloud. It serves as a practical application of theoretical security concepts in a real-world software engineering context.

## 🚀 Key Functionalities

- **Instant Messaging:** Real-time exchange using Firestore Streams.
- **Automated Key Generation:** RSA key pairs are automatically generated and stored upon the first login.
- **Smart User Management:** Encrypted status indicators for each contact.

## 👤 Author

**Eng. Samaa Aldeen Saeed** - Informatics Engineering (2025)

---

## 🛠️ How to Run

1. Clone the repo: `git clone https://github.com/SakoOo777/Sako-Cafe-Chat-App.git`
2. Run `flutter pub get`
3. Add your `google-services.json` to the android/app folder.
4. Execute `flutter run`
