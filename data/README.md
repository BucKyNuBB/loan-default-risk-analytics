# Data

**Source:** Lending Club loan data 2007–2018 Q4, published on Kaggle by *wordsforthewise*
(search Kaggle for "Lending Club loan data wordsforthewise").

## Steps
1. Log in to Kaggle and download the dataset (about 650 MB zipped).
2. From the zip, take **`accepted_2007_to_2018Q4.csv.gz`** only. You don't need the rejected-loans file.
3. Put it here: `data/raw/accepted_2007_to_2018Q4.csv.gz`. Leave it compressed; DuckDB reads `.gz` directly.
4. Run `python src/load_data.py`.

The raw file is excluded from git via `.gitignore`. Never commit it, because it is far over GitHub's 100 MB limit.
