// Build with the command below:
// clang -O3 -framework Cocoa -framework ApplicationServices -o popup popup.m

#import <Cocoa/Cocoa.h>
#import <ApplicationServices/ApplicationServices.h>

BOOL clickMenuBarItemByIdentifier(NSString *targetIdentifier) {
    // Retry logic for timing issues - sometimes menu items aren't ready immediately
    int maxRetries = 50;
    int retryDelayMs = 12500; // 12.5ms in microseconds

    for (int attempt = 0; attempt < maxRetries; attempt++) {
        if (attempt > 0) {
            usleep(retryDelayMs);
        }

        // Get ControlCenter process
        NSArray *apps = [[NSWorkspace sharedWorkspace] runningApplications];
        pid_t pid = 0;

        for (NSRunningApplication *app in apps) {
            if ([[app bundleIdentifier] isEqualToString:@"com.apple.controlcenter"]) {
                pid = [app processIdentifier];
                break;
            }
        }

        if (pid == 0) continue;

        AXUIElementRef app = AXUIElementCreateApplication(pid);

        // Get children to find menu bar
        CFArrayRef children = NULL;
        AXUIElementCopyAttributeValue(app, kAXChildrenAttribute, (CFTypeRef *)&children);

        if (!children) {
            CFRelease(app);
            continue;
        }

        AXUIElementRef menuBar = NULL;
        for (CFIndex i = 0; i < CFArrayGetCount(children); i++) {
            AXUIElementRef child = (AXUIElementRef)CFArrayGetValueAtIndex(children, i);
            CFStringRef role = NULL;
            AXUIElementCopyAttributeValue(child, kAXRoleAttribute, (CFTypeRef *)&role);

            if (role && CFStringCompare(role, kAXMenuBarRole, 0) == kCFCompareEqualTo) {
                menuBar = child;
                CFRetain(menuBar);
                if (role) CFRelease(role);
                break;
            }
            if (role) CFRelease(role);
        }

        CFRelease(children);

        if (!menuBar) {
            CFRelease(app);
            continue;
        }

        // Get menu bar items and find by identifier
        CFArrayRef items = NULL;
        AXUIElementCopyAttributeValue(menuBar, kAXChildrenAttribute, (CFTypeRef *)&items);

        BOOL found = NO;
        if (items) {
            for (CFIndex i = 0; i < CFArrayGetCount(items); i++) {
                AXUIElementRef item = (AXUIElementRef)CFArrayGetValueAtIndex(items, i);
                CFStringRef identifier = NULL;
                AXUIElementCopyAttributeValue(item, kAXIdentifierAttribute, (CFTypeRef *)&identifier);

                if (identifier) {
                    NSString *ident = (__bridge NSString *)identifier;
                    // Check if identifier matches the target
                    if ([ident isEqualToString:targetIdentifier]) {
                        // Use AXPress action
                        AXUIElementPerformAction(item, kAXPressAction);

                        found = YES;
                        CFRelease(identifier);
                        break;
                    }
                    CFRelease(identifier);
                }
            }
            CFRelease(items);
        }

        CFRelease(menuBar);
        CFRelease(app);

        if (found) {
            return YES;
        }
    }

    return NO;
}

void clickFrontmostAppMenu() {
    NSArray *apps = [[NSWorkspace sharedWorkspace] runningApplications];
    pid_t pid = 0;

    // Find frontmost application
    for (NSRunningApplication *app in apps) {
        if ([app isActive]) {
            pid = [app processIdentifier];
            break;
        }
    }

    if (pid == 0) return;

    AXUIElementRef app = AXUIElementCreateApplication(pid);

    // Get menu bar
    CFArrayRef children = NULL;
    AXUIElementCopyAttributeValue(app, kAXChildrenAttribute, (CFTypeRef *)&children);

    if (!children) {
        CFRelease(app);
        return;
    }

    AXUIElementRef menuBar = NULL;
    for (CFIndex i = 0; i < CFArrayGetCount(children); i++) {
        AXUIElementRef child = (AXUIElementRef)CFArrayGetValueAtIndex(children, i);
        CFStringRef role = NULL;
        AXUIElementCopyAttributeValue(child, kAXRoleAttribute, (CFTypeRef *)&role);

        if (role && CFStringCompare(role, kAXMenuBarRole, 0) == kCFCompareEqualTo) {
            menuBar = child;
            CFRetain(menuBar);
            if (role) CFRelease(role);
            break;
        }
        if (role) CFRelease(role);
    }

    CFRelease(children);

    if (!menuBar) {
        CFRelease(app);
        return;
    }

    // Click first menu bar item (app menu)
    CFArrayRef items = NULL;
    AXUIElementCopyAttributeValue(menuBar, kAXChildrenAttribute, (CFTypeRef *)&items);

    if (items && CFArrayGetCount(items) > 0) {
        AXUIElementRef item = (AXUIElementRef)CFArrayGetValueAtIndex(items, 0);
        AXUIElementPerformAction(item, kAXPressAction);
    }

    if (items) CFRelease(items);
    CFRelease(menuBar);
    CFRelease(app);
}

int main(int argc, char *argv[]) {
    @autoreleasepool {
        if (argc < 2) {
            fprintf(stderr, "Usage: %s [wifi|bluetooth|widget|control-center|app-menu]\n", argv[0]);
            return 1;
        }

        if (strcmp(argv[1], "wifi") == 0) {
            if (!clickMenuBarItemByIdentifier(@"com.apple.menuextra.wifi")) {
                fprintf(stderr, "Failed to find Wi-Fi menu item\n");
                return 1;
            }
        }
        else if (strcmp(argv[1], "bluetooth") == 0) {
            if (!clickMenuBarItemByIdentifier(@"com.apple.menuextra.bluetooth")) {
                fprintf(stderr, "Failed to find Bluetooth menu item\n");
                return 1;
            }
        }
        else if (strcmp(argv[1], "widget") == 0) {
            if (!clickMenuBarItemByIdentifier(@"com.apple.menuextra.clock")) {
                fprintf(stderr, "Failed to find Clock menu item\n");
                return 1;
            }
        }
        else if (strcmp(argv[1], "control-center") == 0) {
            if (!clickMenuBarItemByIdentifier(@"com.apple.menuextra.controlcenter")) {
                fprintf(stderr, "Failed to find Control Center menu item\n");
                return 1;
            }
        }
        else if (strcmp(argv[1], "app-menu") == 0) {
            clickFrontmostAppMenu();
        }
        else {
            fprintf(stderr, "Unknown command: %s\n", argv[1]);
            return 1;
        }
    }
    return 0;
}
