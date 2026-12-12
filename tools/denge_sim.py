"""v2.0 ücretsiz oyuncu senaryosu. Çalıştır: python tools/denge_sim.py"""
import math
import random
import re
from pathlib import Path

CONFIG = (Path(__file__).resolve().parents[1] / "src/shared/Config.lua").read_text(encoding="utf8")


def table_rows(pattern):
    rows = re.findall(pattern, CONFIG)
    if not rows:
        raise ValueError(pattern)
    return rows


RARITIES = [tuple(map(float, row)) for row in table_rows(
    r"Chance = ([\d.]+), Income = (\d+), MissionMult = ([\d.]+)")]
TANKS = [(name, int(price), int(gate), float(mult)) for name, price, gate, mult in
         table_rows(r"(\w+) = \{ Order = \d+, Price = (\d+), Rebirths = (\d+), Speed = [\d.]+, PowerMult = ([\d.]+)")]
MISSIONS = [tuple(map(int, row)) for row in table_rows(
    r"BaseRobots = (\d+), MaxRobots = (\d+), RewardPerRobot = (\d+), CompletionBonus = (\d+)")]
BENCHES = [tuple(map(int, row)) for row in table_rows(r'Id = "b\d+", Rebirths = (\d+), Power = (\d+)')]


def simulate(seed, offline=True, secret=True):
    rng = random.Random(seed)
    cash, power, rebirth, tank = 350, 0, 0, 0
    bought, reset, ratios = {"starter": 0}, {}, {}
    inventory = []
    mission_gold = base_gold = trips = 0
    for day in range(1, 121):
        slots = 4 + sum(rebirth >= gate for gate in (3, 6, 10))
        rate = sum(inventory[:slots]) * 0.5
        if offline and day > 1:
            cash += rate * 3600
            base_gold += rate * 3600
        for minute in range(1, 61):
            elapsed = (day - 1) * 60 + minute
            rate = sum(inventory[:slots]) * 0.5
            base_gold += rate * 60
            cash += rate * 60
            if minute <= 30 and minute % 3 == 0:
                base, cap, pay, bonus = MISSIONS[trips % 2]
                level = min(2, 1 + trips // 2)
                scale = 1 + 0.3 * (level - 1)
                mult = 1 + 0.25 * math.log10(1 + power)
                earned = math.floor(math.floor(bonus * scale) * mult)
                for _ in range(min(cap, base + (level - 1) // 2)):
                    chance, income, prize = rng.choices(RARITIES, weights=[r[0] for r in RARITIES])[0]
                    if not secret and income == max(r[1] for r in RARITIES):
                        income = prize = 1
                    inventory.append(income)
                    earned += math.floor(math.floor(pay * scale) * prize * mult)
                inventory.sort(reverse=True)
                del inventory[7:]
                cash += earned
                mission_gold += earned
                trips += 1
                if trips == 1:
                    cash -= 750  # Flood için yüzdürücü
            elif 30 < minute <= 55:
                for _ in range(60):
                    bench = max(rate for gate, rate in BENCHES if gate <= rebirth)
                    power += bench * (1 + 0.5 * rebirth) * TANKS[tank][3]
                    if power >= math.floor(500 * 2.2 ** rebirth):
                        power = 0
                        rebirth += 1
                        reset[rebirth] = elapsed
            if tank + 1 < len(TANKS):
                name, price, gate, _ = TANKS[tank + 1]
                if cash >= price and rebirth >= gate:
                    cash -= price
                    tank += 1
                    bought[name] = elapsed
        if day in (1, 7, 30, 120):
            ratios[day] = round(base_gold / mission_gold, 2)
    return reset, bought, ratios


if __name__ == "__main__":
    for title, offline, secret in (("Temel", True, True), ("Çevrimdışı yok", False, True),
                                  ("Secret yerine Common", True, False)):
        resets, tanks, ratios = simulate(42, offline, secret)
        print(title, "rebirth (oyun dakikası)", {i: resets.get(i) for i in (1, 5, 10)})
        print("Tanklar", tanks, "birikimli üs/görev", ratios)
