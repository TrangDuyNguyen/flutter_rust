use flutter_rust_bridge::frb;
use rusqlite::{params, Connection, Result};
use serde::{Serialize, Deserialize};
use std::sync::Mutex;

lazy_static::lazy_static! {
    static ref DB_MUTEX: Mutex<()> = Mutex::new(());
}

#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct Note {
    pub id: i64,
    pub title: String,
    pub content: String,
}

fn open_connection(db_path: &str) -> Result<Connection> {
    let conn = Connection::open(db_path)?;
    conn.execute(
        "CREATE TABLE IF NOT EXISTS notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            content TEXT NOT NULL
        )",
        [],
    )?;
    Ok(conn)
}

fn create_demo_data(conn: &Connection) -> Result<()> {
    // Check if data already exists
    let count: i64 = conn.query_row("SELECT COUNT(*) FROM notes", [], |row| row.get(0))?;
    
    if count == 0 {
        // Only insert if table is empty
        for i in 0..1000 {
            conn.execute(
                "INSERT INTO notes (title, content) VALUES (?1, ?2)",
                params![format!("title {}", i), format!("content {}", i)],
            )?;
        }
    }
    Ok(())
}

#[frb]
pub fn init_db(path: String) -> bool {
    let _lock = DB_MUTEX.lock().unwrap();
    match open_connection(&path) {
        Ok(conn) => {
            // Create demo data only once during initialization
            create_demo_data(&conn).is_ok()
        }
        Err(_) => false
    }
}

#[frb]
pub fn insert_note(path: String, title: String, content: String) -> i64 {
    let _lock = DB_MUTEX.lock().unwrap();
    let conn = open_connection(&path).unwrap();
    conn.execute(
        "INSERT INTO notes (title, content) VALUES (?1, ?2)",
        params![title, content],
    )
    .unwrap();
    conn.last_insert_rowid()
}

#[frb]
pub fn delete_note(path: String, id: i64) -> bool {
    let _lock = DB_MUTEX.lock().unwrap();
    let conn = open_connection(&path).unwrap();
    let rows_affected = conn.execute("DELETE FROM notes WHERE id = ?1", params![id]).unwrap();
    rows_affected > 0
}

#[frb]
pub fn get_all_notes(path: String) -> Vec<Note> {
    let _lock = DB_MUTEX.lock().unwrap();
    let conn = open_connection(&path).unwrap();

    let mut stmt = conn.prepare("SELECT id, title, content FROM notes").unwrap();
    let rows = stmt
        .query_map([], |r| {
            Ok(Note {
                id: r.get(0)?,
                title: r.get(1)?,
                content: r.get(2)?,
            })
        })
        .unwrap();

    rows.map(|r| r.unwrap()).collect()
}