import sys, statistics, collections

rows = collections.defaultdict(list)
fails = collections.Counter()
labels, places, scenarios = [], [], []
for line in open(sys.argv[1]):
    parts = line.split()
    if len(parts) != 6:
        continue
    run, workers, pin, label, scenario, us = parts
    place = f"{workers}w{'' if pin == '-' else ' pin'}"
    for xs, x in ((labels, label), (places, place), (scenarios, scenario)):
        if x not in xs:
            xs.append(x)
    if us == "FAIL":
        fails[(scenario, place, label)] += 1
    else:
        rows[(scenario, place, label)].append(float(us))

scenarios.sort()
for place in places:
    print(f"\n## {place}: median us per round trip (min-max), n per cell")
    print("| scenario | " + " | ".join(labels) + " |")
    print("|---|" + "---:|" * len(labels))
    for s in scenarios:
        cells = []
        for l in labels:
            v = rows.get((s, place, l), [])
            f = fails.get((s, place, l), 0)
            cell = f"{statistics.median(v):.2f} ({min(v):.1f}-{max(v):.1f})" if v else "-"
            if f:
                cell += f" {f}F"
            cells.append(cell)
        print(f"| {s} | " + " | ".join(cells) + " |")
