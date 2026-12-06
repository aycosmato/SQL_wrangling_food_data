# Food Choices Survey Data Wrangling

I used PostgreSQL to prepare survey data for analysis. I preserved the original responses, defined cleaning rules for three fields, and checked the results by comparing the raw and cleaned records. This self-contained portfolio demo uses eight fictional responses to illustrate the workflow I practiced in coursework.

## Cleaning decisions

| Issue | SQL approach | Reason |
|---|---|---|
| GPA stored as text with missing-value markers | Identify markers with `LOWER` and `TRIM`, convert them to SQL `NULL`, then cast the column to `numeric` | Calculate an average from recorded GPAs while preserving missingness |
| Weight includes an extra unit label | Use a regular expression to remove the `lbs` suffix from definite numeric responses | Standardize the format in a field already measured in pounds |
| Respondents spell Italian cuisine in different ways | Match normalized responses and update them to `italian` | Count equivalent answers together while preserving mixed answers such as `Italian / Greek` |

### Verification

I keep a raw table and use the response ID to compare it with the cleaned table. `IS DISTINCT FROM` flags changes even when a value becomes `NULL`. The final summary checks that the row count holds, counts missing GPAs, and demonstrates a calculation using the new numeric type.

| Check | Expected demo result |
|---|---:|
| Rows before and after cleaning | 8 → 8 |
| Missing GPAs after cleaning | 3 |
| Mean of the five recorded GPAs | 3.40 |
| Responses standardized to or already matching `italian` | 4 |

## Run the demo

Open [food_choices_wrangling.sql](food_choices_wrangling.sql) in pgAdmin's Query Tool and execute the full file in a PostgreSQL database. The script creates session-local temporary tables and can be rerun in the same tab. It needs no CSV, extensions, or path configuration.

From a terminal, you can also run:

```bash
psql -d your_database -v ON_ERROR_STOP=1 -f food_choices_wrangling.sql
```
