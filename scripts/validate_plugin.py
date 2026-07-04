#!/usr/bin/env python3
"""Validador estructural del plugin context-flow-framework.

Verifica manifiestos, frontmatter de agentes y skills, hooks y scripts.
Uso: python3 scripts/validate_plugin.py   (exit 0 = OK, 1 = errores)
"""
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ERRORS: list[str] = []
WARNINGS: list[str] = []


def error(msg: str) -> None:
    ERRORS.append(msg)


def warn(msg: str) -> None:
    WARNINGS.append(msg)


def parse_frontmatter(path: Path) -> dict:
    text = path.read_text(encoding="utf-8")
    m = re.match(r"^---\s*\n(.*?)\n---\s*\n", text, re.DOTALL)
    if not m:
        error(f"{path.relative_to(ROOT)}: sin frontmatter YAML")
        return {}
    fm: dict = {}
    current_key = None
    for line in m.group(1).splitlines():
        km = re.match(r"^([A-Za-z_-]+):\s*(.*)$", line)
        if km:
            current_key = km.group(1)
            fm[current_key] = km.group(2).strip()
        elif current_key and line.strip():
            fm[current_key] = (fm.get(current_key, "") + " " + line.strip()).strip()
    return fm


def check_json(path: Path) -> dict | None:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception as e:
        error(f"{path.relative_to(ROOT)}: JSON inválido — {e}")
        return None


def main() -> int:
    # 1. Manifiestos
    plugin = check_json(ROOT / ".claude-plugin" / "plugin.json")
    marketplace = check_json(ROOT / ".claude-plugin" / "marketplace.json")

    if plugin:
        for field in ("name", "version", "description"):
            if not plugin.get(field):
                error(f"plugin.json: falta el campo '{field}'")
        for agent_ref in plugin.get("agents", []):
            if not (ROOT / agent_ref).exists():
                error(f"plugin.json: agente declarado no existe: {agent_ref}")
        if "commands" in plugin:
            error("plugin.json: 'commands' es legacy en v2 — usar skills/")

    if plugin and marketplace:
        mp_plugins = marketplace.get("plugins", [])
        if mp_plugins and mp_plugins[0].get("version") != plugin.get("version"):
            error(
                f"Versiones desalineadas: plugin.json={plugin.get('version')} "
                f"vs marketplace.json={mp_plugins[0].get('version')}"
            )
        owner_email = marketplace.get("owner", {}).get("email", "")
        if "example.com" in owner_email:
            error("marketplace.json: email placeholder (example.com)")

    # 2. Agentes: frontmatter con name, description, tools, model
    for agent_file in sorted((ROOT / "agents").glob("*.md")):
        fm = parse_frontmatter(agent_file)
        rel = agent_file.relative_to(ROOT)
        for field in ("name", "description"):
            if not fm.get(field):
                error(f"{rel}: frontmatter sin '{field}'")
        if not fm.get("tools"):
            warn(f"{rel}: sin allowlist de tools (heredará todos)")
        if fm.get("model") not in (None, "", "inherit", "sonnet", "haiku", "opus", "fable"):
            warn(f"{rel}: model '{fm.get('model')}' no reconocido")
        body = agent_file.read_text(encoding="utf-8")
        if "## Idioma y Localización" in body or "## Protocolo de Error Handling" in body:
            error(f"{rel}: contiene sección duplicada (debe referenciar rules/)")

    # 3. Skills: SKILL.md con description
    skills_dir = ROOT / "skills"
    if not skills_dir.exists():
        error("No existe el directorio skills/")
    else:
        for skill_dir in sorted(p for p in skills_dir.iterdir() if p.is_dir()):
            skill_md = skill_dir / "SKILL.md"
            if not skill_md.exists():
                error(f"skills/{skill_dir.name}: falta SKILL.md")
                continue
            fm = parse_frontmatter(skill_md)
            if not fm.get("description"):
                error(f"skills/{skill_dir.name}/SKILL.md: frontmatter sin 'description'")
            lines = skill_md.read_text(encoding="utf-8").count("\n")
            if lines > 500:
                warn(f"skills/{skill_dir.name}/SKILL.md: {lines} líneas (>500, recomendación oficial)")

    # 4. hooks.json válido y scripts referenciados existen
    hooks_file = ROOT / "hooks" / "hooks.json"
    hooks = check_json(hooks_file) if hooks_file.exists() else None
    if hooks:
        blob = json.dumps(hooks)
        for m in re.finditer(r"\$\{CLAUDE_PLUGIN_ROOT\}/([^\"\\ ]+)", blob):
            ref = ROOT / m.group(1)
            if not ref.exists():
                error(f"hooks.json referencia script inexistente: {m.group(1)}")

    # 5. Scripts shell: sintaxis
    for script in list((ROOT / "scripts").rglob("*.sh")) + [ROOT / "bin" / "cff-init"]:
        if script.exists():
            r = subprocess.run(["bash", "-n", str(script)], capture_output=True, text=True)
            if r.returncode != 0:
                error(f"{script.relative_to(ROOT)}: error de sintaxis bash — {r.stderr.strip()}")

    # 6. Reglas compartidas existen
    for rule in ("idioma.md", "error-handling.md", "planner-contract.md"):
        if not (ROOT / "rules" / rule).exists():
            error(f"Falta regla compartida: rules/{rule}")

    # 7. Placeholders prohibidos en archivos publicables
    for pub in ("README.md", "CHANGELOG.md"):
        p = ROOT / pub
        if p.exists() and "YOUR_USERNAME" in p.read_text(encoding="utf-8"):
            error(f"{pub}: contiene placeholder YOUR_USERNAME")

    # Reporte
    for w in WARNINGS:
        print(f"  ▲ WARN  {w}")
    for e in ERRORS:
        print(f"  ✘ ERROR {e}")
    print(f"\n{len(ERRORS)} errores, {len(WARNINGS)} advertencias")
    return 1 if ERRORS else 0


if __name__ == "__main__":
    sys.exit(main())
