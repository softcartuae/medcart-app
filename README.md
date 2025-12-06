Deep Project Analysis: Armaan Mini Market
This document provides a comprehensive technical analysis of the Armaan Mini Market Flutter application. It details the architecture, data flow, feature implementations, and key business logic.

1. Architecture Overview
The project follows a Feature-First, Layered Architecture using GetX for state management, dependency injection, and routing.

Layers
Presentation Layer (lib/presentation/):
Contains UI screens (page), logic (controller), and sometimes view-specific models.
State Management: GetxController is used extensively. Obx and GetBuilder are used for reactive UI updates.
Domain/Business Logic:
Embedded primarily within the Controllers. There is no distinct "Domain" layer (e.g., UseCases), which is typical for medium-sized Flutter apps.
Data Layer (lib/data/):
API Client: ApiService and BottomApiService handle HTTP requests.
Models: POJO (Plain Old Java Object) classes for JSON serialization/deserialization.
Storage: GetStorage is used for persisting tokens, user preferences, and local cart data.
2. Core Features & Data Flow
A. Authentication & User Session
Files: LoginController.dart, SignupController.dart, OtpField.dart

Flow:

Sign Up:
Input: User enters details + Mobile Number.
OTP: SignupController triggers FirebaseAuth.instance.verifyPhoneNumber.
Verification: User enters OTP -> FirebaseAuth.instance.signInWithCredential.
Registration: On Firebase success, the app calls the backend API /api/register with user details + fcm_token.
Post-Auth: Access Token is stored in GetStorage. Local cart items are synced to the server.
Login:
Input: Mobile Number + Password.
API Call: POST /api/login with fcm_token.
Response: Returns access_token, user object, and shop_id.
Storage: Token and User ID are saved locally.
Cart Sync: LoginController iterates through locally stored cart items and calls cartController.postCartItems() for each to sync them to the server.
B. Home & Product Discovery
Files: HomeController.dart, ApiService.dart, Models.dart

Context Switching: The app behaves differently based on the selected "Service Type" (Grocery vs Laundry), stored in GetStorage key selectedButton.

Flow:

Initialization: HomeController.onInit reads selectedButton.
Data Fetching:
Grocery: Calls fetchCategories() (/api/product-categories) and fetchSingle() (Promotions).
Laundry: Calls fetchLaundry() (/api/product-categories?type=laundry).
AJ: Calls fetchAjProducts().
Popular Products: Fetched via /api/products/popular. If logged in, it uses the token; otherwise, it fetches a public list.
Display: Data is bound to RxList variables (categories, popularProducts), which update the UI automatically.
C. Cart Management (Complex)
Files: CartController.dart, CartModel.dart

The app implements a Hybrid Cart System to support both guest and authenticated users.

Logic:

Guest User:
Items are added to cartItems (RxList).
Persisted to local storage via GetStorage().write('cartItems', ...).
Authenticated User:
Items are added to fetchedcartItems.
Sync: Every add/remove action triggers an API call (POST /api/carts or POST /api/carts/remove).
Fetch: On app start/login, fetchCartItems() calls GET /api/carts to retrieve the server-side state.
Laundry Specifics:
Laundry items include a services list (e.g., "Ironing", "Dry Clean") inside the cart item object, whereas Grocery items do not.
D. Checkout & Order Placement
Files: CartController.dart, DeliveryTimeController.dart

Flow:

Preparation: User selects Delivery Time, Address, and Payment Method.
Payload Construction: CartController.postOrder() builds a massive JSON object:
{
  "type": "grocery",
  "shop_id": "...",
  "payment": { "method": "cash" },
  "delivery_charge": 10.0,
  "total": { "count": 5, "amount": 150.0 },
  "items": [ ... ]
}
Execution: POST /api/orders.
Post-Order:
Local cart is cleared.
User is redirected to Completedpage or CustomBottomNavBar.
E. Order Tracking
Files: MyOrderController.dart

List: fetchOrder() calls GET /api/orders. Results are filtered by type (grocery/laundry).
Detail: fetchOrderview(id) calls GET /api/orders/{id}.
Cancel: cancelOrder(id) calls POST /api/orders/cancel.
3. Key Data Models
Models (Product Wrapper)
The primary product entity. It wraps a ProductModel and adds context-specific fields like price (which might differ by shop), discount, and popular status.

Fields: id, shopId, productId, price, discount, product (nested ProductModel).
CartItem
Handles the duality of Grocery vs Laundry.

Fields: productId, quantity, price, services (List of Service).
4. API Endpoints Summary
Base URL: http://165.232.178.223:2300
Auth: /api/login, /api/register, /api/validate-mobile
Products: /api/products, /api/product-categories, /api/products/popular
Cart: /api/carts (GET/POST), /api/carts/remove
Orders: /api/orders (GET/POST), /api/orders/cancel
5. Technical Observations
State Management: The app relies heavily on GetX for everything (State, Dependency Injection, Routing, Snackbars, Dialogs).
Hardcoded Values: The API URL and some logic (like shop_id defaults) are hardcoded in Api.dart.
Error Handling: Most API calls have basic try-catch blocks that print errors to the console. User feedback is provided via Get.snackbar.
Localization: The app is fully localized (En/Ar/Es) using flutter_localizations and TranslationService.