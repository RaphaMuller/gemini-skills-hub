import os
import re
import json
import argparse
from collections import defaultdict

def scan_codebase(base_dir=None, json_output=False):
    if not base_dir:
        base_dir = os.getcwd()

    scan_folders = ["app", "components", "contexts", "hooks", "lib"]
    css_path = os.path.join(base_dir, "app", "globals.css")

    tw_arbitrary_regex = re.compile(r'[\w\-]+-\[#([0-9a-fA-F]{3,8})\](?:/[0-9]+)?')
    tw_custom_token_regex = re.compile(
        r'\b(?:bg|text|border|ring|fill|stroke|from|to|via|outline|accent|shadow)-'
        r'(wine-\d+|cream-\d+|mauve-\d+|espresso-\d+|red-primary(?:-[\w]+)?)\b'
    )

    arbitrary_findings = defaultdict(list)
    tokens_used = defaultdict(list)
    total_arbitrary_count = 0

    for folder in scan_folders:
        folder_path = os.path.join(base_dir, folder)
        if not os.path.exists(folder_path):
            continue

        for root, _, files in os.walk(folder_path):
            for file in files:
                if not file.endswith((".tsx", ".ts", ".css")):
                    continue

                filepath = os.path.join(root, file)
                rel_path = os.path.relpath(filepath, base_dir).replace("\\", "/")

                with open(filepath, "r", encoding="utf-8", errors="ignore") as f:
                    for line_idx, line in enumerate(f, start=1):
                        for match in tw_arbitrary_regex.finditer(line):
                            hex_val = "#" + match.group(1).upper()
                            arbitrary_findings[hex_val].append({
                                "file": rel_path,
                                "line": line_idx,
                                "class": match.group(0),
                                "snippet": line.strip()
                            })
                            total_arbitrary_count += 1

                        for match in tw_custom_token_regex.finditer(line):
                            token = match.group(1)
                            tokens_used[token].append({
                                "file": rel_path,
                                "line": line_idx,
                                "class": match.group(0)
                            })

    # Leitura do globals.css para checar tokens ausentes
    css_content = ""
    if os.path.exists(css_path):
        with open(css_path, "r", encoding="utf-8", errors="ignore") as f:
            css_content = f.read()

    missing_tokens = {}
    total_missing_token_occurrences = 0
    for token, occs in tokens_used.items():
        css_var = f"--color-{token}"
        if css_var not in css_content:
            missing_tokens[token] = occs
            total_missing_token_occurrences += len(occs)

    # Identifica status da cor institucional PGFN
    pgfn_unified = True
    pgfn_divergences = []
    if "#8B0000" in arbitrary_findings:
        pgfn_unified = False
        pgfn_divergences.append("#8B0000 (DarkRed não-oficial em login)")

    result = {
        "metrics": {
            "arbitrary_hex_count": total_arbitrary_count,
            "distinct_hex_count": len(arbitrary_findings),
            "missing_tokens_count": len(missing_tokens),
            "missing_tokens_occurrences": total_missing_token_occurrences,
            "pgfn_unified": "Sim (red-primary)" if pgfn_unified else "Não (divergência detectada)"
        },
        "arbitrary_details": arbitrary_findings,
        "missing_tokens_details": missing_tokens,
        "pgfn_divergences": pgfn_divergences
    }

    if json_output:
        print(json.dumps(result, indent=2))
        return

    print("=" * 70)
    print(" FIX_COLORS - AUDITORIA DE DESIGN SYSTEM E CORES")
    print("=" * 70)
    print(f"• Classes arbitrárias [#HEX]: {total_arbitrary_count} ocorrências ({len(arbitrary_findings)} cores distintas)")
    print(f"• Tokens de tema ausentes no globals.css: {len(missing_tokens)} tokens ({total_missing_token_occurrences} ocorrências)")
    print(f"• Vermelho PGFN unificado: {result['metrics']['pgfn_unified']}")
    print("-" * 70)

    if arbitrary_findings:
        print("\n[!] DETALHE DAS CLASSES ARBITRÁRIAS:")
        for hex_code, items in arbitrary_findings.items():
            print(f"  • {hex_code} ({len(items)}x):")
            for item in items[:3]:
                print(f"      - {item['file']}:{item['line']} -> {item['class']}")
            if len(items) > 3:
                print(f"      - ... e mais {len(items) - 3} ocorrência(s)")

    if missing_tokens:
        print("\n[!] DETALHE DOS TOKENS FANTASMAS (AUSENTES NO globals.css):")
        for token, items in missing_tokens.items():
            print(f"  • {token} ({len(items)}x):")
            for item in items[:2]:
                print(f"      - {item['file']}:{item['line']} -> {item['class']}")

    print("=" * 70)

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Audita cores no projeto")
    parser.add_argument("--dir", help="Diretório base do projeto", default=None)
    parser.add_argument("--json", help="Retorna saída em JSON", action="store_true")
    args = parser.parse_args()

    scan_codebase(base_dir=args.dir, json_output=args.json)
