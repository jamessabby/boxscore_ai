# Boxscore AI — NBA Game Outcome Prediction

A Python machine-learning project that predicts NBA game winners using only information available before tip-off: recent box-score form, season-to-date team strength, and home-court advantage. Built on 2024–25 NBA regular-season data stored in SQLite.

## Results

Chronological holdout: the last 20% of game dates (2025-03-13 onward, 249 games, 498 team rows).

| Model | Accuracy | Precision | Recall | F1 | ROC-AUC |
|---|---:|---:|---:|---:|---:|
| Logistic Regression | **0.7169** | 0.7177 | 0.7149 | 0.7163 | **0.7646** |
| Random Forest | 0.6285 | 0.6250 | 0.6426 | 0.6337 | 0.6974 |
| XGBoost | 0.6486 | 0.6480 | 0.6506 | 0.6493 | 0.7167 |

Baselines on the same games (no machine learning):

| Rule | Train | Test |
|---|---:|---:|
| Pick the home team | 0.5562 | 0.5261 |
| Pick the team with the better season-to-date record | 0.6329 | 0.7108 |

What these numbers mean:

- The first version of the model used only five-game rolling averages and home/away. It scored 0.6345 accuracy, which lost to the better-record rule. Adding season-to-date win percentage and point margin raised Logistic Regression to 0.7169 (see the ablation in `model.ipynb`, section 10).
- Logistic Regression roughly **matches** the better-record rule on accuracy; the gap is about three team rows. Its added value is a win probability (ROC-AUC 0.76) rather than a yes/no pick.
- The better-record rule scores higher on test than on train, likely because team records are more settled late in the season.

All numbers come from running `model.ipynb` end to end with the included database. They are deterministic (fixed `random_state`) for the package versions in `requirements.txt`.

## Methodology

1. Load 2024–25 game logs from SQLite (`games` table, 2,460 team rows, 1,230 games).
2. Build features from games played **before** each game (`shift(1)` excludes the current game):
   - five-game rolling means of points, FG%, assists, and rebounds
   - season-to-date win percentage and average point margin
3. Pair each team with its opponent on `GAME_ID` and add `IS_HOME` (13 features total).
4. Drop each team's first five games (not enough history) and keep only games with both team rows.
5. Split chronologically by game date (80/20), keeping both teams of a game in the same split.
6. Train Logistic Regression (scaler fitted on training data only), Random Forest, and XGBoost. Evaluate with accuracy, precision, recall, F1, ROC-AUC, confusion matrices, and a game-level check that each game has exactly one predicted winner.

## Setup

Python 3.10+.

```bash
python -m venv .venv
# Windows PowerShell:
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

Open `model.ipynb` in VS Code or Jupyter and run all cells. The database `boxscore_ai.db` is included in the repo.

To rebuild the database from the NBA API instead, delete `boxscore_ai.db` and run `python main.py` (requires network access).

To run the example SQL queries in `queries.sql`: `python run_query.py`.

## Project files

| File | Purpose |
|---|---|
| `main.py` | Fetches the season game log from `nba_api` and inserts new games into SQLite |
| `database.py`, `models.py` | SQLAlchemy engine and `games` table schema |
| `boxscore_ai.db` | SQLite database (2024–25 regular season) |
| `eda.ipynb` | Exploratory analysis: distributions, outliers, chi-square test, correlations |
| `model.ipynb` | Feature engineering, baselines, model training, and evaluation |
| `unsupervised.ipynb` | Exploratory K-Means clustering of team playstyles |
| `queries.sql`, `run_query.py` | Example SQL queries and a small runner |

## Limitations

- One season only; no evaluation on an independent season.
- No injury, lineup, rest-day, or betting-line data.
- Win probabilities are not checked for calibration.
- Five neutral-site games (Mexico City, Paris, NBA Cup semifinals) list both teams as away, so `IS_HOME` is 0 for both teams. All five are in the training period.
- Notebook-based; there is no deployed app or prediction API.

## Next steps

Evaluate on the 2025–26 season, check probability calibration, and add rest-day and back-to-back features.
