import argparse
import fcntl
import json
import math
import os
import re
import subprocess
import sys
import time
from contextlib import contextmanager
from dataclasses import asdict, dataclass
from pathlib import Path


THEME = Path(__file__).with_name("style.rasi")
STATE_DIR = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state") / "pomodoro"
STATE_FILE = STATE_DIR / "session.json"
PRESETS = (("Foco", 25), ("Pausa", 5))
# Polybar font selectors are one-based, so T6 selects font-5.
SESSION_ICONS = {"Foco": "%{T6}◎%{T-}", "Pausa": "💤"}
ICON_COLOR = "%{F#4E4B42}"
COUNTDOWN_COLOR = "%{F#3A382F}"


@dataclass(frozen=True)
class Session:
    kind: str
    deadline: float | None = None
    remaining: float = 0

    def seconds_left(self, now):
        if self.deadline is None:
            return self.remaining
        return max(0, self.deadline - now)


def save_session(session):
    if session is None:
        STATE_FILE.unlink(missing_ok=True)
        return

    temporary = STATE_FILE.with_suffix(".tmp")
    temporary.write_text(json.dumps(asdict(session)), encoding="utf-8")
    temporary.replace(STATE_FILE)


def notify_finished(kind):
    message = {"Foco": "Período de foco concluído.", "Pausa": "Pausa concluída."}[kind]
    try:
        subprocess.run(["notify-send", "Pomodoro", message], check=True, timeout=3)
    except (OSError, subprocess.SubprocessError) as error:
        print(f"Pomodoro: {error}", file=sys.stderr)


@contextmanager
def locked_session():
    STATE_DIR.mkdir(parents=True, exist_ok=True, mode=0o700)
    with (STATE_DIR / "lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        try:
            session = Session(**json.loads(STATE_FILE.read_text(encoding="utf-8")))
        except FileNotFoundError:
            session = None

        now = time.time()
        if session is not None and session.seconds_left(now) == 0:
            save_session(None)
            notify_finished(session.kind)
            session = None

        yield session, now


def format_time(seconds):
    minutes, seconds = divmod(math.ceil(seconds), 60)
    return f"{minutes:02d}:{seconds:02d}"


def status(session, now):
    if session is None:
        return "Pomodoro"

    label = session.kind if session.deadline is not None else "Pausado"
    return f"{label} {format_time(session.seconds_left(now))}"


def bar_label(session, now):
    if session is None:
        return ICON_COLOR + "⏱%{F-}"

    icon = SESSION_ICONS[session.kind] if session.deadline is not None else "⏸"
    countdown = format_time(session.seconds_left(now))
    return f"{ICON_COLOR}{icon}{COUNTDOWN_COLOR} {countdown}%{{F-}}"


def watch():
    while True:
        with locked_session() as (session, now):
            label = bar_label(session, now)
        print(label, flush=True)
        time.sleep(1)


def rofi(prompt, *, rows=(), message=None):
    command = ["rofi", "-dmenu", "-theme", str(THEME), "-p", prompt]
    if rows:
        command.extend(["-no-custom", "-format", "i"])
    else:
        command.extend(["-format", "s", "-theme-str", "listview { enabled: false; }"])
    if message:
        command.extend(["-mesg", message])

    result = subprocess.run(command, input="\n".join(rows), text=True, stdout=subprocess.PIPE)
    if result.returncode == 0:
        return result.stdout.strip()
    return None


def choose(prompt, rows, message=None):
    result = rofi(prompt, rows=rows, message=message)
    if result is not None:
        return int(result)
    return None


def choose_duration():
    choice = choose("Tipo de sessão", ("Foco", "Pausa"))
    if choice is None:
        return None

    kind = ("Foco", "Pausa")[choice]
    message = "Digite de 1 a 180 minutos."
    while True:
        result = rofi(f"{kind} · minutos", message=message)
        if result is None:
            return None
        if re.fullmatch(r"[0-9]{1,3}", result):
            minutes = int(result)
            if 1 <= minutes <= 180:
                return kind, minutes
        message = "Informe um número inteiro entre 1 e 180."


def menu():
    with locked_session() as (session, now):
        label = status(session, now)

    if session is None:
        rows = [f"{kind} de {minutes} min" for kind, minutes in PRESETS]
        choice = choose("Pomodoro", [*rows, "Duração personalizada"])
        if choice is None:
            return
        duration = choose_duration() if choice == len(PRESETS) else PRESETS[choice]
        if duration is None:
            return
    else:
        action = "Retomar" if session.deadline is None else "Pausar"
        choice = choose("Pomodoro", (action, "Cancelar sessão"), message=label)
        if choice is None:
            return

    with locked_session() as (current, now):
        if current != session:
            return

        if current is None:
            kind, minutes = duration
            save_session(Session(kind, deadline=now + minutes * 60))
        elif choice == 1:
            save_session(None)
        elif current.deadline is None:
            save_session(Session(current.kind, deadline=now + current.remaining))
        else:
            save_session(Session(current.kind, remaining=current.seconds_left(now)))


def main():
    parser = argparse.ArgumentParser(description="Timer Pomodoro da Polybar")
    parser.add_argument("command", choices=("watch", "menu"))
    args = parser.parse_args()
    try:
        if args.command == "watch":
            watch()
        else:
            menu()
    except BrokenPipeError:
        # The bar closed its output pipe during a reload.
        sys.stdout = None
    except (OSError, ValueError, TypeError) as error:
        print(f"Pomodoro: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
