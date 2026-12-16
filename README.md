Mine Tags 🚗

Mine Tags is a cross-platform mobile application developed using Flutter and Dart to streamline vehicle tag registration and management operations.

The application provides a structured registration workflow that allows users to enter vehicle information, capture and process vehicle-related images, collect GPS coordinates, and complete registration through cash or online payment options.

It also incorporates offline/pending registration handling to help maintain registration data when network connectivity is unavailable or interrupted.

The application integrates with backend REST APIs for registration management and uses the BillDesk Payment Gateway for online transactions.

⸻

📱 Application Overview

Mine Tags is designed to simplify vehicle tag registration through a mobile-first approach.

The application provides the following capabilities:

* Vehicle information collection and validation.
* Vehicle tag registration.
* Vehicle reissue registration.
* Camera-based image capture.
* Image compression and processing.
* GPS-based location collection.
* Offline and pending registration management.
* Cash and online payment options.
* BillDesk payment gateway integration.
* Payment status verification.
* Registration session management.
* Backend API communication.

⸻

✨ Key Features

1. Vehicle Registration

Provides a structured workflow for registering vehicles and associating the required tag information.

Functionalities:

* Vehicle number validation.
* Mobile number validation.
* Serial number validation.
* Engine number and chassis number validation.
* Registration information management.
* Serial number formatting with the MT prefix.
* User and registration session management.

2. Vehicle Reissue Registration

Supports the reissue registration workflow for vehicles requiring replacement tags.

Functionalities:

* Separate reissue registration handling.
* Additional image capture requirements.
* Vehicle information validation.
* Registration session tracking.

3. Image Capture and Processing

The application captures vehicle-related images as part of the registration process.

Functionalities:

* Camera-based image capture.
* Multiple image validation.
* Image compression to optimize upload size.
* Image processing and conversion.
* Uppercase hexadecimal conversion for backend compatibility.

Technical Implementation:

* Image Picker
* Flutter Image Compression
* Image validation and processing utilities

4. GPS Location Tracking

Captures the device’s geographical coordinates during registration.

Functionalities:

* Current location retrieval.
* Latitude and longitude collection.
* Location association with registration records.
* GPS information management during registration sessions.

5. Offline and Pending Registration Handling

Implements session-based handling to manage registration operations when network connectivity is unavailable or interrupted.

Functionalities:

* Pending registration session management.
* Temporary registration data handling.
* Recovery of incomplete registration workflows.
* Payment and registration status management.

6. Payment Gateway Integration

Supports multiple payment options to complete vehicle tag registration.

Available Payment Methods:

* Cash Payment
* Online Payment

BillDesk Integration:

The application integrates with the BillDesk Payment Gateway to facilitate online payments.

Payment Workflow:

1. User completes vehicle registration details.
2. Application initiates the payment process.
3. Backend generates the required payment transaction information.
4. Application opens the BillDesk payment interface using WebView.
5. User completes the payment.
6. Payment response is received.
7. Payment status is verified through the backend.
8. Registration workflow is updated according to the verified payment status.

Technical Implementation:

* BillDesk Payment Gateway
* Flutter WebView
* Dio HTTP Client
* PaymentStatusService
* PaymentCompletionService
* PaymentSession

⸻

🏗️ Technical Architecture

The application follows a feature-oriented project structure with separation between UI, business logic, repositories, and supporting services.

Architecture Components

Component	Responsibility
Presentation Layer	Screens, widgets, and UI management
State Management	Application state and UI event handling
Repository Layer	Registration and data operations
Service Layer	Business-specific operations and integrations
Network Layer	REST API communication
Models	Request and response data structures
Session Management	Registration and payment session handling

Important Project Components

Component	Responsibility
DioClient	Centralized HTTP client configuration
VehicleRegistrationRepository	Vehicle registration operations
PaymentStatusService	Payment status verification
PaymentCompletionService	Payment completion handling
PaymentSession	Payment session information
BillDeskWebView	BillDesk payment interface
SessionManager	Registration session management
ReissueRegistrationService	Vehicle reissue operations
ImageHelper	Image processing and handling
LogFileManager1	Application logging and file management

⸻

🛠️ Technology Stack

Technology	Purpose
Flutter	Cross-platform application development
Dart	Primary programming language
Dio	REST API communication
Flutter Bloc / Cubit	State management
GetIt	Dependency injection
WebView Flutter	BillDesk payment integration
Image Picker	Camera and image selection
Flutter Image Compression	Image optimization
Geolocator	GPS location services
Shared Preferences / Local Storage	Local application data
REST APIs	Backend communication

⸻

📂 Project Structure

The project follows a feature-oriented folder organization.

lib/
│
├── core/
│   ├── network/
│   │   └── dio_client.dart
│   │
│   ├── services/
│   ├── utils/
│   └── constants/
│
├── features/
│   │
│   ├── vehicle_registration/
│   │   ├── data/
│   │   │   ├── models/
│   │   │   ├── repositories/
│   │   │   └── services/
│   │   │
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   ├── widgets/
│   │   │   └── cubit/
│   │
│   ├── payment/
│   │   ├── services/
│   │   ├── models/
│   │   └── widgets/
│   │
│   └── reissue_registration/
│
├── main.dart
└── ...

Note: The structure above represents the logical organization. Update folder names to match the actual repository.

⸻

⚙️ Installation and Setup

Prerequisites

Before running the application, ensure the following tools are installed:

* Flutter SDK
* Dart SDK
* Android Studio or Visual Studio Code
* Android SDK
* Xcode (for iOS development)
* Git

1. Clone the Repository

git clone <repository-url>

2. Navigate to the Project

cd mine_tags

3. Install Dependencies

flutter pub get

4. Configure Environment

Configure the required backend API URLs and application-specific settings.

Ensure that sensitive information such as API credentials, payment secrets, and private configuration values are not committed to the repository.

5. Run the Application

flutter run

6. Build APK

flutter build apk --release

7. Build App Bundle

flutter build appbundle --release

8. Build for iOS

flutter build ios --release

⸻

🔐 Security Considerations

The application communicates with backend services and integrates with an external payment gateway.

Important security considerations include:

* Secure API communication over HTTPS.
* Avoid exposing API credentials in source code.
* Keep payment encryption and signing operations on the appropriate secure backend.
* Verify payment status through backend APIs.
* Validate payment responses before updating registration status.
* Handle interrupted payment sessions safely.
* Avoid committing production credentials and sensitive configuration files.

⸻

🔄 Application Workflow

The general vehicle registration workflow is:

       Application Launch
              |
              |
      Vehicle Information
              |
              |
      Field Validation
              |
              |
       Image Capture
              |
              |
      Image Processing
              |
              |
      GPS Location Data
              |
              |
     Registration Details
              |
              |
       Payment Selection
          /       \
         /         \
       Cash       Online
                    |
                    |
             BillDesk WebView
                    |
                    |
             Payment Verification
                    |
                    |
          Registration Completion

⸻

🚀 Future Improvements

Potential areas for further enhancement:

* Improved offline data synchronization.
* Enhanced payment failure and recovery handling.
* Better application logging and monitoring.
* Automated unit and integration testing.
* Improved API error handling and retry mechanisms.
* Performance optimization for image processing.
* CI/CD automation for Android and iOS deployments.
* Improved application architecture and maintainability.

⸻

📦 Platform Support

Platform	Support
Android	Supported
iOS	Supported

⸻

👨‍💻 Development

Project Name: Mine Tags
Application ID: com.minetags.app.mine_tags
Framework: Flutter
Language: Dart
Application Type: Vehicle Tag Registration and Management

⸻

📄 License

This project is proprietary software.

Unauthorized copying, distribution, modification, or commercial use is prohibited without appropriate permission from the project owner.
