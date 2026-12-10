# Hand-check the AI-drafted answers to "is this Swiggy review about Instamart?", one review at a time.
# It saves after every review, so you can stop (q) and run it again later to carry on.
# Run from the repo root: python scripts/check_filter.py
import sys
import pandas as pd
sys.stdout.reconfigure(encoding='utf-8')
path = 'data/raw/labels/instamart_filter_check.csv'
checks = pd.read_csv(path, dtype={'checked_by_human': str, 'ai_was_right': str})
if 'ai_was_right' not in checks.columns:
    checks['ai_was_right'] = None
print('Instamart = groceries / quick delivery / mentions Instamart.')
print('Not Instamart = restaurant food delivery, Swiggy Dineout, Genie, or only Swiggy in general.')
for i in checks.index:
    if checks.at[i, 'checked_by_human'] == 'yes':
        continue
    row = checks.loc[i]
    done = (checks['checked_by_human'] == 'yes').sum()
    print('\n' + '-' * 70)
    print(f'[{done} checked so far]  {row.rating} star')
    print(row.text)
    print('AI says:', 'Instamart' if row.is_instamart == 1 else 'NOT Instamart')
    answer = input('Enter = AI is right | y = it IS Instamart | n = it is NOT | s = skip | q = quit: ').strip().lower()
    while answer not in ('', 'y', 'n', 's', 'q'):
        answer = input('Type Enter, y, n, s or q: ').strip().lower()
    if answer == 'q':
        break
    if answer == 's':
        continue
    checks.at[i, 'ai_was_right'] = 'yes'
    if answer in ('y', 'n'):
        new = 1 if answer == 'y' else 0
        if new != row.is_instamart:
            checks.at[i, 'ai_was_right'] = 'no'
            checks.at[i, 'labelled_by'] = 'AI draft, corrected by hand'
        checks.at[i, 'is_instamart'] = new
    checks.at[i, 'checked_by_human'] = 'yes'
    checks.to_csv(path, index=False)
print('\nChecked:', (checks['checked_by_human'] == 'yes').sum(), 'of', len(checks),
      '| AI answers changed:', (checks['ai_was_right'] == 'no').sum())
