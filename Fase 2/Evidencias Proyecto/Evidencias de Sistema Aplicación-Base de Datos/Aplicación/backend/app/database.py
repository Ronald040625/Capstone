import os
from pathlib import Path
from urllib.parse import parse_qsl, urlencode, urlsplit, urlunsplit

from sqlalchemy import event, inspect, text
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine
from sqlalchemy.orm import DeclarativeBase


def _database_url() -> str:
    value = os.getenv("DATABASE_URL")
    if not value:
        data_dir = Path(__file__).resolve().parents[3] / "Base de datos"
        data_dir.mkdir(exist_ok=True)
        db_path = data_dir / "corestream.db"
        return f"sqlite+aiosqlite:///{db_path.as_posix()}"
    if value.startswith("postgres://"):
        value = value.replace("postgres://", "postgresql+asyncpg://", 1)
    elif value.startswith("postgresql://"):
        value = value.replace("postgresql://", "postgresql+asyncpg://", 1)

    if value.startswith("postgresql+asyncpg://"):
        parts = urlsplit(value)
        query = dict(parse_qsl(parts.query, keep_blank_values=True))
        sslmode = query.pop("sslmode", None)
        query.pop("channel_binding", None)
        if sslmode:
            query["ssl"] = sslmode
        return urlunsplit(
            (parts.scheme, parts.netloc, parts.path, urlencode(query), parts.fragment)
        )
    return value


class Base(DeclarativeBase):
    pass


database_url = _database_url()
engine = create_async_engine(database_url, future=True)


if database_url.startswith("sqlite"):
    @event.listens_for(engine.sync_engine, "connect")
    def _enable_sqlite_foreign_keys(connection, _):
        cursor = connection.cursor()
        cursor.execute("PRAGMA foreign_keys=ON")
        cursor.close()


SessionLocal = async_sessionmaker(engine, expire_on_commit=False)


async def get_db():
    async with SessionLocal() as session:
        yield session


# Columnas nuevas en tablas que ya existen (por ejemplo en Neon). create_all
# no agrega columnas a una tabla existente, así que se agregan aquí sin borrar
# datos. Ambas son opcionales (pueden quedar vacías).
_NEW_COLUMNS = {
    "tickets": {
        "client_name": "VARCHAR(160)",
        "client_contact": "VARCHAR(160)",
    },
}


def _add_missing_columns(connection) -> None:
    inspector = inspect(connection)
    for table, columns in _NEW_COLUMNS.items():
        if not inspector.has_table(table):
            continue
        existing = {column["name"] for column in inspector.get_columns(table)}
        for name, sql_type in columns.items():
            if name not in existing:
                connection.execute(text(f"ALTER TABLE {table} ADD COLUMN {name} {sql_type}"))


async def create_tables() -> None:
    async with engine.begin() as connection:
        await connection.run_sync(Base.metadata.create_all)
        await connection.run_sync(_add_missing_columns)
