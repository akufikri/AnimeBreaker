"""Compare independently annotated reference and candidate drawings."""
from math import hypot, isfinite
from pathlib import Path


def normalized(view):
    def point(pair):
        x, y = pair
        if not all(type(n) in (int, float) and isfinite(n) for n in (x, y)):
            raise ValueError("Invalid pixel coordinates")
        return x, y
    x, y = point(view["origin"])
    a, b = point(view["end"])
    dx, dy = a-x, b-y
    scale2 = dx*dx + dy*dy
    if scale2 < 1 or not isfinite(scale2):
        raise ValueError("Invalid reference axis")
    result = {}
    for name, pair in view["points"].items():
        px, py = point(pair)
        u, v = px-x, py-y
        result[name] = ((u*dy-v*dx)/scale2, (u*dx+v*dy)/scale2)
        if not all(isfinite(c) for c in result[name]):
            raise ValueError("Invalid normalization")
    return result


def compare_drawings(lock, data, folder):
    errors, offsets = [], {}
    targets = lock.get("views", {})
    actual = data.get("views", {})
    if not targets or set(targets) != set(actual):
        errors.append("Missing or unmatched drawing views")
    for name, ref in targets.items():
        try:
            view = actual[name]
            tol = ref["tolerance"]
            if type(tol) not in (float, int) or not 0 < tol < 1:
                raise ValueError("Invalid tolerance")
            a, b = normalized(ref), normalized(view)
            if len(a) < 3 or set(a) != set(b):
                raise ValueError("Supply all named landmarks, minimum three")
            for key in a:
                d = hypot(a[key][0]-b[key][0], a[key][1]-b[key][1])
                offsets[name + "/" + key] = round(d, 6)
                if d > tol + 1e-10:
                    errors.append(f"{name}/{key} offset {d:.4f} exceeds {tol}")
        except (KeyError, ValueError, TypeError, AttributeError, OverflowError) as exc:
            errors.append(f"{name}: {exc}")
    for slot in ("construction", "ink", "color", "turnaround", "details"):
        file = data.get("sheets", {}).get(slot)
        if not isinstance(file, str) or not file.strip():
            errors.append("Missing sheet: " + slot)
            continue
        path = Path(folder) / file
        if not path.is_file() or not path.stat().st_size:
            errors.append("Unavailable sheet: " + slot)
    return errors, offsets
