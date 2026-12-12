"""Denge deneyi: Yağız'ın denge_sim.py modelini parametreli çalıştırır.
Değişkenler: secret geliri, çevrim dışı oran, üs taban geliri, görev seviyesi tavanı.
Kullanım: python denge_deney.py <repo_yolu>
"""
import math, random, sys, statistics
sys.path.insert(0, sys.argv[1] + "/tools")
import denge_sim as D

def simulate(seed, secret_income=150, offline_rate=0.5, base_income=0.5, level_cap=2, level_every=2):
    rng = random.Random(seed)
    rar = [(c, (secret_income if inc == 150 else inc), m) for c, inc, m in D.RARITIES]
    cash, power, rebirth, tank = 350, 0, 0, 0
    bought, reset, ratios = {}, {}, {}
    inventory = []
    mission_gold = base_gold = trips = 0
    for day in range(1, 121):
        slots = 4 + sum(rebirth >= g for g in (3, 6, 10))
        rate = sum(inventory[:slots]) * base_income
        if day > 1:
            off = rate * 7200 * offline_rate
            cash += off; base_gold += off
        for minute in range(1, 61):
            elapsed = (day - 1) * 60 + minute
            rate = sum(inventory[:slots]) * base_income
            base_gold += rate * 60; cash += rate * 60
            if minute <= 30 and minute % 3 == 0:
                base, cap, pay, bonus = D.MISSIONS[trips % 2]
                level = min(level_cap, 1 + trips // level_every)
                scale = 1 + 0.3 * (level - 1)
                mult = 1 + 0.25 * math.log10(1 + power)
                earned = math.floor(math.floor(bonus * scale) * mult)
                for _ in range(min(cap, base + (level - 1) // 2)):
                    chance, income, prize = rng.choices(rar, weights=[r[0] for r in rar])[0]
                    inventory.append(income)
                    earned += math.floor(math.floor(pay * scale) * prize * mult)
                inventory.sort(reverse=True); del inventory[7:]
                cash += earned; mission_gold += earned; trips += 1
                if trips == 1: cash -= 750
            elif 30 < minute <= 55:
                for _ in range(60):
                    bench = max(r for g, r in D.BENCHES if g <= rebirth)
                    power += bench * (1 + 0.5 * rebirth) * D.TANKS[tank][3]
                    if power >= math.floor(500 * 2.2 ** rebirth):
                        power = 0; rebirth += 1; reset[rebirth] = elapsed
            if tank + 1 < len(D.TANKS):
                name, price, gate, _ = D.TANKS[tank + 1]
                if cash >= price and rebirth >= gate:
                    cash -= price; tank += 1; bought[name] = elapsed
        if day in (7, 30, 120):
            ratios[day] = base_gold / mission_gold
    return reset, bought, ratios

def gun(m):
    return "-" if m is None else f"{(m - 1) // 60 + 1}.g {((m - 1) % 60) + 1}.dk"

SENARYOLAR = [
    ("Şimdiki (görev sv. tavanı 2, Yağız'ın modeli)", dict()),
    ("Şimdiki, gerçekçi görev ilerlemesi (sv. 10'a kadar)", dict(level_cap=10, level_every=6)),
    ("Secret 75", dict(level_cap=10, level_every=6, secret_income=75)),
    ("Çevrim dışı %25", dict(level_cap=10, level_every=6, offline_rate=0.25)),
    ("Secret 75 + çevrim dışı %25", dict(level_cap=10, level_every=6, secret_income=75, offline_rate=0.25)),
    ("İkisi + üs taban geliri 0.25", dict(level_cap=10, level_every=6, secret_income=75, offline_rate=0.25, base_income=0.25)),
]

for ad, kw in SENARYOLAR:
    r7, r30, r120, om, cy, rb10 = [], [], [], [], [], []
    for seed in range(50):
        reset, bought, ratios = simulate(seed, **kw)
        r7.append(ratios[7]); r30.append(ratios[30]); r120.append(ratios[120])
        om.append(bought.get("omega")); cy.append(bought.get("cyber")); rb10.append(reset.get(10))
    med = lambda xs: statistics.median([x for x in xs if x is not None]) if any(x is not None for x in xs) else None
    print(f"\n{ad}")
    print(f"  üs/görev oranı medyan: 7.g {med(r7):.1f}  30.g {med(r30):.1f}  120.g {med(r120):.1f}")
    print(f"  Cyber: {gun(med(cy))}   Omega: {gun(med(om))}   10. rebirth: {gun(med(rb10))}")
