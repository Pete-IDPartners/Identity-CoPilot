-- This command adds a uniqueness constraint to prevent the creation of duplicate relationships at the database level,
-- where 'duplicate' means between the same two fields of the same two objects with the same relationship properties.
-- WARNING: If there are duplicate relationships in the relationships table already, this command will fail with
-- an error message explaining that the unique index could not be created because the key is duplicated.
CREATE UNIQUE INDEX IF NOT EXISTS idx_relationships_uniqueness on openidm.relationships (firstresourcecollection, firstresourceid, firstpropertyname, secondresourcecollection, secondresourceid, secondpropertyname, jsonb_extract_path(fullobject, 'properties') );