from sqlalchemy import create_engine, text

server = "localhost"
database = "Bokhandel"

connection_string = (
    f"mssql+pyodbc://@{server}/{database}"
    "?driver=ODBC+Driver+17+for+SQL+Server"
    "&trusted_connection=yes"
)

engine = create_engine(connection_string)

search = input("Sök boktitel: ")

query = text("""
SELECT
    b.Titel,
    bu.Butiksnamn,
    ls.Antal
FROM Bocker b
JOIN LagerSaldo ls
    ON b.ISBN13 = ls.ISBN13
JOIN Butiker bu
    ON ls.ButikId = bu.Id
WHERE b.Titel LIKE :search
""")

with engine.connect() as conn:
    result = conn.execute(query, {"search": f"%{search}%"})

    for row in result:
        print(f"Bok: {row.Titel}")
        print(f"Butik: {row.Butiksnamn}")
        print(f"Antal: {row.Antal}")
        print("------")