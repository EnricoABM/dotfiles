import html
import json
import os
import shlex
import sqlite3
import sys
from contextlib import closing
from dataclasses import asdict, dataclass
from pathlib import Path


SCRIPT = Path(__file__).resolve()
DATABASE = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state") / "todo/tasks.sqlite3"


@dataclass(frozen=True)
class View:
    completed: bool = False
    screen: str = "list"
    task_id: int | None = None


def open_database():
    DATABASE.parent.mkdir(parents=True, exist_ok=True, mode=0o700)
    db = sqlite3.connect(DATABASE)
    db.row_factory = sqlite3.Row
    db.execute("""
        CREATE TABLE IF NOT EXISTS tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            completed INTEGER NOT NULL DEFAULT 0 CHECK (completed IN (0, 1)),
            priority INTEGER NOT NULL CHECK (priority BETWEEN 0 AND 2),
            position INTEGER NOT NULL
        )
    """)
    return db


def list_tasks(db, completed):
    if completed:
        return db.execute("SELECT * FROM tasks WHERE completed = 1 ORDER BY id DESC").fetchall()
    return db.execute("""
        SELECT * FROM tasks WHERE completed = 0
        ORDER BY position DESC, id DESC
    """).fetchall()


def migrate_order(db):
    if db.execute("PRAGMA user_version").fetchone()[0] != 0:
        return

    # Positions used to be scoped to each priority. Preserve the visible order.
    db.execute("""
        WITH ordered AS MATERIALIZED (
            SELECT id, ROW_NUMBER() OVER (ORDER BY priority, position, id) AS new_position
            FROM tasks WHERE completed = 0
        )
        UPDATE tasks SET position = ordered.new_position
        FROM ordered WHERE tasks.id = ordered.id
    """)
    db.execute("PRAGMA user_version = 1")


def next_position(db):
    return db.execute("""
        SELECT COALESCE(MAX(position), 0) + 1 FROM tasks
        WHERE completed = 0
    """).fetchone()[0]


def move_task(db, task, direction):
    neighbors = db.execute("""
        SELECT id, position FROM tasks WHERE completed = 0
        ORDER BY position DESC, id DESC
    """).fetchall()
    index = next(index for index, row in enumerate(neighbors) if row["id"] == task["id"])
    destination = index + direction
    if not 0 <= destination < len(neighbors):
        return "A tarefa já está no limite da lista."

    other = neighbors[destination]
    db.executemany("UPDATE tasks SET position = ? WHERE id = ?", (
        (other["position"], task["id"]),
        (task["position"], other["id"]),
    ))
    return "Ordem atualizada."


def header(key, value):
    print(f"\0{key}\x1f{value}")


def row(text, **options):
    attributes = "\x1f".join(f"{key}\x1f{value}" for key, value in options.items())
    print(f"{text}\0{attributes}")


def render(view, tasks=(), task=None, message=""):
    header("data", json.dumps(asdict(view)))
    header("use-hot-keys", "true")
    header("no-custom", "false" if view.screen in ("new", "edit") else "true")
    # Rofi reads this flag from the current view before handling the next key.
    header("keep-filter", "true" if view.screen == "new" else "false")
    header("keep-selection", "false")
    active_tab = "completed" if view.completed else "pending"
    if view.screen == "new":
        active_tab = "add"
    styles = {
        True: "background-color: #4E4B42; text-color: #DEDAC8;",
        False: "background-color: #C4BFA6; text-color: #3A382F;",
    }
    header("theme", " ".join(
        f"button-{tab} {{ {styles[tab == active_tab]} }}" for tab in ("pending", "completed", "add")
    ))

    if view.screen == "list":
        header("prompt", "Buscar concluídas" if view.completed else "Buscar pendentes")
        if not tasks and not message:
            message = "Nenhuma tarefa concluída." if view.completed else "Nenhuma tarefa pendente."
        header("message", html.escape(message))
        for item in tasks:
            row(item["name"], info=f"task:{item['id']}")
        if not tasks:
            row(" ", nonselectable="true")
        return

    if view.screen in ("new", "edit"):
        header("prompt", "Nome" if view.screen == "new" else "Novo nome")
        detail = "" if task is None else f"Nome atual · {task['name']}  |  "
        header("message", html.escape(detail + (message or "Digite o nome e pressione Ctrl+Enter.")))
        row("Voltar", info="back")
        return

    header("prompt", "Tarefa")
    header("message", html.escape(task["name"]))
    if view.screen == "actions":
        row("Reabrir" if view.completed else "Concluir", info="toggle")
        row("Editar", info="edit")
        if not view.completed:
            row("Reordenar", info="order")
        row("Remover", info="remove")
    elif view.screen == "order":
        row("Mover para cima", info="up")
        row("Mover para baixo", info="down")
    elif view.screen == "remove":
        row("Confirmar remoção", info="confirm-remove", urgent="true")
    row("Voltar", info="back")


def handle_event(db, view, event, selection, text):
    listing = View(view.completed)
    if event == "10":
        return View(), ""
    if event == "11":
        return View(completed=True), ""
    if event == "12":
        return View(view.completed, "new"), ""
    if event == "13":
        return listing, ""
    if event == "14":
        if view.screen == "new":
            return View(completed=True), ""
        return (View() if view.completed else view), ""
    if event == "15":
        if view.screen == "new":
            return view, ""
        return View(completed=True, screen="new" if view.completed else "list"), ""

    if selection.startswith("task:") and event == "1" and view.screen == "list":
        return View(view.completed, "actions", int(selection.removeprefix("task:"))), ""

    task = None
    if view.task_id is not None:
        task = db.execute("SELECT * FROM tasks WHERE id = ?", (view.task_id,)).fetchone()
        if task is None or bool(task["completed"]) != view.completed:
            return listing, "A tarefa não está mais nesta aba."

    if view.screen in ("new", "edit") and event == "2":
        name = text.strip()
        if not name or "\x1f" in name or len(name.splitlines()) != 1:
            return view, "Digite um nome em uma única linha."
        if task is None:
            # Keep populating the legacy NOT NULL column for existing databases.
            db.execute("INSERT INTO tasks (name, priority, position) VALUES (?, 1, ?)",
                       (name, next_position(db)))
            return View(), ""
        db.execute("UPDATE tasks SET name = ? WHERE id = ?", (name, task["id"]))
        return listing, ""

    if event != "1":
        return view, ""
    if selection == "back":
        if view.screen in ("order", "remove"):
            return View(view.completed, "actions", view.task_id), ""
        return listing, ""
    if task is None:
        return view, ""

    if view.screen == "actions":
        if selection in ("edit", "order", "remove"):
            return View(view.completed, selection, view.task_id), ""
        if selection == "toggle":
            if view.completed:
                db.execute("UPDATE tasks SET completed = 0, position = ? WHERE id = ?",
                           (next_position(db), task["id"]))
            else:
                db.execute("UPDATE tasks SET completed = 1 WHERE id = ?", (task["id"],))
            return listing, ""

    if view.screen == "order" and selection in ("up", "down"):
        if not view.completed:
            return listing, move_task(db, task, -1 if selection == "up" else 1)
        return listing, ""
    if view.screen == "remove" and selection == "confirm-remove":
        db.execute("DELETE FROM tasks WHERE id = ?", (task["id"],))
        return listing, ""
    return view, ""


def script_mode():
    event = os.environ.get("ROFI_RETV", "0")
    view = View(**json.loads(os.environ.get("ROFI_DATA") or "{}"))
    try:
        with closing(open_database()) as db, db:
            # Read the current order and apply any changes under the same lock.
            db.execute("BEGIN IMMEDIATE")
            migrate_order(db)
            if event == "0":
                view, message = View(), ""
            else:
                view, message = handle_event(db, view, event, os.environ.get("ROFI_INFO", ""),
                                             os.environ.get("ROFI_INPUT", ""))
            tasks = list_tasks(db, view.completed) if view.screen == "list" else ()
            task = None
            if view.task_id is not None:
                task = db.execute("SELECT * FROM tasks WHERE id = ?", (view.task_id,)).fetchone()
                if task is None or bool(task["completed"]) != view.completed:
                    view, task, message = View(view.completed), None, "A tarefa não está mais nesta aba."
                    tasks = list_tasks(db, view.completed)
        render(view, tasks, task, message)
    except (OSError, sqlite3.Error) as error:
        print(f"Tarefas: {error}", file=sys.stderr)
        render(View(view.completed), message="Não foi possível acessar as tarefas.")


def launch():
    command = shlex.join([sys.executable, str(SCRIPT), "mode"])
    os.execvp("rofi", [
        "rofi", "-modi", f"tarefas:{command}", "-show", "tarefas",
        "-theme", str(SCRIPT.with_name("style.rasi")),
        "-no-sort", "-scroll-method", "0",
        "-kb-move-char-back", "Control+b", "-kb-move-char-forward", "Control+f",
        "-kb-custom-3", "Alt+n",
        "-kb-custom-4", "Alt+Left",
        "-kb-custom-5", "Left", "-kb-custom-6", "Right",
    ])


if __name__ == "__main__":
    if sys.argv[1:2] == ["mode"]:
        script_mode()
    else:
        launch()
