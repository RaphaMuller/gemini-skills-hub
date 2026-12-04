import argparse
import os
import re
from datetime import datetime

def slugify(text: str) -> str:
    text = text.lower()
    text = re.sub(r'[^a-z0-9]+', '-', text)
    return text.strip('-')[:50]

def main():
    parser = argparse.ArgumentParser(description="Salva anotação de issue técnica no formato eureca.")
    parser.add_argument("--title", required=True, help="Título da descoberta")
    parser.add_argument("--context", required=True, help="Contexto Técnico")
    parser.add_argument("--bottleneck", required=True, help="Gargalo ou problema atual")
    parser.add_argument("--resolution", required=True, help="Resolução proposta")
    parser.add_argument("--next-steps", required=True, help="Impactos e Próximos Passos")
    parser.add_argument("--output-dir", default=None, help="Diretório de saída (default: tasks_onboarding no cwd)")

    args = parser.parse_args()

    # Define o diretório de saída
    target_dir = args.output_dir
    if not target_dir:
        target_dir = os.path.join(os.getcwd(), "tasks_onboarding")

    os.makedirs(target_dir, exist_ok=True)

    # Identifica o próximo número de issue
    existing_files = [f for f in os.listdir(target_dir) if f.endswith(".md")]
    next_idx = len(existing_files) + 1
    filename = f"ISSUE-{next_idx:02d}_{slugify(args.title)}.md"
    file_path = os.path.join(target_dir, filename)

    now_str = datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    content = f"""# {args.title}

* **Data de Registro:** {now_str}
* **Status:** Aberta / Backlog Técnico

---

## 1. Contexto Técnico
{args.context}

---

## 2. Gargalo / Problema Atual
{args.bottleneck}

---

## 3. Resolução Proposta
{args.resolution}

---

## 4. Impactos e Próximos Passos
{args.next_steps}
"""

    with open(file_path, "w", encoding="utf-8") as f:
        f.write(content)

    print(f"[OK] Issue registrada com sucesso: {file_path}")

if __name__ == "__main__":
    main()
