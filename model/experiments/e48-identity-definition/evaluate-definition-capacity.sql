WITH capacity(candidate, values_ok, relations_ok, traversal_ok, constraints_ok, completeness_ok) AS (
    VALUES
        ('d1-values-only', 1, 0, 0, 0, 0),
        ('d2-values-relations', 1, 1, 0, 0, 0),
        ('d3-bounded-traversal', 1, 1, 1, 0, 0),
        ('d4-constrained-complete', 1, 1, 1, 1, 1)
)
SELECT * FROM capacity ORDER BY candidate;
