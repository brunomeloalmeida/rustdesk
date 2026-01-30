# Flutter Login Page Integration Guide

## Overview
A new `LoginPage` has been created at `flutter/lib/pages/login_page.dart`. This page handles user authentication before allowing access to the main application.

## File Created
- **Location**: `flutter/lib/pages/login_page.dart`
- **Exports**: `LoginPage` widget (StatefulWidget)
- **Status**: Ready for integration

## Architecture

### States
The login page has 4 states:
- `AuthState.idle`: Waiting for user input (initial state)
- `AuthState.loading`: Authenticating with server
- `AuthState.error`: Authentication failed, showing error message
- `AuthState.success`: Authentication succeeded, navigating to home

### Components
1. **Username TextField**: Required field with prefix icon
2. **Password TextField**: Obscured input with visibility toggle
3. **Error Display**: Red alert box showing authentication errors
4. **Login Button**: Disabled during loading, shows spinner while authenticating
5. **Validation**: Local validation before sending to server

## Integration Steps

### Step 1: Update imports in main.dart
Add the import to `flutter/lib/main.dart`:
```dart
import 'package:flutter_hbb/pages/login_page.dart';
```

### Step 2: Add Authentication Check
Modify the home page logic in `main.dart` to check if user is authenticated:

**Current code** (lines 507-512):
```dart
home: isDesktop
    ? const DesktopTabPage()
    : isWeb
        ? WebHomePage()
        : HomePage(),
```

**Should become** (conditional based on authentication status):
```dart
home: gFFI.userModel.isAuthenticated()
    ? (isDesktop
        ? const DesktopTabPage()
        : isWeb
            ? WebHomePage()
            : HomePage())
    : const LoginPage(),
```

### Step 3: Add Authentication Method to FFI/Rust Bridge
Create a bridge method in the FFI layer to call Rust for authentication.

**File**: `flutter/lib/models/platform_model.dart`

Add method to PlatformFFI class:
```dart
Future<bool> authenticate(String username, String password) async {
  try {
    // This will call the Rust backend via FFI
    // Implementation depends on your FFI setup
    final result = await bind.authenticate(username, password);
    
    if (result) {
      // Store credentials and mark as authenticated
      await Config.setOption('username', username);
      await Config.setOption('password', password);
      // Update authentication state
      gFFI.userModel.setAuthenticated(true);
    }
    
    return result;
  } catch (e) {
    debugPrint('Authentication error: $e');
    return false;
  }
}
```

### Step 4: Update UserModel to Track Authentication
**File**: `flutter/lib/models/platform_model.dart` (or `user_model.dart`)

Add authentication tracking:
```dart
class UserModel extends ChangeNotifier {
  bool _isAuthenticated = false;
  
  bool isAuthenticated() => _isAuthenticated;
  
  void setAuthenticated(bool value) {
    _isAuthenticated = value;
    notifyListeners();
  }
}
```

### Step 5: Uncomment and Test FFI Call in login_page.dart
**File**: `flutter/lib/pages/login_page.dart`

In the `_authenticate()` method (around line 84), replace the simulation with:
```dart
Future<bool> _authenticate(String username, String password) async {
  try {
    // Call the platformFFI authenticate method
    final result = await platformFFI.authenticate(username, password);
    return result;
  } catch (e) {
    debugPrint('Auth error: $e');
    rethrow;
  }
}
```

### Step 6: Update Navigation
Modify the `_navigateToHome()` method if you need different home pages:
```dart
void _navigateToHome() {
  if (isDesktop) {
    Get.offNamed('/desktop_home');
    // Or directly navigate to DesktopTabPage
    Get.offAll(() => const DesktopTabPage());
  } else {
    Get.offAll(() => HomePage());
  }
}
```

## Styling Notes

### Colors
- Primary Orange: `#FC681D` (RustDesk brand color)
- Used for buttons and text highlights

### Responsiveness
- The page adapts to both mobile and desktop layouts
- Uses `SafeArea` for safe padding
- `SingleChildScrollView` for overflow handling on small screens

### Dark Mode Support
- Respects system theme and app theme settings
- Uses `Theme.of(context)` for color consistency
- Error boxes have theme-aware colors

## Customization Points

### To change error message styling:
Edit the error Container in `build()` method around line 180.

### To change button appearance:
Edit the `ElevatedButton` styleFrom properties around line 210.

### To add logo/image:
Replace the text logo section (around line 115) with:
```dart
Image.asset('assets/rustdesk_logo.png', height: 80)
```

## Testing Checklist

- [ ] Login page appears when app starts (before Home)
- [ ] Username field validates (required)
- [ ] Password field validates (required)
- [ ] Password toggle shows/hides text
- [ ] Loading spinner appears during authentication
- [ ] Error messages display on failure
- [ ] Success navigates to home page
- [ ] Theme switches between light/dark modes
- [ ] Layout is responsive on mobile and desktop

## Future Enhancements

1. **Remember Me**: Add checkbox to save credentials
2. **Forgot Password**: Link to password recovery
3. **Signup**: Option to create new account
4. **Social Login**: Google, GitHub integration (if needed)
5. **Biometric Auth**: Fingerprint/Face ID for mobile
6. **Token Refresh**: Handle token expiration
7. **Session Management**: Auto-logout on timeout

## FFI Integration Notes

The authentication method expects a response from Rust. The Rust side should:
1. Receive username/password
2. Send AuthRequest to rendezvous server
3. Wait for AuthResponse
4. Return success/failure to Flutter

This aligns with the `AuthRequest`/`AuthResponse` protocol added to the server.

## Troubleshooting

### Common Issues:
1. **"platformFFI not found"** → Import `platform_model.dart`
2. **"LoginPage not found"** → Check file path and import
3. **Navigation doesn't work** → Ensure GetX is properly initialized
4. **TextField not responding** → Check TextEditingController lifecycle

## Related Files
- `flutter/lib/main.dart` - Main app entry, needs home page logic update
- `flutter/lib/models/platform_model.dart` - FFI bridge, needs authenticate method
- `flutter/lib/utils/platform_channel.dart` - Platform channel setup
- `src/rendezvous_mediator.rs` - Rust side authentication logic
