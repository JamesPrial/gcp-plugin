---
name: gcp-data
description: This skill should be used when the user asks about "BigQuery", "Firestore", "Cloud SQL", "AlloyDB", "Vertex AI", "machine learning on GCP", "data warehouse", "database on GCP", or any GCP data or AI service. Routes to specific data service skills.
version: 0.1.0
---

# GCP Data & AI Services

## Service Routing

Route the user's question to the appropriate sub-skill:

- **BigQuery / Analytics / Data Warehouse / bq CLI** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/data/bigquery/SKILL.md`
  - SQL analytics, datasets, tables, partitioning, cost optimization
- **Firestore / Document Database / NoSQL on GCP** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/data/firestore/SKILL.md`
  - Data modeling, queries, indexes, real-time listeners
- **Cloud SQL / AlloyDB / PostgreSQL / MySQL on GCP** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/data/cloud-sql/SKILL.md`
  - Managed relational databases, Auth Proxy, connections
- **Vertex AI / ML / Model Training / Gemini API** -> Read `${CLAUDE_PLUGIN_ROOT}/skills/data/vertex-ai/SKILL.md`
  - Machine learning, model endpoints, pipelines, generative AI

## Choosing the Right Data Service

### Decision Tree

1. **Need SQL analytics on large datasets?** -> BigQuery
   - Petabyte-scale, serverless, columnar storage
   - Best for: analytics, reporting, data warehousing, ETL

2. **Need a document/NoSQL database?** -> Firestore
   - Real-time sync, offline support, automatic scaling
   - Best for: mobile/web apps, real-time features, hierarchical data
   - Native mode (document DB) vs Datastore mode (key-value)

3. **Need a relational SQL database?** -> Cloud SQL or AlloyDB
   - Cloud SQL: Managed PostgreSQL, MySQL, SQL Server
   - AlloyDB: PostgreSQL-compatible, high performance, columnar engine
   - Best for: transactional workloads, existing SQL applications

4. **Need machine learning / AI?** -> Vertex AI
   - Custom training, AutoML, pre-built models, Gemini API
   - Best for: ML pipelines, predictions, generative AI

### Cost Considerations

- **BigQuery**: Pay per query (on-demand) or flat-rate slots. Use `--dry-run` to estimate costs.
- **Firestore**: Pay per read/write/delete operation plus storage. Design data models to minimize reads.
- **Cloud SQL**: Pay per instance hour plus storage. Right-size instances, use shared-core for dev.
- **AlloyDB**: Higher cost than Cloud SQL but significantly faster for analytics workloads.
- **Vertex AI**: Pay per training hour, prediction, and model hosting. Use Vertex AI Workbench for development.

## MCP Tools

Both the gcloud MCP and Firebase MCP servers provide data-related tools:
- Firestore operations are available through the Firebase MCP server (`mcp__firebase__*`)
- BigQuery and Cloud SQL operations use `gcloud` CLI or the gcloud MCP server

For full MCP tool reference, read `${CLAUDE_PLUGIN_ROOT}/skills/mcp-tools/SKILL.md`.
