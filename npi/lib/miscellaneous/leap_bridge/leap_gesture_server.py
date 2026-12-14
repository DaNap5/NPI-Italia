import os
import sys

if sys.platform == "win32":
    os.add_dll_directory(r"C:\Program Files\Ultraleap\LeapSDK\leapc_cffi")
sys.path.insert(0, r"C:\Program Files\Ultraleap\LeapSDK")

import asyncio
import json
import math
import time
import websockets
import leap

SERVER_HOST = "0.0.0.0"
SERVER_PORT = 8765

# 1. Cubo di Interazione 3D (ROI) in millimetri — strettamente frontale e centrale
ROI_X_MIN, ROI_X_MAX = -120.0, 120.0
ROI_Y_MIN, ROI_Y_MAX = 120.0, 320.0
ROI_Z_MIN, ROI_Z_MAX = -90.0, 90.0
ROI_HYSTERESIS = 15.0  # Margine extra in uscita per evitare sfarfallii sui bordi

SMOOTHING_ALPHA = 0.28  # 0.0 - 1.0 (più basso = cursore più stabile)

# 2. Filtri di stabilità (velocità massima del palmo in mm/s)
MAX_SPEED_PINCH = 220.0
MAX_SPEED_NAV = 250.0

# 3. Soglie e hold time per Pinch singolo irrigidito
PINCH_ENTER = 0.90
PINCH_EXIT = 0.35
PINCH_HOLD = 0.12
PINCH_MAX_GRAB = 0.65

# 4. Soglie e hold time per Pugno chiuso (ritorno Home)
FIST_ENTER = 0.88
FIST_EXIT = 0.30
FIST_HOLD = 0.65

# 5. Soglie e hold time per Tilt Verticale (cambio sezione — usa palm.direction.y)
TILT_V_ENTER = 0.65
TILT_V_EXIT = 0.25
TILT_V_HOLD = 0.35

# 6. Soglie e hold time per Tilt Laterale (cambio pillola — usa palm.normal.x)
TILT_L_ENTER = 0.72
TILT_L_PRONATION_ENTER = 0.67
TILT_L_EXIT = 0.28
TILT_L_HOLD = 0.35
TILT_MAX_GRAB = 0.60

# 7. Cooldown asimmetrici (secondi): (blocco_pinch, blocco_navigazione)
COOLDOWNS = {
    "pinch": (0.35, 0.60),
    "tiltUp": (0.85, 1.10),
    "tiltDown": (0.85, 1.10),
    "tiltLeft": (0.75, 0.95),
    "tiltRight": (0.75, 0.95),
    "closedFist": (0.90, 1.20),
}

connected_clients = set()


def clamp(val: float, min_val: float = 0.0, max_val: float = 1.0) -> float:
    return max(min_val, min(max_val, val))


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

        self.smooth_x = 0.5
        self.smooth_y = 0.5
        self.was_hand_detected = False

        # Cooldown asimmetrici globali
        self.pinch_blocked_until = 0.0
        self.nav_blocked_until = 0.0

        # Stati macchine a stati
        self.pinch_start_time = None
        self.pinch_locked = False

        self.fist_start_time = None
        self.fist_locked = False

        self.tilt_v_candidate = None
        self.tilt_v_start_time = None
        self.tilt_v_locked = False

        self.tilt_l_candidate = None
        self.tilt_l_start_time = None
        self.tilt_l_locked = False

    def _emit(self, payload: dict):
        def _put():
            if self.queue.full():
                try:
                    self.queue.get_nowait()
                except asyncio.QueueEmpty:
                    pass
            self.queue.put_nowait(payload)

        self.loop.call_soon_threadsafe(_put)

    def _reset_gesture_states(self):
        self.pinch_start_time = None
        self.pinch_locked = False
        self.fist_start_time = None
        self.fist_locked = False
        self.tilt_v_candidate = None
        self.tilt_v_start_time = None
        self.tilt_v_locked = False
        self.tilt_l_candidate = None
        self.tilt_l_start_time = None
        self.tilt_l_locked = False

    def _emit_gesture(self, gesture_name: str, now: float):
        pinch_cd, nav_cd = COOLDOWNS.get(gesture_name, (0.75, 1.0))
        self.pinch_blocked_until = max(self.pinch_blocked_until, now + pinch_cd)
        self.nav_blocked_until = max(self.nav_blocked_until, now + nav_cd)
        print(f"[Gesto] {gesture_name}")
        self._emit({
            "type": "gesture",
            "gesture": gesture_name,
        })

    def _is_in_roi(self, pos, margin: float = 0.0) -> bool:
        return (
            (ROI_X_MIN - margin) <= pos.x <= (ROI_X_MAX + margin)
            and (ROI_Y_MIN - margin) <= pos.y <= (ROI_Y_MAX + margin)
            and (ROI_Z_MIN - margin) <= pos.z <= (ROI_Z_MAX + margin)
        )

    def _select_hand_in_roi(self, hands):
        margin = ROI_HYSTERESIS if self.was_hand_detected else 0.0
        valid = [h for h in hands if self._is_in_roi(h.palm.position, margin)]
        if not valid:
            return None
        center_y = (ROI_Y_MIN + ROI_Y_MAX) / 2.0
        return min(
            valid,
            key=lambda h: (
                h.palm.position.x ** 2
                + (h.palm.position.y - center_y) ** 2
                + h.palm.position.z ** 2
            ),
        )

    def on_connection_event(self, event):
        print("[Ultraleap 6.2.0] Connesso al servizio di tracking")

    def on_device_event(self, event):
        print("[Ultraleap 6.2.0] Sensore Leap Motion rilevato e attivo")

    def on_tracking_event(self, event):
        now = time.time()
        hand = self._select_hand_in_roi(event.hands)

        # 1. Nessuna mano dentro il cubo ROI
        if hand is None:
            self._reset_gesture_states()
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

        # 2. Normalizzazione coordinate dentro il cubo ROI
        pos = hand.palm.position
        raw_x = (pos.x - ROI_X_MIN) / (ROI_X_MAX - ROI_X_MIN)
        raw_y = 1.0 - ((pos.y - ROI_Y_MIN) / (ROI_Y_MAX - ROI_Y_MIN))

        self.smooth_x = SMOOTHING_ALPHA * clamp(raw_x) + (1.0 - SMOOTHING_ALPHA) * self.smooth_x
        self.smooth_y = SMOOTHING_ALPHA * clamp(raw_y) + (1.0 - SMOOTHING_ALPHA) * self.smooth_y

        vel = hand.palm.velocity
        speed = math.sqrt(vel.x * vel.x + vel.y * vel.y + vel.z * vel.z)
        grab = hand.grab_strength
        pinch = hand.pinch_strength

        progress = 0.0

        # 3. Pugno chiuso (closedFist) con hold time e rilascio obbligatorio
        if self.fist_locked:
            if grab <= FIST_EXIT:
                self.fist_locked = False
        elif grab >= FIST_ENTER and speed < MAX_SPEED_NAV and now >= self.nav_blocked_until:
            if self.fist_start_time is None:
                self.fist_start_time = now
            elapsed = now - self.fist_start_time
            progress = max(progress, clamp(elapsed / FIST_HOLD))
            if elapsed >= FIST_HOLD:
                self.fist_locked = True
                self.fist_start_time = None
                self._emit_gesture("closedFist", now)
        else:
            self.fist_start_time = None

        # 4. Pinch singolo irrigidito (hold + esclusione pugno + rilascio obbligatorio)
        if self.pinch_locked:
            if pinch <= PINCH_EXIT:
                self.pinch_locked = False
        elif (
            pinch >= PINCH_ENTER
            and grab < PINCH_MAX_GRAB
            and speed < MAX_SPEED_PINCH
            and now >= self.pinch_blocked_until
        ):
            if self.pinch_start_time is None:
                self.pinch_start_time = now
            elif (now - self.pinch_start_time) >= PINCH_HOLD:
                self.pinch_locked = True
                self.pinch_start_time = None
                self._emit_gesture("pinch", now)
        else:
            self.pinch_start_time = None

        # 5. Tilt Verticale (cambio sezione) — basato su palm.direction.y
        dir_y = hand.palm.direction.y
        if self.tilt_v_locked:
            if abs(dir_y) <= TILT_V_EXIT:
                self.tilt_v_locked = False
        else:
            candidate_v = None
            if grab < TILT_MAX_GRAB and speed < MAX_SPEED_NAV and now >= self.nav_blocked_until:
                if dir_y >= TILT_V_ENTER:
                    candidate_v = "tiltUp"
                elif dir_y <= -TILT_V_ENTER:
                    candidate_v = "tiltDown"

            if candidate_v != self.tilt_v_candidate:
                self.tilt_v_candidate = candidate_v
                self.tilt_v_start_time = now if candidate_v is not None else None
            elif candidate_v is not None and self.tilt_v_start_time is not None:
                elapsed = now - self.tilt_v_start_time
                progress = max(progress, clamp(elapsed / TILT_V_HOLD))
                if elapsed >= TILT_V_HOLD:
                    self.tilt_v_locked = True
                    self.tilt_v_candidate = None
                    self.tilt_v_start_time = None
                    self._emit_gesture(candidate_v, now)

        # 6. Tilt Laterale (cambio pillola) — basato su palm.normal.x e lateralità mano
        norm_x = hand.palm.normal.x
        is_right_hand = hand.type == leap.HandType.Right
        right_thresh = TILT_L_PRONATION_ENTER if is_right_hand else TILT_L_ENTER
        left_thresh = TILT_L_ENTER if is_right_hand else TILT_L_PRONATION_ENTER

        if self.tilt_l_locked:
            if abs(norm_x) <= TILT_L_EXIT:
                self.tilt_l_locked = False
        else:
            candidate_l = None
            if (
                self.tilt_v_candidate is None
                and grab < TILT_MAX_GRAB
                and speed < MAX_SPEED_NAV
                and now >= self.nav_blocked_until
            ):
                if norm_x <= -left_thresh:
                    candidate_l = "tiltLeft"
                elif norm_x >= right_thresh:
                    candidate_l = "tiltRight"

            if candidate_l != self.tilt_l_candidate:
                self.tilt_l_candidate = candidate_l
                self.tilt_l_start_time = now if candidate_l is not None else None
            elif candidate_l is not None and self.tilt_l_start_time is not None:
                elapsed = now - self.tilt_l_start_time
                progress = max(progress, clamp(elapsed / TILT_L_HOLD))
                if elapsed >= TILT_L_HOLD:
                    self.tilt_l_locked = True
                    self.tilt_l_candidate = None
                    self.tilt_l_start_time = None
                    self._emit_gesture(candidate_l, now)

        # Invia coordinate continue + progresso hold per HUD / cursore
        self._emit({
            "type": "tracking",
            "handDetected": True,
            "x": round(self.smooth_x, 3),
            "y": round(self.smooth_y, 3),
            "progress": round(progress, 2),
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