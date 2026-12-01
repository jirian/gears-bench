import sys, statistics, collections

rows = collections.defaultdict(list)
fails = collections.Counter()
for line in open(sys.argv[1]):
    run, workers, ms, eager, scenario, us = line.split()
    if us == "FAIL":
        fails[(scenario, workers, ms, eager)] += 1
        continue
    rows[(scenario, workers, ms, eager)].append(float(us))

scenarios = sorted({k[0] for k in rows})
eagers = ["true", "false", "adaptive"]
for workers in ["1", "4"]:
    print(f"\n## {workers} worker(s): median us per round trip (min-max), multishot on | off")
    print("| scenario | " + " | ".join(f"ms {ms} eager {e}" for ms in ["true", "false"] for e in eagers) + " |")
    for s in scenarios:
        cells = []
        for ms in ["true", "false"]:
            for e in eagers:
                v = rows.get((s, workers, ms, e), [])
                f = fails.get((s, workers, ms, e), 0)
                cell = f"{statistics.median(v):.2f} ({min(v):.1f}-{max(v):.1f})" if v else "-"
                if f:
                    cell += f" {f}F"
                cells.append(cell)
        print(f"| {s} | " + " | ".join(cells) + " |")
