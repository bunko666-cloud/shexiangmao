use pgrx::prelude::*;

::pgrx::pg_module_magic!(name, version);

pgrx::extension_sql_file!("../sql/schema.sql", name = "schema", bootstrap);

/// 麝香貓版本。多維度計算本身在表、view 與 SQL 函式裡。
#[pg_extern(immutable, parallel_safe)]
fn shex_version() -> &'static str {
    "0.1.0"
}

#[cfg(test)]
pub mod pg_test {
    pub fn setup(_options: Vec<&str>) {}

    #[must_use]
    pub fn postgresql_conf_options() -> Vec<&'static str> {
        vec![]
    }
}
