import subprocess, time, sys, os, Quartz

round_dir = sys.argv[1] if len(sys.argv) > 1 else "screenshots/round1"
os.makedirs(round_dir, exist_ok=True)
app_path = os.path.abspath("build/Build/Products/Debug/Detent.app")

def post_cmd(command, arg=""):
    swift_code = f'''
import Foundation
DistributedNotificationCenter.default().postNotificationName(
    Notification.Name("com.detent.app.automation"),
    object: nil,
    userInfo: ["command": "{command}", "arg": "{arg}"],
    deliverImmediately: true
)
'''
    subprocess.run(["swift", "-e", swift_code], check=True)

def find_window_id(pid, min_width=300):
    wins = Quartz.CGWindowListCopyWindowInfo(Quartz.kCGWindowListOptionOnScreenOnly, Quartz.kCGNullWindowID)
    best = None
    for w in wins:
        if w.get("kCGWindowOwnerPID") == pid and w.get("kCGWindowLayer") == 0:
            bounds = w.get("kCGWindowBounds", {})
            if bounds.get("Width", 0) >= min_width:
                best = w.get("kCGWindowNumber")
                break
    return best

def capture(wid, name):
    out = os.path.join(round_dir, name)
    subprocess.run(["screencapture", "-l", str(wid), "-x", out], check=True)
    return out

def sample_ps(pid):
    out = subprocess.check_output(["ps", "-o", "%cpu=,rss=", "-p", str(pid)]).decode().strip()
    return out

# Launch real .app
proc = subprocess.Popen(["open", "-n", "-W", app_path])
time.sleep(2.2)

# Find Detent PID
pids = subprocess.check_output(["pgrep", "-x", "Detent"]).decode().split()
pid = int(pids[-1])
wid = None
for _ in range(20):
    wid = find_window_id(pid)
    if wid: break
    time.sleep(0.25)

if not wid:
    print("ERROR: Could not find Detent window")
    subprocess.run(["kill", str(pid)])
    sys.exit(1)

print(f"Detent launched PID={pid} WID={wid}")
print(f"Initial ps (cpu, rss KB): {sample_ps(pid)}")

# 1. First launch Light Mode + strike animation frame sequence
post_cmd("appearance", "light")
time.sleep(0.4)
capture(wid, "01_light_first_launch.png")

post_cmd("strike", "0.50,0.50")
time.sleep(0.06)
capture(wid, "02_strike_frame_1.png")
time.sleep(0.10)
capture(wid, "03_strike_frame_2.png")
time.sleep(0.14)
capture(wid, "04_strike_frame_3.png")

# Wait for waves to fully settle and check idle CPU
time.sleep(1.2)
print(f"Idle after strike ps (cpu, rss KB): {sample_ps(pid)}")

# 2. Dismiss onboarding, interact with Test Bench (Toggle ON, Detent step 9, Crown step 7, Confirm)
post_cmd("dismissOnboarding")
post_cmd("kit", "2") # Leica Brass
post_cmd("role", "toggleOn")
post_cmd("toggle")
post_cmd("detent", "9")
post_cmd("crown", "7")
post_cmd("confirm")
time.sleep(0.25)
capture(wid, "05_light_leica_active.png")

# 3. Dark Mode + AI Material Sculptor (real on-device FoundationModels!)
post_cmd("appearance", "dark")
post_cmd("role", "click")
post_cmd("sculpt", "crisp ceramic watch bezel click")
time.sleep(3.5) # Let FoundationModels complete
capture(wid, "06_dark_ai_sculpted.png")

# 4. Rapid clicking stress test (20 strikes) + memory check
for i in range(20):
    x = 0.25 + (i % 5) * 0.12
    y = 0.30 + (i // 5) * 0.12
    post_cmd("strike", f"{x:.2f},{y:.2f}")
    time.sleep(0.03)
time.sleep(1.2)
print(f"After 20 rapid strikes idle ps (cpu, rss KB): {sample_ps(pid)}")

# 5. Export Sheet
post_cmd("exportSheet", "open")
time.sleep(0.5)
capture(wid, "07_dark_export_sheet.png")
post_cmd("exportSheet", "close")
time.sleep(0.3)

# 6. Compact minimum window resize (940x640)
post_cmd("appearance", "light")
post_cmd("resize", "940x640")
time.sleep(0.4)
capture(wid, "08_compact_940x640.png")

# 7. Error state (empty sculpt prompt) + Alert LED + Kyoto Ceramic on huge window (1560x960)
post_cmd("resize", "1560x960")
post_cmd("kit", "1") # Kyoto Ceramic
post_cmd("alert")
post_cmd("sculpt", "")
time.sleep(0.35)
capture(wid, "09_large_error_and_alert.png")

# 8. Restore default size and quit cleanly
post_cmd("resize", "1240x780")
time.sleep(0.2)
subprocess.run(["osascript", "-e", 'tell application "Detent" to quit'], check=False)
time.sleep(0.5)
try:
    os.kill(pid, 15)
except ProcessLookupError:
    pass
print("Round capture complete.")
