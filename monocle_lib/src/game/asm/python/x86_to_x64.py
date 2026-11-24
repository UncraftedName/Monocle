import argparse
from pathlib import Path

import procedure


def main():
    arg_parser = argparse.ArgumentParser()
    arg_parser.add_argument("asm_file", type=Path)
    arg_parser.add_argument("--debug_tree", action="store_true")
    args = arg_parser.parse_args()

    source = args.asm_file.read_bytes().decode()

    procs = procedure.find_procedures(source)
    if len(procs) == 0:
        print("No procedures found in source file")
    else:
        for p in procs:
            print(f"Found {p.name} at lines [{p.start_line}-{p.end_line}]")

    print()

    for p in procs:
        print(f"Attempting to parse {p.name}...\n")
        procedure.parse_procedure(p, args.debug_tree)

    if args.debug_tree:
        return


if __name__ == "__main__":
    main()
