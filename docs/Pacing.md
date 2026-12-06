# Coin pacing — sim report

_Made by `python tools/pacing_sim.py 60` from `design/economy/*.json` + `tools/pacing_players.json`. Re-run after changing numbers._

## 1. Coins per day (same food + tank tier)

| Player | Tier | Total/day | Games | Care | Idle |
|---|---|---|---|---|---|
| Word only, 2 visits | 1 | **318** | 200 (63%) | 89 (28%) | 29 (9%) |
| Word only, 2 visits | 3 | **410** | 200 (49%) | 151 (37%) | 58 (14%) |
| Word only, 2 visits | 6 | **645** | 200 (31%) | 267 (41%) | 178 (28%) |
| All games, 2 visits | 1 | **622** | 504 (81%) | 89 (14%) | 29 (5%) |
| All games, 2 visits | 3 | **714** | 504 (71%) | 151 (21%) | 58 (8%) |
| All games, 2 visits | 6 | **949** | 504 (53%) | 267 (28%) | 178 (19%) |
| Busy, 1 visit | 1 | **279** | 200 (72%) | 65 (23%) | 15 (5%) |
| Busy, 1 visit | 3 | **336** | 200 (60%) | 106 (32%) | 30 (9%) |
| Busy, 1 visit | 6 | **501** | 200 (40%) | 209 (42%) | 92 (18%) |

## 2. Days of saving per coupon — "Word only, 2 visits"

Income: tier 1 = 318/day, tier 3 = 410/day. Repeat buys rise 25% each.

| Coupon | 1st price | days (t1) | days (t3) | 2nd | 3rd |
|---|---|---|---|---|---|
| Compliment | 300 | 0.9 | 0.7 | 375 (1.2 d) | 469 (1.5 d) |
| Attention | 400 | 1.3 | 1.0 | 500 (1.6 d) | 625 (2.0 d) |
| Snack of your choice | 500 | 1.6 | 1.2 | 625 (2.0 d) | 781 (2.5 d) |
| Back rub (10 min) | 600 | 1.9 | 1.5 | 750 (2.4 d) | 938 (3.0 d) |
| Something Dean makes for you | 700 | 2.2 | 1.7 | 875 (2.8 d) | 1094 (3.4 d) |
| Dragon movie night | 800 | 2.5 | 2.0 | 1000 (3.1 d) | 1250 (3.9 d) |
| 1 picture | 1300 | 4.1 | 3.2 | 1625 (5.1 d) | 2031 (6.4 d) |
| $5 | 1700 | 5.3 | 4.1 | 2125 (6.7 d) | 2656 (8.4 d) |
| Drugas | 2500 | 7.9 | 6.1 | 3125 (9.8 d) | 3906 (12.3 d) |
| 1 spicy picture | 3500 | 11.0 | 8.5 | 4375 (13.8 d) | 5469 (17.2 d) |
| Whatever you want | 7000 | 22.0 | 17.1 | 8750 (27.5 d) | 10938 (34.4 d) |
| Something I don't want to do | 10000 | 31.5 | 24.4 | 12500 (39.3 d) | 15625 (49.2 d) |

## 3. 60-day timeline — "spend when I can" (always buys the cheapest thing she can afford)

### Word only, 2 visits

Coupons bought: **28** (one every 2.1 days) · ends on food 4, tank 3 · 34 coins left

| Day | Bought | Price |
|---|---|---|
| 1 | 2 Tasty Pellets | 150 |
| 2 | 2 Small Bowl | 250 |
| 3 | Compliment | 300 |
| 4 | Compliment (#2) | 375 |
| 5 | 3 Bug Bites | 400 |
| 6 | Attention | 400 |
| 7 | Compliment (#3) | 469 |
| 8 | Attention (#2) | 500 |
| 10 | Snack of your choice | 500 |
| 11 | Compliment (#4) | 586 |
| 13 | 3 Big Bowl | 600 |
| 14 | Back rub (10 min) | 600 |
| 16 | Attention (#3) | 625 |
| 17 | Snack of your choice (#2) | 625 |
| 19 | Something Dean makes for you | 700 |
| 21 | Compliment (#5) | 732 |
| 23 | Back rub (10 min) (#2) | 750 |
| 24 | Attention (#4) | 781 |
| 26 | Snack of your choice (#3) | 781 |
| 28 | Dragon movie night | 800 |
| 30 | Something Dean makes for you (#2) | 875 |
| 33 | 4 Gourmet Shrimp | 900 |
| 35 | Compliment (#6) | 916 |
| 37 | Back rub (10 min) (#3) | 938 |
| 39 | Attention (#5) | 977 |
| 42 | Snack of your choice (#4) | 977 |
| 44 | Dragon movie night (#2) | 1000 |
| 46 | Something Dean makes for you (#3) | 1094 |
| 49 | Compliment (#7) | 1144 |
| 52 | Back rub (10 min) (#4) | 1172 |
| 55 | Attention (#6) | 1221 |
| 58 | Snack of your choice (#5) | 1221 |
| 60 | Dragon movie night (#3) | 1250 |

### All games, 2 visits

Coupons bought: **39** (one every 1.5 days) · ends on food 4, tank 4 · 1119 coins left

| Day | Bought | Price |
|---|---|---|
| 1 | 2 Tasty Pellets | 150 |
| 1 | 2 Small Bowl | 250 |
| 2 | Compliment | 300 |
| 2 | Compliment (#2) | 375 |
| 3 | 3 Bug Bites | 400 |
| 3 | Attention | 400 |
| 4 | Compliment (#3) | 469 |
| 5 | Attention (#2) | 500 |
| 5 | Snack of your choice | 500 |
| 6 | Compliment (#4) | 586 |
| 7 | 3 Big Bowl | 600 |
| 8 | Back rub (10 min) | 600 |
| 9 | Attention (#3) | 625 |
| 10 | Snack of your choice (#2) | 625 |
| 11 | Something Dean makes for you | 700 |
| 12 | Compliment (#5) | 732 |
| 13 | Back rub (10 min) (#2) | 750 |
| 14 | Attention (#4) | 781 |
| 15 | Snack of your choice (#3) | 781 |
| 16 | Dragon movie night | 800 |
| 17 | Something Dean makes for you (#2) | 875 |
| 19 | 4 Gourmet Shrimp | 900 |
| 20 | Compliment (#6) | 916 |
| 21 | Back rub (10 min) (#3) | 938 |
| 22 | Attention (#5) | 977 |
| 24 | Snack of your choice (#4) | 977 |
| 25 | Dragon movie night (#2) | 1000 |
| 27 | Something Dean makes for you (#3) | 1094 |
| 28 | Compliment (#7) | 1144 |
| 30 | Back rub (10 min) (#4) | 1172 |
| 32 | Attention (#6) | 1221 |
| 33 | Snack of your choice (#5) | 1221 |
| 35 | Dragon movie night (#3) | 1250 |
| 37 | 4 Small Tank | 1300 |
| 38 | 1 picture | 1300 |
| 40 | Something Dean makes for you (#4) | 1367 |
| 42 | Compliment (#8) | 1431 |
| 44 | Back rub (10 min) (#5) | 1465 |
| 46 | Attention (#7) | 1526 |
| 48 | Snack of your choice (#6) | 1526 |
| 50 | Dragon movie night (#4) | 1562 |
| 52 | 1 picture (#2) | 1625 |
| 54 | $5 | 1700 |
| 57 | Something Dean makes for you (#5) | 1709 |
| 59 | Compliment (#9) | 1788 |

### Busy, 1 visit

Coupons bought: **24** (one every 2.5 days) · ends on food 4, tank 3 · 408 coins left

| Day | Bought | Price |
|---|---|---|
| 1 | 2 Tasty Pellets | 150 |
| 2 | 2 Small Bowl | 250 |
| 3 | Compliment | 300 |
| 4 | Compliment (#2) | 375 |
| 5 | 3 Bug Bites | 400 |
| 7 | Attention | 400 |
| 8 | Compliment (#3) | 469 |
| 10 | Attention (#2) | 500 |
| 11 | Snack of your choice | 500 |
| 13 | Compliment (#4) | 586 |
| 15 | 3 Big Bowl | 600 |
| 17 | Back rub (10 min) | 600 |
| 19 | Attention (#3) | 625 |
| 20 | Snack of your choice (#2) | 625 |
| 22 | Something Dean makes for you | 700 |
| 25 | Compliment (#5) | 732 |
| 27 | Back rub (10 min) (#2) | 750 |
| 29 | Attention (#4) | 781 |
| 32 | Snack of your choice (#3) | 781 |
| 34 | Dragon movie night | 800 |
| 37 | Something Dean makes for you (#2) | 875 |
| 39 | 4 Gourmet Shrimp | 900 |
| 42 | Compliment (#6) | 916 |
| 45 | Back rub (10 min) (#3) | 938 |
| 47 | Attention (#5) | 977 |
| 50 | Snack of your choice (#4) | 977 |
| 53 | Dragon movie night (#2) | 1000 |
| 56 | Something Dean makes for you (#3) | 1094 |
| 59 | Compliment (#7) | 1144 |
