# Hospital Management and Efficiency Analytics Suite

An end-to-end Healthcare Analytics and Predictive Modeling solution developed using **Snowflake**, **Databricks (PySpark & Pandas)**, **MLflow Workspace**, and **Power BI**. 

This suite ingests, cleans, audits, and merges massive relational healthcare databases (Patients, Encounters, Procedures, Payers, and Organizations) to uncover systematic care patterns, operational bottlenecks, revenue leaks, and to train production-ready predictive models for precision clinical deployment.

---

## 📌 Project Overview & Goals
* **The Challenge:** Healthcare systems generate massive, complex volumes of operational and financial data daily. Manual tracking and fragmented relational schemas result in data auditing gaps, documentation leaks, and suboptimal resource allocation.
* **Primary Goal:** Optimize patient management, clinical throughput, and revenue cycle integrity using comprehensive statistical analysis and automated machine learning workflows.
* **Target Impact:** Mitigate **$70.4M in uncovered insurance claims** and systematically reduce the critically high **62.3% 30-day readmission rate** through proactive, data-driven interventions.

---

## 🛠️ Unified Technology Stack
* **Snowflake:** Data warehouse tier utilized for initial high-scale Exploratory Data Analysis (EDA), primary Key Performance Indicator (KPI) mining, and multi-table data auditing.
* **Databricks:** High-performance unified computing platform used for data cleaning, text normalisation, temporal engineering, feature extraction, and multi-table Spark joining.
* **MLflow:** Full lifecycle machine learning workspace used to track model parameters, evaluate classification/regression metrics (AUC, AP, RMSE, R²), log model artifacts, and register clinical model versions.
* **Power BI:** Business intelligence layer used to deliver rich executive tracking and an interactive operational dashboard.

---

## 📊 Core Relational Schema & Data Dictionary
The underlying dataset monitors healthcare metrics across **974 unique patients**, **27,891 care encounters**, **47,701 procedures**, and **10 insurance payers** spanning an 11-year window.

1. **Organizations (8 columns):** Healthcare facility metadata including location coordinates (`LAT`, `LON`) for regional accessibility studies.
2. **Patients (14 columns):** Demographics (`BIRTHDATE`, `MARITAL`, `RACE`, `ETHNICITY`, `GENDER`) and geography.
3. **Encounters (9 columns):** Clinical visit logs outlining `ENCOUNTERCLASS` (Ambulatory, Inpatient, Outpatient, Emergency, Wellness, Urgent Care), financial values (`BASE_ENCOUNTER_COST`, `TOTAL_CLAIM_COST`, `PAYER_COVERAGE`), and exact timestamps (`START`, `STOP`).
4. **Procedures (22 columns):** Treatment logs, surgical descriptors, and `BASE_COST` linked back to the parent encounter.
5. **Payers (7 columns):** Reimbursement provider metadata and headquarters logistics.

---

## 🔍 Advanced Data Auditing & Insights (EDA)
Comprehensive Spark/SQL data quality checks revealed critical care and documentation insights:
* **Completeness Gaps:** Identified **36,945 null rows** within procedure diagnostic reason codes (`ReasonCode` & `Description`) and **19,541 missing codes** in encounter fields—highlighting an operational documentation leak for condition-based billing analysis.
* **Financial Risks:** **48.71% of all encounters (13,586 visits)** resulted in **Zero Payer Coverage**, forcing either the patient or the hospital to absorb a combined **$70.4M in uncovered balances**. Uninsured encounters represent 31.6% (8,807 visits) of total workload, presenting the largest bad-debt risk.
* **Payer Disparities:** Commercial insurers (Humana, Aetna, Cigna, UnitedHealth) exhibit near-zero coverage rates in this dataset (<0.2%), while public plans like Medicaid (94% coverage) and Dual Eligible (89.3% coverage) absorb costs effectively.
* **Procedure Cost Drivers:** `Admit to ICU` stands out as the costliest procedure with an average base charge of **$206,260.40**, followed by `Coronary artery bypass grafting` at **$47,085.89**. Over its high frequency, `Electrical cardioversion` ($25,903.11 average cost across 1,383 runs) drove **$35.8M** in total spending.

---

## 🤖 Predictive Machine Learning Suite
Four production-ready machine learning models were developed inside the Databricks platform and logged to the MLflow registry:

### 1. Patient Mortality Risk Model (XGBClassifier)
* **Objective:** Automatically scores a patient's clinical risk matrix during emergency or inpatient intake to identify critical-care candidates before rapid decompensation.
* **Features Used:** Temporal mix, age band, emergency visit velocity, encounter class flags, and procedure volume matrices.
* **Performance Tuning:** Threshold calibrated at **0.40** to maximize clinical sensitivity (ensuring at-risk patients are not missed).

### 2. 30-Day Readmission Risk Model (XGBClassifier)
* **Objective:** Scores a patient at the precise moment of discharge to establish the probability of a 30-day turnaround. High-risk outliers are seamlessly flagged for care coordinators and post-discharge home nursing checks.
* **Impact:** Directly target the hospital's baseline **62.3% readmission rate** (17,366 encounters).

### 3. High-Cost Encounter Prediction Model (XGBClassifier)
* **Objective:** Acts as an automated financial forecasting guard. It scans demographics and intake classification to flag cases tracking to fall into the **top 25% of the hospital cost distribution**.
* **Impact:** Prompts billing teams to accelerate insurance pre-authorizations and clean claim documentation proactively.

### 4. Length of Stay (LOS) Regression Model (XGBRegressor)
* **Objective:** Calculates a precise length-of-stay duration in hours for incoming patients, giving bed floor management real-time capacity and staffing insights.
* **Performance:** Achieved an **R² score of 0.5850** with a **Test RMSE of 14.51 Hours**.
* **Context:** Over 99.7% of care encounters wrap up within 24 hours, making explicit hour-based predictive granularity crucial.

---

## 📈 Strategic Recommendations for Leadership
1. **At-Intake Financial Interventions:** Deploy dedicated financial counseling and Medicaid-enrollment support at emergency intake to address the 31.6% uninsured volume leakage.
2. **Commercial Claims Auditing:** Launch an immediate internal audit into commercial payer billing pipes (Aetna, Humana, UnitedHealth) to eliminate systematic contract friction or clearinghouse rejections causing the anomalous <0.2% coverage rates.
3. **Cardioversion Cost Engineering:** Form an administrative clinical task force to review pricing structures and workflow boundaries for `Electrical cardioversion`, given its disproportionate **$35.8M** aggregate footprint.
4. **Health Equity Initiatives:** Address stark structural discrepancies revealed during cost auditing; Native American ($7,828) and Black ($5,193) patient encounters carry significantly higher average costs than White ($3,231) and Asian ($2,585) encounters, indicating delayed access paths and advanced acuity at presentation.

---

## 📥 Deliverables & Downloads
The complete analysis, visual assets, and underlying relational frameworks are fully prepared for review. You can download the source artifacts directly below:

* **[Download Full Project Code (Jupyter Notebook)](Hospital%20Project%202-2.ipynb)**
* **[Download Predictive Analytics Suite Code (Databricks Notebook)](Predictive%20model.ipynb)**
* **[Download Structured SQL Auditing Framework (Snowflake Script)](HOSPITAL_EFFICIENCY_PROJECT-2.sql)**
