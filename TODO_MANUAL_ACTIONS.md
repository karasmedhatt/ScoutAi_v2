# ScoutAI Migration - Manual Actions Required

## Immediate Actions

### 1. Install New Dependencies

```bash
cd d:\Dev\ScoutAI
flutter pub get
```

This will install:
- flutter_bloc: ^8.1.3
- equatable: ^2.0.5
- go_router: ^13.0.0

### 2. Delete Old Provider Files

```bash
Remove-Item lib\providers\auth_provider.dart -Force
Remove-Item lib\providers\feed_provider.dart -Force
```

Or manually delete:
- `d:\Dev\ScoutAI\lib\providers\auth_provider.dart`
- `d:\Dev\ScoutAI\lib\providers\feed_provider.dart`

### 3. Run Code Analysis

```bash
flutter analyze
```

Expected: No errors or warnings

### 4. Test the Application

```bash
flutter run
```

**Critical Test Points:**
- [ ] App launches to login screen (not crash)
- [ ] Login navigation works
- [ ] Register flow works
- [ ] Feed loads posts and reels
- [ ] Like/bookmark actions work
- [ ] Profile screen displays
- [ ] Logout navigates to login

---

## Features Requiring Implementation

The following features have placeholder buttons/TODOs but need implementation:

### Authentication
- [ ] **Forgot Password Flow** - Button exists in LoginScreen (line 163-170)

### Feed Features
- [ ] **Notifications** - IconButton in FeedScreen app bar (line 57-62)
- [ ] **Messages** - IconButton in FeedScreen app bar (line 63-68)
- [ ] **Comments** - All post and reel cards have comment buttons

### Profile Features
- [ ] **Edit Profile** - Button in ProfileScreen (line 156-169)
- [ ] **Connect with Users** - Button in ProfileScreen for non-own profiles (line 171-193)
- [ ] **Message Users** - Button in ProfileScreen for non-own profiles
- [ ] **Saved Posts** - Settings menu item (line 509-518)
- [ ] **Privacy & Policy** - Settings menu item (line 519-525)
- [ ] **Help & FAQs** - Settings menu item (line 526-532)

### Upload
- [ ] **Upload Feature** - FloatingActionButton appears when Upload tab is selected in MainScaffold (line 87-97)

### Discover
- [ ] **Location Filter** - Filter sheet item (line 214-224)
- [ ] **Experience Level Filter** - Filter sheet item (line 225-235)
- [ ] **Club Filter** - Filter sheet item (line 236-246)
- [ ] **View User Profile** - Tapping user cards (line 122-127)

### Network
- [ ] **View Profile** - Tapping connections (line 80-82)
- [ ] **Message Connection** - Message button (line 72-79)

---

## Code Quality Checks

### Search for Remaining Provider References

Run these searches to ensure complete migration:

```bash
# Search for Provider imports (should find 0 results)
Select-String -Pattern "import 'package:provider" -Path .\lib\**\*.dart

# Search for  Consumer widgets (should find 0 results)
Select-String -Pattern "Consumer<" -Path .\lib\**\*.dart

# Search for old navigation (should find few/no results)
Select-String -Pattern "MaterialPageRoute" -Path .\lib\**\*.dart
```

---

## Optional Enhancements

### Add Bloc Observer for Debugging

Create `lib/utils/app_bloc_observer.dart`:

```dart
import 'package:flutter_bloc/flutter_bloc.dart';

class AppBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    print('${bloc.runtimeType} $change');
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    print('${bloc.runtimeType} $error $stackTrace');
    super.onError(bloc, error, stackTrace);
  }
}
```

Then in `main.dart`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Add this line
  Bloc.observer = AppBlocObserver();
  
  await Supabase.initialize(...);
  runApp(const ScoutAIApp());
}
```

### Add Deep Linking Support

GoRouter supports deep links out of the box. To enable:

1. Configure Android deep links in `android/app/src/main/AndroidManifest.xml`
2. Configure iOS deep links in `ios/Runner/Info.plist`
3. Add additional routes in `router.dart` for deep link paths

---

## Troubleshooting

### Issue: "The name 'Provider' is not defined"

**Solution:** Ensure `flutter pub get` was run and old Provider code was removed.

### Issue: Navigation not working

**Solution:** Check that all Navigator.push/pushReplacement calls were replaced with context.go/push.

### Issue: "AuthState is ambiguous"

**Solution:** Already fixed in auth_cubit.dart with `import 'package:supabase_flutter/supabase_flutter.dart' as supabase;`

### Issue: State not updating in UI

**Solution:** Ensure widgets use `BlocBuilder` or `BlocConsumer`, not direct cubit access.

---

## Verification Checklist

- [ ] Dependencies installed (`flutter pub get`)
- [ ] Old provider files deleted
- [ ] No analyzer errors (`flutter analyze`)
- [ ] App builds successfully
- [ ] Login/logout flow works
- [ ] Feed loads and displays
- [ ] User interactions work (like, bookmark, share)
- [ ] Navigation flows correctly
- [ ] Back button behaves as expected

---

## Support

If you encounter issues during migration:

1. Check the [walkthrough.md](file:///C:/Users/c2d/.gemini/antigravity/brain/80b29589-946b-48bc-92ae-22c9e39f5a39/walkthrough.md) for detailed changes
2. Review [implementation_plan.md](file:///C:/Users/c2d/.gemini/antigravity/brain/80b29589-946b-48bc-92ae-22c9e39f5a39/implementation_plan.md) for architecture details
3. Check Flutter Bloc documentation: https://bloclibrary.dev
4. Check GoRouter documentation: https://pub.dev/packages/go_router
