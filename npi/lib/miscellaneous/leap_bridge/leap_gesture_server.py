"""Server bridge che inoltra tracking e gesture Leap Motion alla UI Miscellanea."""
import os
import sys
if sys.platform == "win32":
    os.add_dll_directory(r"C:\Program Files\Ultraleap\LeapSDK\leapc_cffi")
    sys.path.insert(0, r"C:\Program Files\Ultraleap\LeapSDK")
elif sys.platform == "darwin":
    sys.path.insert(
        0,
        "/Applications/Ultraleap Hand Tracking.app/Contents/LeapSDK/leapc_cffi",
    )
import asyncio
import json
import time
import websockets
import leap

SERVER_HOST = "0.0.0.0"
SERVER_PORT = 8765

# Parametri di taratura per Ultraleap Tracking 6.2.0
SWIPE_VELOCITY_THRESHOLD = 650.0  # mm/s minimi per riconoscere uno swipe
SWIPE_COOLDOWN = 0.75             # Secondi di pausa tra due swipe
PINCH_COOLDOWN = 0.80             # Secondi di pausa tra due pinch
POSE_HOLD_TIME = 0.45             # Secondi di mantenimento per mano aperta / pugno chiuso
SMOOTHING_ALPHA = 0.35            # 0.0 - 1.0 (più basso = più fluido)
TILT_ENTER_THRESHOLD = 0.55       # Componente verticale della direzione del palmo
TILT_EXIT_THRESHOLD = 0.35        # Isteresi: ritorno alla zona neutra

connected_clients = set()


def clamp(val: float, min_val: float = 0.0, max_val: float = 1.0) -> float:
    return max(min_val, min(max_val, val))


def update_tilt_direction(direction_y: float, current: str) -> str:
    if current == "tiltUp":
        if direction_y <= -TILT_ENTER_THRESHOLD:
            return "tiltDown"
        return "neutral" if direction_y < TILT_EXIT_THRESHOLD else current
    if current == "tiltDown":
        if direction_y >= TILT_ENTER_THRESHOLD:
            return "tiltUp"
        return "neutral" if direction_y > -TILT_EXIT_THRESHOLD else current
    if direction_y >= TILT_ENTER_THRESHOLD:
        return "tiltUp"
    if direction_y <= -TILT_ENTER_THRESHOLD:
        return "tiltDown"
    return "neutral"


async def broadcast(payload: dict):
    if not connected_clients:
        return
    message = json.dumps(payload)
    await asyncio.gather(
        *(client.send(message) for client in list(connected_clients)),
        return_exceptions=True,
    )


async def flutter_client_handler(websocket):
    connected_clients.add(websocket)
    print(f"[Flutter] Client connesso ({len(connected_clients)} attivi)")
    try:
        await websocket.wait_closed()
    finally:
        connected_clients.discard(websocket)
        print(f"[Flutter] Client disconnesso ({len(connected_clients)} attivi)")


class LeapBridgeListener(leap.Listener):
    def __init__(self, loop: asyncio.AbstractEventLoop, queue: asyncio.Queue):
        super().__init__()
        self.loop = loop
        self.queue = queue
        self.last_swipe_time = 0.0
        self.last_pinch_time = 0.0
        self.current_pose = None
        self.pose_start_time = 0.0
        self.pose_triggered = False
        self.smooth_x = 0.5
        self.smooth_y = 0.5
        self.was_hand_detected = False
        self.was_pinching = False
        self.tilt_direction = "neutral"

    def _emit(self, payload: dict):
        def _put():
            if self.queue.full():
                try:
                    self.queue.get_nowait()
                except asyncio.QueueEmpty:
                    pass
            self.queue.put_nowait(payload)

        self.loop.call_soon_threadsafe(_put)

    def on_connection_event(self, event):
        print("[Ultraleap 6.2.0] Connesso al servizio di tracking")

    def on_device_event(self, event):
        print("[Ultraleap 6.2.0] Sensore Leap Motion rilevato e attivo")

    def on_tracking_event(self, event):
        now = time.time()
        hands = event.hands

        # 1. Nessuna mano rilevata
        if not hands:
            self.current_pose = None
            self.pose_triggered = False
            self.was_pinching = False
            self.tilt_direction = "neutral"
            if self.was_hand_detected:
                self.was_hand_detected = False
                self._emit({
                    "type": "tracking",
                    "handDetected": False,
                    "x": round(self.smooth_x, 3),
                    "y": round(self.smooth_y, 3),
                    "progress": 0.0,
                })
            return

        self.was_hand_detected = True
        hand = hands[0]

        # 2. Normalizzazione coordinate palmo (mm -> 0.0..1.0)
        pos = hand.palm.position
        raw_x = (pos.x + 140.0) / 280.0
        raw_y = 1.0 - ((pos.y - 90.0) / 240.0)

        self.smooth_x = SMOOTHING_ALPHA * clamp(raw_x) + (1.0 - SMOOTHING_ALPHA) * self.smooth_x
        self.smooth_y = SMOOTHING_ALPHA * clamp(raw_y) + (1.0 - SMOOTHING_ALPHA) * self.smooth_y

        # 3. Pose sostenute: mano aperta (openHand) / pugno chiuso (closedFist)
        grab = hand.grab_strength
        pinch = hand.pinch_strength
        self.was_pinching = self.was_pinching and pinch >= 0.65

        # La direzione dal palmo alle dita consente di distinguere l'inclinazione
        # dalla posizione della mano; tra le soglie resta una zona neutra ampia.
        next_tilt_direction = update_tilt_direction(
            hand.palm.direction.y,
            self.tilt_direction,
        )
        if next_tilt_direction != self.tilt_direction:
            self.tilt_direction = next_tilt_direction
            if self.tilt_direction != "neutral":
                print(f"[Gesto] {self.tilt_direction}")
                self._emit({
                    "type": "gesture",
                    "gesture": self.tilt_direction,
                })

        detected_pose = None
        if grab >= 0.85:
            detected_pose = "closedFist"
        elif grab <= 0.12 and pinch < 0.30:
            detected_pose = "openHand"

        progress = 0.0
        if detected_pose != self.current_pose:
            self.current_pose = detected_pose
            self.pose_start_time = now
            self.pose_triggered = False
        elif self.current_pose is not None and not self.pose_triggered:
            elapsed = now - self.pose_start_time
            progress = clamp(elapsed / POSE_HOLD_TIME)
            if elapsed >= POSE_HOLD_TIME:
                self.pose_triggered = True
                print(f"[Gesto] {self.current_pose}")
                self._emit({
                    "type": "gesture",
                    "gesture": self.current_pose,
                })

        # Invia coordinate continue per HUD / cursore
        self._emit({
            "type": "tracking",
            "handDetected": True,
            "x": round(self.smooth_x, 3),
            "y": round(self.smooth_y, 3),
            "progress": round(progress, 2),
        })

        # 4. Pinch rapido
        if (
            pinch >= 0.88
            and grab < 0.85
            and not self.was_pinching
            and (now - self.last_pinch_time) >= PINCH_COOLDOWN
        ):
            self.last_pinch_time = now
            self.was_pinching = True
            print("[Gesto] pinch")
            self._emit({
                "type": "gesture",
                "gesture": "pinch",
            })

        # 5. Swipe basato sulla velocità del palmo (mm/s)
        vel = hand.palm.velocity
        vx, vy = vel.x, vel.y
        if (now - self.last_swipe_time) >= SWIPE_COOLDOWN:
            if abs(vx) >= SWIPE_VELOCITY_THRESHOLD and abs(vx) > abs(vy) * 1.3:
                self.last_swipe_time = now
                gesture_name = "swipeRight" if vx > 0 else "swipeLeft"
                print(f"[Gesto] {gesture_name}")
                self._emit({
                    "type": "gesture",
                    "gesture": gesture_name,
                })
            elif abs(vy) >= SWIPE_VELOCITY_THRESHOLD and abs(vy) > abs(vx) * 1.3:
                self.last_swipe_time = now
                gesture_name = "swipeUp" if vy > 0 else "swipeDown"
                print(f"[Gesto] {gesture_name}")
                self._emit({
                    "type": "gesture",
                    "gesture": gesture_name,
                })


async def broadcaster_loop(queue: asyncio.Queue):
    while True:
        payload = await queue.get()
        await broadcast(payload)


async def main():
    loop = asyncio.get_running_loop()
    queue = asyncio.Queue(maxsize=64)

    listener = LeapBridgeListener(loop, queue)
    connection = leap.Connection()
    connection.add_listener(listener)

    print(f"Avvio server gestuale su ws://{SERVER_HOST}:{SERVER_PORT} ...")
    async with websockets.serve(flutter_client_handler, SERVER_HOST, SERVER_PORT):
        with connection.open():
            connection.set_tracking_mode(leap.TrackingMode.Desktop)
            await broadcaster_loop(queue)


if __name__ == "__main__":
    asyncio.run(main())

