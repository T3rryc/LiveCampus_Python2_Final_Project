-- In this SQL file, write (and comment!) the typical SQL queries users will run on your database

-- Sample data insertion 
INSERT INTO taxon (taxon_id, scientific_name, rank, parent_id, author, year_described) VALUES
-- Domain
(1, 'Eukaryota', 'Domain', NULL, 'Whittaker', 1969),

-- Kingdom
(2, 'Animalia', 'Kingdom', 1, 'Linnaeus', 1758),
(3, 'Plantae', 'Kingdom', 1, 'Linnaeus', 1758),

-- Phylum
(4, 'Chordata', 'Phylum', 2, 'Linnaeus', 1758),
(5, 'Magnoliophyta', 'Phylum', 3, 'Cronquist', 1981),

-- Class
(6, 'Mammalia', 'Class', 4, 'Linnaeus', 1758),
(7, 'Aves', 'Class', 4, 'Linnaeus', 1758),

-- Order
(8, 'Carnivora', 'Order', 6, 'Bowdich', 1821),
(9, 'Primates', 'Order', 6, 'Linnaeus', 1758),

-- Family
(10, 'Felidae', 'Family', 8, 'Fischer', 1817),
(11, 'Hominidae', 'Family', 9, 'Gray', 1825),

-- Genus
(12, 'Panthera', 'Genus', 10, 'Oken', 1816),
(13, 'Felis', 'Genus', 10, 'Linnaeus', 1758),
(14, 'Homo', 'Genus', 11, 'Linnaeus', 1758),

-- Species
(15, 'Panthera leo', 'Species', 12, 'Linnaeus', 1758),
(16, 'Panthera tigris', 'Species', 12, 'Linnaeus', 1758),
(17, 'Felis catus', 'Species', 13, 'Linnaeus', 1758),
(18, 'Homo sapiens', 'Species', 14, 'Linnaeus', 1758);

INSERT INTO common_name (common_name_id, taxon_id, name, language) VALUES
(1, 15, 'Lion', 'English'),
(2, 15, 'León', 'Spanish'),
(3, 16, 'Tiger', 'English'),
(4, 17, 'Domestic Cat', 'English'),
(5, 17, 'House Cat', 'English'),
(6, 18, 'Human', 'English'),
(7, 18, 'Homme', 'French');

INSERT INTO synonym (synonym_id, taxon_id, name) VALUES
(1, 15, 'Felis leo'),
(2, 16, 'Felis tigris'),
(3, 17, 'Felis domesticus');

INSERT INTO conservation_status (status_id, status) VALUES
(1, 'Least Concern'),
(2, 'Vulnerable'),
(3, 'Endangered'),
(4, 'Critically Endangered');

INSERT INTO taxon_conservation (taxon_id, status_id, assessment_year) VALUES
(15, 2, 2021), -- Lion
(16, 3, 2022), -- Tiger
(17, 1, 2020), -- Cat
(18, 1, 2023); -- Human

INSERT INTO region (region_id, name) VALUES
(1, 'Africa'),
(2, 'Asia'),
(3, 'Europe'),
(4, 'Worldwide');

INSERT INTO taxon_region (taxon_id, region_id) VALUES
(15, 1), -- Lion in Africa
(16, 2), -- Tiger in Asia
(17, 4), -- Cat worldwide
(18, 4); -- Human worldwide

-- 1. Get all species and their corresponding genus
SELECT s.scientific_name AS species, g.scientific_name AS genus
FROM taxon s
JOIN taxon g ON s.parent_id = g.taxon_id
WHERE s.rank = 'Species';

-- 2. Get all taxa with their conservation status
SELECT g.scientific_name AS genus, COUNT(*) AS species_count
FROM taxon s
JOIN taxon g ON s.parent_id = g.taxon_id
WHERE s.rank = 'Species'
GROUP BY g.scientific_name;

-- 3. Get all species that are endangered or critically endangered
SELECT t.scientific_name, cs.status
FROM taxon t
JOIN taxon_conservation tc ON t.taxon_id = tc.taxon_id
JOIN conservation_status cs ON tc.status_id = cs.status_id
WHERE cs.status IN ('Endangered', 'Critically Endangered');

-- 4. Get the lineage of a specific species (e.g., Panthera leo)
WITH RECURSIVE lineage AS (
    SELECT taxon_id, scientific_name, rank, parent_id
    FROM taxon
    WHERE scientific_name = 'Panthera leo'

    UNION ALL

    SELECT t.taxon_id, t.scientific_name, t.rank, t.parent_id
    FROM taxon t
    JOIN lineage l ON t.taxon_id = l.parent_id
)

-- 5. Get all species found in a specific region (e.g., Africa)
SELECT * FROM lineage;

SELECT t.scientific_name, r.name AS region
FROM taxon t
JOIN taxon_region tr ON t.taxon_id = tr.taxon_id
JOIN region r ON tr.region_id = r.region_id
WHERE t.rank = 'Species';
