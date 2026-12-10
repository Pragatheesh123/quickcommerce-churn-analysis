# Hand-check the AI-drafted theme labels, one review at a time.
# It saves after every review, so you can stop (q) and run it again later to carry on.
# Run from the repo root: python scripts/check_labels.py
import sys
import pandas as pd
sys.stdout.reconfigure(encoding='utf-8')
path = 'data/raw/labels/theme_labels.csv'
themes = ['late_delivery', 'missing_wrong_item', 'quality_damaged', 'refund_support', 'price_fees',
          'app_payment', 'delivery_partner', 'stock_availability', 'no_reason', 'order_cancelled']
valid = [str(n) for n in range(1, 11)]
labels = pd.read_csv(path, dtype={'checked_by_human': str, 'ai_was_right': str})
if 'ai_was_right' not in labels.columns:
    labels['ai_was_right'] = None
print('Themes:')
for n, t in enumerate(themes):
    print(f'  {n + 1:>2} {t}')
print('A review can have more than one theme. 9 (no_reason) = none of the others.')
# random but fixed order, so any 100 checked are a mix of apps and ratings
for i in labels.sample(frac=1, random_state=1).index:
    if labels.at[i, 'checked_by_human'] == 'yes':
        continue
    row = labels.loc[i]
    done = (labels['checked_by_human'] == 'yes').sum()
    print('\n' + '-' * 70)
    print(f'[{done} checked so far]  {row.app_label}, {row.rating} star')
    print(row.text)
    ai = [f'{n + 1} {t}' for n, t in enumerate(themes) if row[t] == 1]
    print('AI labels:', ', '.join(ai) if ai else 'none')
    print('  1 late  2 missing/wrong item  3 quality/expired  4 refund/support  5 prices/fees')
    print('  6 app/payment/address  7 rude delivery person  8 out of stock  9 no reason  10 cancelled')
    answer = input('Enter = right | correct numbers, e.g. "1 4" | s = skip | q = quit: ').strip()
    while answer not in ('', 's', 'q') and not all(x in valid for x in answer.split()):
        answer = input('Type numbers 1-10 with spaces, or Enter / s / q: ').strip()
    if answer == 'q':
        break
    if answer == 's':
        continue
    labels.at[i, 'ai_was_right'] = 'yes'
    if answer:
        picked = [int(x) for x in answer.split()]
        new = [1 if n + 1 in picked else 0 for n in range(10)]
        if new != [int(row[t]) for t in themes]:
            labels.at[i, 'ai_was_right'] = 'no'
            labels.at[i, 'labelled_by'] = 'AI draft, corrected by hand'
        for n, t in enumerate(themes):
            labels.at[i, t] = new[n]
    labels.at[i, 'checked_by_human'] = 'yes'
    labels.to_csv(path, index=False)
print('\nChecked:', (labels['checked_by_human'] == 'yes').sum(), 'of', len(labels),
      '| AI labels changed:', (labels['ai_was_right'] == 'no').sum())
