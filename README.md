# PlayIQ — AI-Native Google Play Analytics Prototype

PlayIQ is an end-to-end analytics and AI prototype designed to demonstrate how governed data engineering, automated monitoring, root cause analysis (RCA), and AI-native analytics can work together.

The project focuses on Google Play-style business scenarios including buyer behavior, spend, game performance, developer performance, user loyalty, operational monitoring, and multidimensional RCA.

> **Disclaimer:** This project uses entirely synthetic data and publicly inspired business concepts. It does not contain or represent proprietary Google data, internal Google systems, internal metric definitions, or business logic.

---

## Project Objective

Traditional analytics workflows often require analysts to manually investigate multiple dashboards and datasets when a business KPI changes.

PlayIQ demonstrates a different approach:

1. Build trusted analytical datasets.
2. Define governed business metrics.
3. Automatically detect significant KPI movements.
4. Validate data and pipeline health before performing business RCA.
5. Break anomalies down across relevant business dimensions.
6. Expose analytical capabilities through specialized AI Skills.
7. Route natural-language questions to the appropriate Skill.
8. Use an LLM only to explain governed evidence in business-friendly language.

---

## Architecture

```text
Synthetic Raw Data
        ↓
Raw Layer
        ↓
Staging Layer
        ↓
Core Star Schema
        ↓
Business Marts
        ↓
Governed Metric Definitions
        ↓
Monitoring + Anomaly Detection
        ↓
Root Cause Analysis
        ↓
AI Skills
        ↓
AI Agent
        ↓
Local LLM
        ↓
Grounded Business Response
```

A key design principle is that the LLM does not directly calculate business metrics or freely query raw transactional data.

Metric computation and RCA are performed deterministically using governed SQL and Python Skills. The LLM receives structured evidence and converts it into a concise business explanation.

---

## Data Architecture

### Raw Layer

Contains synthetic source-style datasets representing:

- Users
- Countries
- Devices
- Games
- Developers
- Transactions
- Installs
- Sessions
- Pipeline runs

### Staging Layer

Responsible for:

- Data type standardization
- Cleaning
- Deduplication
- Naming consistency
- Basic validation

### Core Data Model

The analytical model uses dimensional modeling with fact and dimension tables.

Examples include:

```text
Dimensions
----------
dim_date
dim_user
dim_country
dim_device
dim_game
dim_developer

Facts
-----
fact_transaction
fact_install
fact_session
fact_pipeline_run
```

---

## Business Marts

The project creates governed analytical marts for specific business domains.

### Buyer Mart

Provides metrics such as:

- Total buyers
- New buyers
- Returning buyers
- Total spend
- Average spend per buyer
- Average transaction value

### Spend Mart

Provides:

- Successful spend
- Successful transactions
- Failed transactions
- Refunds
- Transaction success rate
- Refund rate

### Game Performance Mart

Provides:

- Buyers
- Revenue
- Installs
- Install failures
- Sessions
- Crashes

### Developer Performance Mart

Aggregates performance at the developer level.

### User Loyalty Mart

Prototype behavioral segments include:

- LOYAL
- REPEAT
- ONE_TIME
- NON_BUYER

These classifications are prototype definitions created specifically for this project.

---

## Governed Metric Definitions

Metric definitions are stored separately from the AI layer.

Examples include definitions for:

- Buyers
- Spend
- Loyalty
- Game performance
- Monitoring metrics

The metric layer specifies approved data sources, metric meanings, grains, and allowed dimensions.

This prevents the AI layer from independently redefining important business metrics.

---

## Monitoring and Anomaly Detection

PlayIQ monitors daily KPI movements such as:

```text
Current Buyers
vs
Previous-Day Buyers

Current Spend
vs
Previous-Day Spend
```

The prototype calculates:

- Absolute change
- Percentage change
- Previous-period values
- Anomaly status

A 15% movement threshold is used for prototype demonstration purposes.

This threshold is not intended to represent a Google production rule.

In a production environment, thresholds could instead be based on statistical baselines, seasonality, historical distributions, or business-specific alerting policies.

---

## Root Cause Analysis

When an anomaly is detected, PlayIQ follows a structured RCA workflow.

```text
KPI Anomaly
     ↓
Data Quality Validation
     ↓
Pipeline Health Validation
     ↓
Operational Signals
     ↓
Country / Device Analysis
     ↓
Game / Developer Analysis
     ↓
Ranked Contributors
```

### Data and Pipeline Validation

Before interpreting a KPI movement as a business problem, the system checks signals such as:

- Pipeline failures
- SLA breaches
- Data freshness
- Missing keys
- Duplicate transactions
- Transaction status distributions

This reduces the risk of generating business explanations from incomplete or unreliable data.

### Multidimensional RCA

Business movements can then be decomposed across dimensions such as:

- Country
- Device
- Game
- Developer

The system ranks the largest observed contributors to a KPI movement.

The prototype deliberately distinguishes **contribution from causation**. A dimension associated with a decline is not automatically presented as the proven root cause.

---

## AI Skills

The project exposes governed analytics through specialized Python Skills.

```text
Buyer Skill
Spend Skill
Game Skill
Loyalty Skill
RCA Skill
```

Each Skill accesses approved analytical datasets rather than giving the LLM unrestricted access to raw data.

For example:

```text
Business Question
      ↓
RCA Skill
      ↓
Monitoring + Governed Marts
      ↓
Structured RCA Evidence
```

---

## AI Agent

The agent acts as the orchestration layer.

It determines the analytical intent of a question and routes it to the appropriate Skill.

Example:

```text
User:
"Why did spend decline on May 23?"

        ↓

Agent detects RCA intent

        ↓

RCA Skill

        ↓

Validate data reliability

        ↓

Retrieve KPI movement

        ↓

Retrieve dimensional contributors

        ↓

Structured evidence
```

---

## LLM Grounding and Hallucination Controls

The LLM is intentionally placed at the end of the analytical workflow.

```text
Governed Data
      ↓
Deterministic Calculations
      ↓
AI Skill
      ↓
Structured Evidence
      ↓
LLM
      ↓
Business Explanation
```

The LLM is instructed to:

- Use only supplied evidence
- Never invent metrics or numbers
- Never invent root causes
- Distinguish contributors from proven causes
- Identify insufficient evidence
- Avoid exposing internal implementation details

This separation allows deterministic analytics to remain responsible for factual calculations while the LLM focuses on interpretation and communication.

---

## Example RCA Flow

A detected spend movement may follow this workflow:

```text
Spend declines significantly
        ↓
Check pipeline health
        ↓
Check freshness / SLA
        ↓
Check transaction failures
        ↓
Check install failures
        ↓
Check crash rate
        ↓
If data is reliable:
        ↓
Country + Device decomposition
        ↓
Game + Developer decomposition
        ↓
Rank strongest observed contributors
        ↓
Generate grounded explanation
```

---

## Testing

The project separates deterministic testing from generative testing.

### Agent Routing Tests

Tests verify that different questions route to the correct Skill:

```text
Buyer question   → Buyer Skill
Spend question   → Spend Skill
Game question    → Game Skill
Loyalty question → Loyalty Skill
RCA question     → RCA Skill
```

### End-to-End AI Test

A separate test validates:

```text
Question
   ↓
Agent
   ↓
Skill
   ↓
Governed Evidence
   ↓
LLM
   ↓
Business Answer
```

This avoids unnecessarily invoking the LLM during every deterministic test.

---

## Technology Stack

- Python
- PostgreSQL
- SQL
- VS Code
- JSON-based metric definitions
- Ollama
- Qwen2.5 0.5B
- Requests
- GitHub

The small local language model is used only for the explanation layer. Analytical calculations and RCA remain deterministic.

---

## Repository Structure

```text
playiq-google-play-ai/
│
├── data/
│
├── sql/
│   ├── 01_raw_layer/
│   ├── 02_staging_layer/
│   ├── 03_core_layer/
│   ├── 04_business_marts/
│   └── 05_monitoring/
│
├── metric_definitions/
│
├── artificial_intelligence_skills/
│   ├── database_connection.py
│   ├── buyer_skill.py
│   ├── spend_skill.py
│   ├── game_skill.py
│   ├── loyalty_skill.py
│   └── rca_skill.py
│
├── artificial_intelligence_agent/
│   ├── agent.py
│   └── llm_response.py
│
├── tests/
│
├── requirements.txt
├── .gitignore
└── README.md
```

---

## Key Design Principles

**Govern metrics before exposing them to AI.**

**Validate data reliability before performing business RCA.**

**Use deterministic computation for numerical analytics.**

**Use specialized Skills as controlled interfaces to analytical data.**

**Use the LLM for interpretation rather than metric calculation.**

**Treat dimensional contributors as evidence, not automatically as proven causes.**

---

## Future Enhancements

Potential production extensions include:

- Statistical and seasonality-aware anomaly detection
- Dynamic threshold configuration
- Role-based access controls
- Query cost and safety controls
- More sophisticated agent intent detection
- Automated offline LLM evaluation
- Production observability and tracing
- Cloud deployment

These are intentionally outside the scope of the current prototype.