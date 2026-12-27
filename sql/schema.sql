
CREATE TABLE shexiangmao.shex_dimension (
    dimension_name text PRIMARY KEY
);

CREATE TABLE shexiangmao.shex_member (
    dimension_name text NOT NULL REFERENCES shexiangmao.shex_dimension (dimension_name),
    member_name text NOT NULL,
    parent_name text,
    PRIMARY KEY (dimension_name, member_name),
    FOREIGN KEY (dimension_name, parent_name)
        REFERENCES shexiangmao.shex_member (dimension_name, member_name),
    CHECK (parent_name IS NULL OR parent_name <> member_name)
);

CREATE TABLE shexiangmao.shex_measure (
    measure_name text PRIMARY KEY
);

CREATE TABLE shexiangmao.shex_fact (
    fact_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    measure_name text NOT NULL REFERENCES shexiangmao.shex_measure (measure_name),
    amount numeric NOT NULL
);

CREATE TABLE shexiangmao.shex_fact_member (
    fact_id bigint NOT NULL REFERENCES shexiangmao.shex_fact (fact_id),
    dimension_name text NOT NULL,
    member_name text NOT NULL,
    PRIMARY KEY (fact_id, dimension_name),
    FOREIGN KEY (dimension_name, member_name)
        REFERENCES shexiangmao.shex_member (dimension_name, member_name)
);

CREATE VIEW shexiangmao.shex_children AS
SELECT
    dimension_name,
    parent_name AS member_name,
    member_name AS child_name
FROM shexiangmao.shex_member
WHERE parent_name IS NOT NULL;

CREATE VIEW shexiangmao.shex_descendant AS
WITH RECURSIVE walk AS (
    SELECT
        dimension_name,
        member_name AS ancestor_name,
        member_name AS descendant_name,
        0 AS depth
    FROM shexiangmao.shex_member
    UNION ALL
    SELECT
        child.dimension_name,
        walk.ancestor_name,
        child.member_name,
        walk.depth + 1
    FROM walk
    JOIN shexiangmao.shex_member AS child
      ON child.dimension_name = walk.dimension_name
     AND child.parent_name = walk.descendant_name
) CYCLE descendant_name SET is_cycle USING path
SELECT dimension_name, ancestor_name, descendant_name, depth
FROM walk
WHERE NOT is_cycle;

CREATE VIEW shexiangmao.shex_fact_coordinate AS
SELECT
    f.fact_id,
    f.measure_name,
    f.amount,
    fm.dimension_name,
    fm.member_name
FROM shexiangmao.shex_fact AS f
JOIN shexiangmao.shex_fact_member AS fm
  ON fm.fact_id = f.fact_id;

CREATE VIEW shexiangmao.shex_rollup AS
SELECT
    d.dimension_name,
    d.ancestor_name AS member_name,
    c.measure_name,
    sum(c.amount) AS amount
FROM shexiangmao.shex_descendant AS d
JOIN shexiangmao.shex_fact_coordinate AS c
  ON c.dimension_name = d.dimension_name
 AND c.member_name = d.descendant_name
GROUP BY d.dimension_name, d.ancestor_name, c.measure_name;

CREATE VIEW shexiangmao.shex_slice AS
SELECT
    c.dimension_name AS slice_dimension,
    c.member_name AS slice_member,
    c.measure_name,
    c.fact_id,
    c.amount,
    other.dimension_name,
    other.member_name
FROM shexiangmao.shex_fact_coordinate AS c
LEFT JOIN shexiangmao.shex_fact_coordinate AS other
  ON other.fact_id = c.fact_id
 AND other.dimension_name <> c.dimension_name;

CREATE FUNCTION shexiangmao.shex_children(p_dimension text, p_member text)
RETURNS TABLE (child_name text)
LANGUAGE sql
STABLE
PARALLEL SAFE
AS $$
    SELECT child_name
    FROM shexiangmao.shex_children
    WHERE dimension_name = p_dimension
      AND member_name = p_member
    ORDER BY child_name
$$;

CREATE FUNCTION shexiangmao.shex_rollup(p_dimension text, p_measure text)
RETURNS TABLE (member_name text, amount numeric)
LANGUAGE sql
STABLE
PARALLEL SAFE
AS $$
    SELECT member_name, amount
    FROM shexiangmao.shex_rollup
    WHERE dimension_name = p_dimension
      AND measure_name = p_measure
    ORDER BY member_name
$$;

CREATE FUNCTION shexiangmao.shex_slice(p_dimension text, p_member text, p_measure text)
RETURNS TABLE (
    fact_id bigint,
    amount numeric,
    dimension_name text,
    member_name text
)
LANGUAGE sql
STABLE
PARALLEL SAFE
AS $$
    SELECT fact_id, amount, dimension_name, member_name
    FROM shexiangmao.shex_slice
    WHERE slice_dimension = p_dimension
      AND slice_member = p_member
      AND measure_name = p_measure
    ORDER BY fact_id, dimension_name
$$;
