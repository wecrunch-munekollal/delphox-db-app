psql -U postgres -f 01_database.sql
psql -U postgres -d delphox_app -f 02_extensions.sql
psql -U postgres -d delphox_app -f 03_roles.sql
psql -U postgres -d delphox_app -f 04_tables.sql
psql -U postgres -d delphox_app -f 05_constraints.sql
psql -U postgres -d delphox_app -f 06_triggers.sql
psql -U postgres -d delphox_app -f 07_permissions.sql
psql -U postgres -d delphox_app -f 08_indexes.sql
