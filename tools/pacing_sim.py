"""Coin pacing sim (risk 2): reads design/economy/*.json + tools/pacing_players.json,
steps each player type through the days in 10-minute chunks, and writes docs/Pacing.md.

    python tools/pacing_sim.py [days]      (default 60)

Paper sim only: the game's real rules get built test-first in src/ later; if they
drift from this, the sim is the thing to fix.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ECON = ROOT / "design" / "economy"
STEP_H = 1 / 6  # 10 minutes


def load(name):
    data = json.loads((ECON / name).read_text(encoding="utf-8"))
    return {k: v for k, v in data.items() if not k.startswith("_")}


def tiers(d):
    return [dict(name=k, **v) for k, v in d["tiers"].items()]


NEEDS, CARE = load("needs.json"), load("care.json")
FOOD, TANKS = tiers(load("food.json")), tiers(load("tanks.json"))
COUPONS = load("coupons.json")
GAMES = load("games.json")["games"]
PLAYERS = json.loads((ROOT / "tools" / "pacing_players.json").read_text(encoding="utf-8"))["players"]


class Sim:
    def __init__(self, player, food=0, tank=0, shop=False):
        self.p, self.food, self.tank, self.shop = player, food, tank, shop
        self.coins = 0.0
        self.full, self.dirt, self.junk = 1.0, 0.0, 0.0
        self.starving_h, self.fainted = 0.0, False
        self.since_visit_h = 0.0
        self.earned = {"games": 0.0, "care": 0.0, "idle": 0.0}
        self.bought = {}  # coupon -> count
        self.log = []  # (day, item, price)

    # --- the rules -------------------------------------------------------
    def happiness(self):
        wh, wc = NEEDS["happy_weight_hunger"], NEEDS["happy_weight_clean"]
        return (wh * self.full + wc * (1 - self.dirt)) / (wh + wc)

    def step(self):
        f, t = FOOD[self.food], TANKS[self.tank]
        self.full = max(0.0, self.full - STEP_H / (NEEDS["hunger_hours"] * f["hunger_mult"]))
        gain = min(1 - self.dirt, STEP_H / (NEEDS["dirt_hours"] * t["dirt_mult"]))
        self.dirt += gain
        self.junk += gain * CARE["junk_per_dirt"]
        self.starving_h = self.starving_h + STEP_H if self.full == 0 else 0.0
        if self.starving_h >= NEEDS["starve_faint_hours"]:
            self.fainted = True
        if self.since_visit_h < CARE["offline_cap_hours"]:
            self.add("idle", CARE["idle_per_hour"] * STEP_H * self.happiness() * f["coin_mult"] * t["coin_mult"])
        self.since_visit_h += STEP_H

    def visit(self, day, first_of_day):
        f, t = FOOD[self.food], TANKS[self.tank]
        self.add("care", CARE["feed_pay_full"] * (1 - self.full) * f["coin_mult"] * t["coin_mult"])
        self.full = 1.0
        self.add("care", int(self.junk) * CARE["junk_pay"] * t["coin_mult"])
        self.junk, self.dirt = 0.0, 0.0
        if any(x["unlocks"] == "ball" for x in TANKS[: self.tank + 1]):
            per_visit = CARE["ball_daily_cap"] / len(self.p["visits"])
            self.add("care", min(per_visit, self.p["ball_bonks"] * CARE["ball_tip"]))
        if first_of_day:
            for g in self.p["games"]:
                self.add("games", GAMES[g]["daily_win"] + self.p["repeat_wins"] * GAMES[g]["repeat_win"])
        self.since_visit_h = 0.0
        if self.shop:
            self.spend(day)

    def add(self, kind, amount):
        self.earned[kind] += amount
        self.coins += amount

    # "Spend when I can": buy the cheapest thing she can afford, repeat.
    def options(self):
        out = []
        if self.food + 1 < len(FOOD):
            out.append(("food", FOOD[self.food + 1]["name"], FOOD[self.food + 1]["price"]))
        if self.tank + 1 < len(TANKS):
            out.append(("tank", TANKS[self.tank + 1]["name"], TANKS[self.tank + 1]["price"]))
        for name, base in COUPONS["coupons"].items():
            out.append(("coupon", name, coupon_price(base, self.bought.get(name, 0))))
        return sorted(out, key=lambda o: o[2])

    def spend(self, day):
        while True:
            kind, name, price = self.options()[0]
            if price > self.coins:
                return
            self.coins -= price
            if kind == "food":
                self.food += 1
            elif kind == "tank":
                self.tank += 1
            else:
                self.bought[name] = self.bought.get(name, 0) + 1
                if self.bought[name] > 1:
                    name += f" (#{self.bought[name]})"
            self.log.append((day, name, price))

    def run(self, days):
        visits = sorted(self.p["visits"])
        for day in range(days):
            for step in range(int(24 / STEP_H)):
                hour = step * STEP_H
                for i, v in enumerate(visits):
                    if abs(hour - v) < STEP_H / 2:
                        self.visit(day + 1, i == 0)
                self.step()
        return self


def coupon_price(base, times_bought):
    return round(base * (1 + COUPONS["repeat_rise"]) ** times_bought)


def per_day(player, tier, days=14):
    s = Sim(player, food=tier, tank=tier).run(days)
    return {k: v / days for k, v in s.earned.items()}, s.fainted


# --- report ----------------------------------------------------------------
def main():
    days = int(sys.argv[1]) if len(sys.argv) > 1 else 60
    out = ["# Coin pacing — sim report", "",
           f"_Made by `python tools/pacing_sim.py {days}` from `design/economy/*.json` + `tools/pacing_players.json`. Re-run after changing numbers._", ""]

    out += ["## 1. Coins per day (same food + tank tier)", "",
            "| Player | Tier | Total/day | Games | Care | Idle |", "|---|---|---|---|---|---|"]
    for name, p in PLAYERS.items():
        for tier in (0, 2, 5):
            e, fainted = per_day(p, tier)
            tot = sum(e.values())
            pct = lambda k: f"{e[k]:.0f} ({100 * e[k] / tot:.0f}%)"
            out.append(f"| {name}{' ⚠ faints' if fainted else ''} | {tier + 1} | **{tot:.0f}** | {pct('games')} | {pct('care')} | {pct('idle')} |")
    out.append("")

    base_p = next(iter(PLAYERS.values()))
    inc1 = sum(per_day(base_p, 0)[0].values())
    inc3 = sum(per_day(base_p, 2)[0].values())
    out += [f"## 2. Days of saving per coupon — \"{next(iter(PLAYERS))}\"", "",
            f"Income: tier 1 = {inc1:.0f}/day, tier 3 = {inc3:.0f}/day. Repeat buys rise {COUPONS['repeat_rise']:.0%} each.", "",
            "| Coupon | 1st price | days (t1) | days (t3) | 2nd | 3rd |", "|---|---|---|---|---|---|"]
    for name, base in COUPONS["coupons"].items():
        p2, p3 = coupon_price(base, 1), coupon_price(base, 2)
        out.append(f"| {name} | {base} | {base / inc1:.1f} | {base / inc3:.1f} | {p2} ({p2 / inc1:.1f} d) | {p3} ({p3 / inc1:.1f} d) |")
    out.append("")

    out += [f"## 3. {days}-day timeline — \"spend when I can\" (always buys the cheapest thing she can afford)", ""]
    for name, p in PLAYERS.items():
        s = Sim(p, shop=True).run(days)
        coupons = sum(s.bought.values())
        out += [f"### {name}", "",
                f"Coupons bought: **{coupons}** (one every {days / max(coupons, 1):.1f} days) · ends on food {s.food + 1}, tank {s.tank + 1} · {s.coins:.0f} coins left", "",
                "| Day | Bought | Price |", "|---|---|---|"]
        out += [f"| {d} | {n} | {pr} |" for d, n, pr in s.log]
        out.append("")

    text = "\n".join(out)
    (ROOT / "docs" / "Pacing.md").write_text(text, encoding="utf-8")
    print(text)


if __name__ == "__main__":
    main()
