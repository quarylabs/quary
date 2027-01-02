use chrono::{DateTime, Utc};
use duckdb::arrow::array as duckdb_array;
use duckdb::arrow::record_batch::RecordBatch;
use quary_core::databases::{QueryError, QueryResult};
use std::sync::Arc;

// DuckDB uses Arrow 58 and Snowflake uses Arrow 55. The two versions have
// distinct Array traits, but both backends should format values identically.
macro_rules! arrow_converter {
    ($name:ident, $array:ident) => {
        pub(crate) fn $name(
            columns: &[Arc<dyn $array::Array>],
        ) -> Result<Vec<Vec<String>>, String> {
            let num_rows = columns.first().map_or(0, |column| column.len());
            let mut rows = vec![Vec::with_capacity(columns.len()); num_rows];
            for column in columns {
                let values = column.as_any();
                for (i, row) in rows.iter_mut().enumerate() {
                    let value = if column.is_null(i) {
                        "NULL".to_string()
                    } else if let Some(array) = values.downcast_ref::<$array::StringArray>() {
                        array.value(i).to_string()
                    } else if let Some(array) = values.downcast_ref::<$array::Int32Array>() {
                        array.value(i).to_string()
                    } else if let Some(array) = values.downcast_ref::<$array::Int64Array>() {
                        array.value(i).to_string()
                    } else if let Some(array) = values.downcast_ref::<$array::Float32Array>() {
                        array.value(i).to_string()
                    } else if let Some(array) = values.downcast_ref::<$array::Float64Array>() {
                        array.value(i).to_string()
                    } else if let Some(array) = values.downcast_ref::<$array::BooleanArray>() {
                        array.value(i).to_string()
                    } else if let Some(array) = values.downcast_ref::<$array::Date64Array>() {
                        array.value(i).to_string()
                    } else if let Some(array) = values.downcast_ref::<$array::Date32Array>() {
                        array.value(i).to_string()
                    } else if let Some(array) =
                        values.downcast_ref::<$array::TimestampMicrosecondArray>()
                    {
                        let datetime_utc = DateTime::<Utc>::from_timestamp_micros(array.value(i))
                            .ok_or("error converting timestamp to datetime")?;
                        datetime_utc.format("%Y-%m-%d %H:%M:%S%.6f %Z").to_string()
                    } else {
                        return Err(format!("Unsupported array type: {:?}", column.data_type()));
                    };
                    row.push(value);
                }
            }
            Ok(rows)
        }
    };
}

arrow_converter!(convert_snowflake_columns, arrow_array);
arrow_converter!(convert_duckdb_columns, duckdb_array);

pub(crate) fn record_batches_to_result(
    query: &str,
    rbs: Vec<RecordBatch>,
) -> Result<QueryResult, QueryError> {
    if rbs.is_empty() {
        return Ok(QueryResult {
            columns: vec![],
            rows: vec![],
        });
    }

    let columns = rbs[0]
        .schema()
        .fields()
        .iter()
        .map(|f| f.name().clone())
        .collect::<Vec<String>>();

    let mut rows = Vec::new();
    for rb in &rbs {
        let batch_rows = convert_duckdb_columns(rb.columns())
            .map_err(|e| QueryError::new(query.to_string(), e))?;
        rows.extend(batch_rows);
    }

    Ok(QueryResult {
        columns: columns.into_iter().map(|c| (c, None)).collect(),
        rows,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn duckdb_and_snowflake_format_the_same_rows() {
        let duckdb = convert_duckdb_columns(&[
            Arc::new(duckdb_array::StringArray::from(vec![Some("hello"), None])),
            Arc::new(duckdb_array::TimestampMicrosecondArray::from(vec![1, 0])),
        ]);
        let snowflake = convert_snowflake_columns(&[
            Arc::new(arrow_array::StringArray::from(vec![Some("hello"), None])),
            Arc::new(arrow_array::TimestampMicrosecondArray::from(vec![1, 0])),
        ]);
        let expected = Ok(vec![
            vec![
                "hello".to_string(),
                "1970-01-01 00:00:00.000001 UTC".to_string(),
            ],
            vec![
                "NULL".to_string(),
                "1970-01-01 00:00:00.000000 UTC".to_string(),
            ],
        ]);
        assert_eq!(duckdb, expected);
        assert_eq!(snowflake, expected);
    }
}
