"""clean_reviews.py - turn Olist's reviews CSV into reviews_clean.tsv for MySQL.

Review comments contain line breaks, tabs, quotes and backslashes, which break
LOAD DATA INFILE. This script removes line breaks and tabs from the text and
writes a plain tab-separated file that sql/02_load_data.sql can load.

Usage:  python scripts/clean_reviews.py olist_order_reviews_dataset.csv reviews_clean.tsv
"""
import sys
import pandas as pd

src = sys.argv[1] if len(sys.argv) > 1 else 'olist_order_reviews_dataset.csv'
out = sys.argv[2] if len(sys.argv) > 2 else 'reviews_clean.tsv'

cols = ['review_id', 'order_id', 'review_score', 'review_comment_title',
        'review_comment_message', 'review_creation_date', 'review_answer_timestamp']
df = pd.read_csv(src, dtype=str, keep_default_na=False)[cols]

for c in ['review_comment_title', 'review_comment_message']:
    df[c] = (df[c].str.replace(r'[\r\n\t]+', ' ', regex=True)   # one line per review
                  .str.strip())

with open(out, 'w', encoding='utf-8', newline='\n') as f:
    f.write('\t'.join(cols) + '\n')
    for row in df.itertuples(index=False):
        f.write('\t'.join(row) + '\n')

print(f'Saved {out} with {len(df):,} reviews')   # expected: 99,224
