# Design Document

By Namir Salaheddine

## Scope

The database is designed to support the storage, management, and exploration of biological taxonomy data. It includes all entities necessary to represent biological classification hierarchies and related metadata commonly used by biodiversity platforms, educational resources, and conservation organizations.

As such, included in the database’s scope are:

* Taxa, including domains, kingdoms, phyla, classes, orders, families, genera, and species

* Hierarchical relationships between taxa, allowing full taxonomic lineages to be reconstructed

* Scientific naming information, including authorship and year of description

* Common names for taxa, including support for multiple languages

* Scientific name synonyms, representing historical or alternative classifications

* Conservation status assessments, such as Least Concern, Vulnerable, or Endangered

* Geographic regions and the association of taxa with one or more regions

Out of scope are elements such as individual organism records, genetic or genomic data, population statistics, ecological behavior, multimedia assets, and user authentication or permissions.

## Functional Requirements

This database will support:

* Creating, reading, updating, and deleting taxonomic records

* Traversing taxonomic hierarchies to retrieve ancestors or descendants of a taxon

* Associating taxa with multiple common names and scientific synonyms

* Tracking conservation status classifications for taxa

* Recording the geographic distribution of taxa across regions

* Performing analytical queries, such as counting species within higher taxa or identifying endangered species within a family

The database will not support direct user interaction features such as commenting, revision approval workflows, or automated synchronization with external taxonomy services.

## Representation

Entities are captured in SQLite tables with the following schema.

### Entities

The database includes the following entities:

### Taxon

The taxon table includes:

taxon_id, which specifies the unique ID for the taxon as an INTEGER. This column has the PRIMARY KEY constraint applied.

scientific_name, which specifies the scientific name of the taxon as TEXT. This column has the NOT NULL constraint applied.

rank, which specifies the taxonomic rank (e.g., Species, Genus, Family) as TEXT. This column has the NOT NULL constraint applied.

parent_id, which specifies the immediate parent taxon as an INTEGER. This column has a FOREIGN KEY constraint referencing the taxon_id column in the same table, enabling hierarchical relationships.

author, which specifies the authority who described the taxon as TEXT.

year_described, which specifies the year the taxon was described as an INTEGER.

A self-referencing foreign key is used to model the hierarchical structure of biological taxonomy.

### Common Names

The common_name table includes:

common_name_id, which specifies the unique ID for the common name as an INTEGER. This column has the PRIMARY KEY constraint applied.

taxon_id, which specifies the taxon to which the common name belongs as an INTEGER. This column has a FOREIGN KEY constraint referencing the taxon table.

name, which specifies the common name as TEXT. This column has the NOT NULL constraint applied.

language, which specifies the language of the common name as TEXT.

This table allows a taxon to have multiple common names.

### Synonyms

The synonym table includes:

synonym_id, which specifies the unique ID for the synonym as an INTEGER. This column has the PRIMARY KEY constraint applied.

taxon_id, which specifies the taxon to which the synonym refers as an INTEGER. This column has a FOREIGN KEY constraint referencing the taxon table.

name, which specifies the alternative scientific name as TEXT. This column has the NOT NULL constraint applied.

### Conservation Status

The conservation_status table includes:

status_id, which specifies the unique ID for the conservation status as an INTEGER. This column has the PRIMARY KEY constraint applied.

status, which specifies the conservation category as TEXT. This column has the UNIQUE and NOT NULL constraints applied.

### Taxon Conservation

The taxon_conservation table includes:

taxon_id, which specifies the taxon being assessed as an INTEGER. This column has a FOREIGN KEY constraint referencing the taxon table.

status_id, which specifies the assigned conservation status as an INTEGER. This column has a FOREIGN KEY constraint referencing the conservation_status table.

assessment_year, which specifies the year of the assessment as an INTEGER.

The combination of taxon_id and status_id forms a composite PRIMARY KEY.

### Region

The region table includes:

region_id, which specifies the unique ID for the region as an INTEGER. This column has the PRIMARY KEY constraint applied.

name, which specifies the name of the region as TEXT. This column has the UNIQUE and NOT NULL constraints applied.

### Taxon Region

The taxon_region table includes:

taxon_id, which specifies the taxon found in the region as an INTEGER. This column has a FOREIGN KEY constraint referencing the taxon table.

region_id, which specifies the region in which the taxon is found as an INTEGER. This column has a FOREIGN KEY constraint referencing the region table.

The combination of taxon_id and region_id forms a composite PRIMARY KEY.

## Relationships

The below entity relationship diagram describes the relationships among the entities in the database.

![Diagram](diagram.png)

As detailed by the diagram:

A taxon may have 0 to many child taxa, while each taxon has at most one parent taxon.

A taxon can have 0 to many common names, while each common name belongs to one and only one taxon.

A taxon can have 0 to many synonyms, while each synonym refers to one and only one taxon.

A taxon may be associated with 0 to many conservation status assessments, and each conservation status may apply to 0 to many taxa.

A taxon may be found in 0 to many regions, and each region may contain 0 to many taxa.

## Optimizations

Given that users frequently query taxonomic hierarchies and filter taxa by rank, indexes are created on the following columns:

parent_id in the taxon table, to improve performance of hierarchical and recursive queries

rank in the taxon table, to improve filtering by taxonomic rank

These indexes improve performance for the most common query patterns without introducing unnecessary overhead.

## Limitations

The current schema assumes a strictly hierarchical taxonomy and does not enforce biological rank validity. As such, it is possible to create logically invalid relationships (e.g., a species acting as a parent taxon).

Additionally, the database does not track historical changes to taxonomy beyond basic synonym support. Supporting full taxonomic revision histories would require additional tables and temporal data.