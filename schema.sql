-- In this SQL file, write (and comment!) the schema of your database, including the CREATE TABLE, CREATE INDEX, CREATE VIEW, etc. statements that compose it

-- DROP TABLE statements to ensure a clean slate when running this file multiple times
DROP TABLE IF EXISTS "taxon_region";
DROP TABLE IF EXISTS "region";
DROP TABLE IF EXISTS "taxon_conservation";
DROP TABLE IF EXISTS "conservation_status";
DROP TABLE IF EXISTS "synonym";
DROP TABLE IF EXISTS "common_name";
DROP TABLE IF EXISTS "taxon";

-- Create the main taxon table to store taxonomic information
CREATE TABLE taxon (
    taxon_id INTEGER PRIMARY KEY,
    scientific_name TEXT NOT NULL,
    rank TEXT NOT NULL,
    parent_id INTEGER,
    author TEXT,
    year_described INTEGER,
    FOREIGN KEY (parent_id) REFERENCES taxon(taxon_id)
);

-- Create the common_name table to store common names for each taxon
CREATE TABLE common_name (
    common_name_id INTEGER PRIMARY KEY,
    taxon_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    language TEXT,
    FOREIGN KEY (taxon_id) REFERENCES taxon(taxon_id)
);

-- Create the synonym table to store synonyms for each taxon
CREATE TABLE synonym (
    synonym_id INTEGER PRIMARY KEY,
    taxon_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    FOREIGN KEY (taxon_id) REFERENCES taxon(taxon_id)
);

-- Create the conservation_status table to store different conservation statuses
CREATE TABLE conservation_status (
    status_id INTEGER PRIMARY KEY,
    status TEXT UNIQUE NOT NULL
);

-- Create the taxon_conservation table to link taxa with their conservation status and assessment year
CREATE TABLE taxon_conservation (
    taxon_id INTEGER,
    status_id INTEGER,
    assessment_year INTEGER,
    PRIMARY KEY (taxon_id, status_id),
    FOREIGN KEY (taxon_id) REFERENCES taxon(taxon_id),
    FOREIGN KEY (status_id) REFERENCES conservation_status(status_id)
);

-- Create the region table to store different regions where taxa can be found
CREATE TABLE region (
    region_id INTEGER PRIMARY KEY,
    name TEXT UNIQUE NOT NULL
);

-- Create the taxon_region table to link taxa with the regions they are found in
CREATE TABLE taxon_region (
    taxon_id INTEGER,
    region_id INTEGER,
    PRIMARY KEY (taxon_id, region_id),
    FOREIGN KEY (taxon_id) REFERENCES taxon(taxon_id),
    FOREIGN KEY (region_id) REFERENCES region(region_id)
);



