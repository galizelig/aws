# Module 2 Reference

## SQLite Schema

### credit_reports
| Column | Type |
|--------|------|
| government_id | TEXT PRIMARY KEY |
| full_legal_name | TEXT |
| date_of_birth | INTEGER |
| primary_address | TEXT |
| credit_score | INTEGER |
| account_tradelines | TEXT (JSON) |

FTS5 index: `credit_reports_fts` on `full_legal_name, primary_address` (trigram tokenizer)

### income_verification
| Column | Type |
|--------|------|
| government_id | TEXT PRIMARY KEY |
| employee_name | TEXT |
| employer_name | TEXT |
| verified_annual_salary | REAL |

FTS5 index: `income_verification_fts` on `employee_name` (trigram tokenizer)

### property_records
| Column | Type |
|--------|------|
| property_id | TEXT PRIMARY KEY |
| owner_name_on_deed | TEXT |
| property_address | TEXT |
| assessed_value | REAL |

FTS5 index: `property_records_fts` on `owner_name_on_deed, property_address` (trigram tokenizer)

### lien_records
| Column | Type |
|--------|------|
| lien_id | TEXT PRIMARY KEY |
| property_id | TEXT |
| debtor_name | TEXT |
| debtor_address | TEXT |
| lien_holder | TEXT |
| lien_amount | REAL |
| lien_status | TEXT |

FTS5 index: `lien_records_fts` on `debtor_name, debtor_address` (trigram tokenizer)

## FTS5 Query Pattern

```sql
SELECT t.*
FROM {table} t
JOIN {fts_table} fts ON t.rowid = fts.rowid
WHERE {fts_table} MATCH '"query"'
ORDER BY bm25({fts_table})
LIMIT N;
```

The trigram tokenizer enables substring matching — `"Willi"` will match `"William"`. BM25 ordering returns best matches first (lower score = better match in SQLite FTS5).

## FastMCP Server Pattern

```python
from mcp.server.fastmcp import FastMCP

mcp = FastMCP("server-name")

@mcp.tool()
def my_tool(query: str, limit: int = 5) -> str:
    """Tool description shown to the calling agent."""
    return json.dumps(results)

if __name__ == "__main__":
    mcp.run(transport="streamable-http", host="0.0.0.0", port=8080)
```
