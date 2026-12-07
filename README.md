
# ☕ Sizwe Coffee | Strategic Investment and Commercial Analytics

![SQL](https://img.shields.io/badge/SQL-4479A1?style=flat-square)
![Databricks](https://img.shields.io/badge/Databricks-FF3621?style=flat-square&logo=databricks&logoColor=white)
![Excel](https://img.shields.io/badge/Microsoft_Excel-217346?style=flat-square&logo=microsoftexcel&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-F2C811?style=flat-square&logo=powerbi&logoColor=black)
![Draw.io](https://img.shields.io/badge/Draw.io-F08705?style=flat-square&logo=diagramsdotnet&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white)

## 📌 Project Overview

An end-to-end data analytics capstone completed as part of the Witle Plus Data Analytics Specialisation.

The project investigates the commercial performance, profitability and working capital challenges of Sizwe Coffee, a coffee roasting and distribution business operating across Wholesale and Subscription channels in South Africa.

The analysis transforms transactional and financial data into actionable business insights, culminating in a strategic capital allocation recommendation supported by financial modelling and an interactive Power BI executive dashboard.

**Reporting period:** July 2023 to June 2025

**Business audience:** Board of Directors, Finance and Commercial Leadership

---

## 🎯 1. Business Problem

Despite growing revenue, Sizwe Coffee experienced declining gross margins and increasing pressure on cash collections.

The business required an evidence-based assessment of:

- The underlying drivers of gross margin deterioration.
- The causes of increasing receivables and overdue balances.
- The relative profitability and capital efficiency of its distribution channels.
- The optimal deployment of an available R5 million investment budget.
- The financial returns, operational constraints and risks associated with the proposed investment.

---

## 🛠️ 2. Technology Stack

| Technology | Application |
|---|---|
| Databricks | Data management and analytical environment |
| SQL | Data profiling, transformation, reconciliation and business analysis |
| Excel | Financial modelling, investment appraisal and sensitivity analysis |
| Power BI | Data modelling, DAX and interactive executive reporting |
| Draw.io | Entity relationship diagram and database documentation |
| GitHub | Project documentation and portfolio presentation |

---

## 🗂️ 3. Data Architecture and Analytical Scope

The project involved 25 managed data tables covering commercial operations, customer transactions, receivables, procurement and financial performance.

Key data volumes included:

| Dataset | Records |
|---|---:|
| Sales orders | 48,144 |
| Sales transaction lines | 168,172 |
| Customer invoices | 48,144 |
| General ledger transactions | 102,003 |
| Customers | 1,400 |
| Products | 23 |
| Sales representatives | 18 |

Data preparation included primary and foreign key validation, grain definition, relationship mapping, reconciliation and documentation of data quality exceptions.

### 🗄️ Entity Relationship Diagram (ERD)

The entity relationship diagram illustrates the analytical data architecture, including 13 core tables, primary keys, foreign keys and relationship cardinalities across commercial, receivables, inventory and financial data.

![Sizwe Coffee Entity Relationship Diagram](./images/05_erd.png)

**[📄 View complete ERD and data quality documentation](./01_ERD.pdf)**

---

## 🔍 4. Analytical Methodology

### Phase 1: Business Understanding and Data Validation

- Entity relationship modelling.
- Data profiling and grain documentation.
- Referential integrity and reconciliation checks.
- Identification of analytical limitations.

### Phase 2: Commercial Performance and Margin Diagnosis

- Year-on-year revenue and profitability analysis.
- Product and channel performance assessment.
- Price, volume and discount analysis.
- Gross margin decomposition into product mix and within-product effects.

### Phase 3: Receivables and Cash Pressure

- Historical year-end receivables reconstruction.
- Overdue balance and settlement period analysis.
- Payment terms and credit exposure assessment.
- Commercial cost attribution and financial reconciliation.

### Phase 4: Strategic Investment Analysis

- Channel operating contribution analysis.
- Receivables funding intensity assessment.
- Revenue reallocation and incremental growth comparison.
- Acquisition capacity and operational feasibility assessment.
- Discounted cash flow modelling.
- Scenario and sensitivity analysis.

### Phase 5: Executive Communication

- Interactive Power BI executive dashboard.
- Strategic investment board paper.
- Executive presentation and evidence-based recommendations.

---

## 📈 5. Key Business Findings

| Performance Indicator | FY2024 | FY2025 |
|---|---:|---:|
| Revenue | R441.00M | R480.00M |
| Gross profit | R152.98M | R158.42M |
| Gross margin | 34.69% | 33.00% |
| Year-end receivables | R60.29M | R88.60M |
| Overdue receivables | R5.10M | R25.90M |
| Average settlement days | 35.75 | 46.84 |

### Revenue Growth Without Equivalent Profitability

Revenue increased by 8.84%, while gross profit increased by only 3.55%. Gross margin declined by 1.69 percentage points.

### Product Mix Deterioration

Bulk Commercial increased its revenue share from 25.02% to 33.65%, despite generating a gross margin of only 19.91% in FY2025.

Margin decomposition identified product mix as the principal driver of margin deterioration rather than material changes in discounting.

### Deteriorating Cash Collections

Receivables increased by 46.95%, while overdue balances increased by 408.14%.

Wholesale accounted for 99.15% of outstanding receivables and 100% of overdue balances at the end of FY2025.

### Channel Economics

| FY2025 Indicator | Wholesale | Subscription |
|---|---:|---:|
| Revenue | R335.43M | R144.57M |
| Gross margin | 33.02% | 32.96% |
| Estimated operating contribution margin | 24.68% | 28.77% |
| Receivables as a percentage of revenue | 26.19% | 0.52% |
| Average settlement days | 84.13 | 3.85 |

Subscription demonstrated stronger estimated operating contribution margins and significantly lower receivables funding requirements.

Operating contribution represents an analytical estimate based on identified and allocated costs rather than statutory operating profit.

---

## 📊 6. Power BI Executive Dashboard

The interactive Power BI report translates the analytical findings into four executive decision-making pages.

The report incorporates a relational data model, DAX measures, financial year filtering, page navigation and integrated investment model outputs.

### Page 1: Executive Overview

![Executive Overview](images/01_executive_overview.png)

Provides a consolidated view of revenue, profitability, product performance, channel performance and receivables.

**Key insight:** Revenue growth has not translated into equivalent profitability or improved cash collections.

### Page 2: Margin Diagnosis

![Margin Diagnosis](images/02_product_mix.png)

Examines product profitability, changes in revenue composition and the underlying drivers of gross margin deterioration.

**Key insight:** Growth in lower-margin Bulk Commercial products explains the majority of the decline in gross margin.

### Page 3: Cash Pressure

![Cash Pressure](images/03_receivables.png)

Evaluates receivables growth, overdue balances, settlement periods and channel-specific credit exposure.

**Key insight:** Wholesale is the primary source of receivables funding pressure.

### Page 4: Investment Decision

![Investment Decision](images/04_strategic_investment.png)

Presents the proposed capital allocation, investment returns, projected cumulative cash flows and scenario outcomes.

**Key insight:** A phased investment offers a potentially attractive return, conditional on operational feasibility and receivables capital release.

---

## 💰 7. Strategic Investment Recommendation

The analysis recommends a phased reallocation of commercial activity towards the Subscription channel rather than an immediate deployment of the entire available investment budget.

| Investment Metric | Base Case |
|---|---:|
| Available investment budget | R5.00M |
| Proposed initial investment | R1.00M |
| Remaining uncommitted budget | R4.00M |
| Annualised revenue reallocation target | R10.00M |
| New Subscription customers required | 56 |
| Expected receivables capital release | R1.28M |
| Five-year net present value | R1.02M |
| Internal rate of return | 59.14% |
| Payback period | 2 years |
| Required rate of return | 12% |

The proposed revenue reallocation assumes replacement of Wholesale revenue with Subscription revenue rather than an automatic increase in total company revenue.

### Scenario Analysis

| Scenario | Five-Year NPV |
|---|---:|
| Downside | -R1.06M |
| Base Case | R1.02M |
| Upside | R3.92M |

The upside scenario requires approximately R210,000 in additional funding or equivalent cost reductions.

### Investment Conditions

The recommendation remains conditional on:

- Validation of customer acquisition and operational capacity.
- Confirmation of avoidable Wholesale costs.
- Realisation of the projected receivables capital release.
- Strengthened credit management and collection controls.
- Monthly monitoring of investment performance.

Without the expected capital release, the projected NPV becomes negative at approximately -R67,463.

All projected returns are modelled estimates based on documented assumptions and are not guaranteed outcomes.

---

## ✅ 8. Quality Assurance and Validation

The project incorporates multiple levels of analytical and financial validation:

- Primary and foreign key integrity checks.
- Transactional and financial reconciliation.
- Cross-platform validation between SQL, Excel and Power BI.
- 38 financial model validation checks.
- 30 Power BI reconciliation checks across four analytical areas.
- Dynamic assumption testing.
- Scenario and sensitivity testing.
- Documentation of unresolved data quality exceptions.

Identified limitations include customer onboarding chronology inconsistencies, source-to-ledger commercial cost differences and unverified acquisition capacity.

These limitations were incorporated into the investment recommendation rather than excluded from the decision-making process.

---


## 📁 9. Project Deliverables

| File | Description |
|---|---|
| [📄 01_ERD.pdf](./01_ERD.pdf) | Data architecture, entity relationships and data quality documentation |
| [💻 02_analysis.sql](./02_analysis.sql) | SQL analytical queries |
| [📓 03_analysis.ipynb](./03_analysis.ipynb) | Executed analytical notebook and documented findings |
| [📈 04_model.xlsx](./04_model.xlsx) | Financial model, investment appraisal and sensitivity analysis |
| [📊 05_pack.pbix](./05_pack.pbix) | Interactive Power BI executive report |
| [📋 06_board_paper.pdf](./06_board_paper.pdf) | Strategic investment board paper |
| [📽️ 07_presentation.pdf](./07_presentation.pdf) | Executive presentation |
| [🖼️ Dashboard Screenshots](./images/) | Power BI dashboard screenshots |

**Viewing instructions:** PDF documents, SQL queries and notebook outputs can be viewed directly on GitHub, subject to GitHub's rendering support. Download the Excel financial model and Power BI report to explore their interactive functionality using Microsoft Excel and Power BI Desktop.

---

## 💡 10. Technical and Business Competencies Demonstrated

### Technical Competencies

- SQL and relational database analysis
- Common table expressions and window functions
- Data profiling and quality assurance
- Data transformation and reconciliation
- Power BI data modelling and DAX
- Executive dashboard design
- Excel financial modelling

### Business and Analytical Competencies

- Financial and commercial analytics
- Gross margin decomposition
- Receivables and working capital analysis
- Discounted cash flow analysis
- Investment appraisal and scenario analysis
- Operational feasibility assessment
- Risk identification and mitigation
- Data storytelling and stakeholder communication
- Evidence-based strategic decision-making

---

## 📝 11. Conclusion

This project demonstrates how integrated data analytics can support strategic business decisions beyond conventional performance reporting.

By combining commercial analysis, financial modelling and executive visualisation, the project identifies the underlying causes of profitability and cash collection challenges and develops a measurable, risk-aware investment recommendation.

---

## 🎓 Acknowledgements and Data Usage

Completed as part of the Witle Plus Data Analytics Specialisation using the Sizwe Coffee educational case study.

This repository is intended for educational and professional portfolio purposes. Original course materials and raw datasets are not included. Publication of supporting project files is subject to applicable course permissions.
