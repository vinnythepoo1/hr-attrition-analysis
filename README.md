# 🏢 HR Employee Attrition Analytics

> A full-stack data analytics project analyzing employee attrition patterns using **MySQL**, **Python**, and **Power BI** — combining Business Analysis, Data Analysis, and Data Science into one end-to-end pipeline.

---

## 📌 Project Overview

Employee attrition is one of the most costly challenges in HR management. This project investigates **why employees leave** and builds a **machine learning model** to predict which employees are at risk — enabling HR teams to intervene before it's too late.

**Business Questions Answered:**
- Which departments and job roles have the highest attrition rates?
- Does overtime, income, or job satisfaction significantly affect attrition?
- Are employees being paid fairly relative to their peers at the same job level?
- Can we predict which employees are likely to leave — and how accurately?

---

## 🗂️ Dataset

**IBM HR Analytics Employee Attrition & Performance**
- Source: [Kaggle](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset)
- 1,470 employees × 35 columns
- Target variable: `Attrition` (Yes/No) — 16.1% Yes, 83.9% No (imbalanced)
- Fictional dataset created by IBM data scientists

---

## 🛠️ Tech Stack

| Layer | Tools |
|---|---|
| Database | MySQL 8.0, MySQL Workbench |
| Data Pipeline | Python 3.13, pandas, SQLAlchemy, pymysql |
| Statistical Analysis | scipy (Chi-square, T-test), numpy |
| Machine Learning | scikit-learn (RandomForestClassifier) |
| Visualization (EDA) | seaborn, matplotlib |
| Dashboard | Power BI Desktop |
| Version Control | Git, GitHub |

---

## 📁 Project Structure

```
hr-attrition-analysis/
├── .env                              ← DB credentials (not pushed)
├── .gitignore
├── README.md
│
├── sql/
│   ├── 01_create_schema.sql          ← Normalize flat CSV → 6 relational tables
│   └── 02_business_queries.sql       ← Advanced SQL: JOIN, CTE, Window Functions, View, Stored Procedure
│
├── python/
│   ├── 02_eda_deep_insights.ipynb    ← EDA: 3 sections with statistical testing
│   └── 03_ml_attrition_prediction.ipynb  ← ML: RandomForest + threshold tuning
│
├── powerbi/
│   └── hr_attrition_dashboard.pbix   ← 3-page interactive dashboard
│
└── images/
    ├── dashboard_page1.png
    ├── dashboard_page2.png
    └── dashboard_page3.png
```

---

## 🗄️ Stage 1: SQL — Database Design & Advanced Queries

### Schema Design (Normalization)

Transformed a flat 35-column CSV into **6 normalized relational tables** with proper Primary Keys and Foreign Key constraints:

```
hr_employee_attrition (raw)
         ↓
┌─────────────────────────────────────────────────────┐
│  departments  ←  employees  →  job_history          │
│                     ↓                               │
│               compensation                          │
│                     ↓                               │
│               performance                           │
│                     ↓                               │
│               attrition  ← (ML target table)        │
└─────────────────────────────────────────────────────┘
```

### Advanced SQL Techniques Demonstrated

| Technique | Business Question |
|---|---|
| **Multi-table JOIN** | Attrition rate by Department |
| **CTE (WITH)** | Rank JobRoles by attrition rate |
| **Window Function (RANK)** | Top attrition roles with ranking |
| **Window Function (AVG OVER PARTITION BY)** | Compare each employee's income vs their role average |
| **Correlated Subquery** | Find employees earning below their department average |
| **CASE WHEN (Binning)** | Attrition rate by tenure bucket (0-2y, 3-5y, 6-10y, 10y+) |
| **VIEW** | `vw_employee_attrition_summary` — reusable joined dataset for Python & Power BI |
| **Stored Procedure** | `GetAttritionByDepartment(dept_name)` — parameterized attrition report |

---

## 🐍 Stage 2: Python — EDA & Machine Learning

### Connection

Connected directly to MySQL using `SQLAlchemy` + `pymysql`. Credentials stored in `.env` file (never hardcoded).

```python
engine = create_engine(f"mysql+pymysql://{username}:{password}@{host}:{port}/{database}")
df = pd.read_sql("SELECT * FROM vw_employee_attrition_summary", engine)
```

---

### EDA Section A: Attrition Drivers

Tested key factors using appropriate statistical tests:

| Factor | Test Used | P-value | Result |
|---|---|---|---|
| OverTime vs Attrition | Chi-square | 0.000000 | ✅ Significant |
| MonthlyIncome vs Attrition | T-test | 0.000000 | ✅ Significant |
| JobSatisfaction vs Attrition | Chi-square | 0.000556 | ✅ Significant |

**Key Finding:** Employees who left earned on average **$4,787/month** vs **$6,833** for those who stayed — a 30% income gap.

**Early Attrition Pattern (Department × Tenure):**

| Department | 0-2 Years Attrition Rate |
|---|---|
| Human Resources | **46.2%** |
| Sales | **33.7%** |
| Research & Development | **25.6%** |

> Early attrition (first 2 years) is the dominant problem across ALL departments.

---

### EDA Section B: Compensation Fairness

- **JobLevel vs Income Correlation: r = 0.950** — compensation system is highly structured and fair by level
- **Gender Pay Gap:** Only statistically significant in **Research Director** role (p=0.017) — all other roles show no significant gap
- **Underpaid Employees:** 63 employees earning 30%+ below their JobLevel average have an attrition rate of **31.7%** vs company average of **16.1%** — nearly 2x higher

---

### EDA Section C: Employee Segments

Segmented employees into 4 personas based on income relative to peers and job satisfaction:

| Segment | Definition | Attrition Rate |
|---|---|---|
| **High Risk** | Below avg income + Low satisfaction | Highest |
| **At Risk** | Below avg income + OK satisfaction | High |
| **Disengaged** | OK income + Low satisfaction | Medium |
| **Stable** | OK income + OK satisfaction | Lowest |

**Critical finding:** Stable employees in Human Resources showed **0% attrition** — validating that fair compensation + job satisfaction = retention.

---

### Machine Learning: Attrition Prediction

**Model:** Random Forest Classifier

**Why Random Forest?**
- Handles mixed data types (numeric + categorical)
- Robust to class imbalance with `class_weight='balanced'`
- Provides feature importance for business interpretation

**Feature Engineering:**
- Queried all 31 columns directly from raw MySQL tables (not the simplified View)
- Label-encoded categorical features: Gender, MaritalStatus, EducationField, Department, JobRole, OverTime, BusinessTravel
- Dropped EmployeeNumber (ID — not a predictive feature)
- Train/test split: 80/20 with `stratify=y` to preserve class ratios

**Results:**

| Metric | Default (threshold=0.5) | Tuned (threshold=0.3) |
|---|---|---|
| Recall (Attrition=Yes) | 0.45 | **0.77** |
| Precision (Attrition=Yes) | 0.54 | 0.36 |
| F1 Score | 0.49 | 0.49 |
| ROC-AUC | **0.808** | 0.808 |

**Why threshold=0.3?**
For HR use cases, missing someone who will leave (False Negative) is more costly than a false alarm (False Positive). Lowering the threshold increases Recall from 45% → 77% — catching nearly 4 out of 5 employees who actually leave.

**Top Feature Importance:**

| Rank | Feature | Business Interpretation |
|---|---|---|
| 1 | MonthlyIncome | Lower income → higher attrition risk |
| 2 | OverTime | Overtime workers leave more often |
| 3 | Age | Younger employees more likely to leave |
| 4 | YearsAtCompany | Early tenure = higher risk |
| 5 | DailyRate | Pay structure impacts attrition |

---

## 📊 Stage 3: Power BI Dashboard

Connected Power BI directly to MySQL using MySQL Connector/NET with Basic authentication.

### Page 1 — Overview

![Dashboard Page 1](images/dashboard_page1.png)

**KPI Cards:**
- **Total Employees:** 1,470
- **Attrition Count:** 237
- **Attrition Rate:** 16.12%
- **Avg Monthly Income:** $6.5K

**Key Visuals:**
- Donut chart showing 83.88% retained vs 16.12% attrition
- Attrition by Department — Research & Development has the most employees but Sales has disproportionately high attrition relative to size
- Attrition by JobRole — Sales Executive and Research Scientist have the highest attrition counts
- Attrition by Gender — Male employees have higher raw attrition count due to larger headcount

---

### Page 2 — Attrition Deep Dive

![Dashboard Page 2](images/dashboard_page2.png)

**Interactive Slicers:** Department | Gender | OverTime

**Key Visuals:**
- **OverTime vs Attrition** — Employees working overtime show significantly higher attrition proportion (confirmed by Chi-square p<0.001)
- **JobSatisfaction vs Attrition** — Level 1 (lowest satisfaction) has the highest attrition proportion
- **Avg Income by Attrition** — Employees who left earned ~$4.8K avg vs ~$6.8K for those who stayed
- **Attrition by Tenure** — 0-2 year employees show highest attrition across all buckets (early attrition problem)
- **WorkLifeBalance vs Attrition** — Poor work-life balance (level 1) correlates with higher attrition
- **BusinessTravel vs Attrition** — Travel_Frequently group has noticeably higher attrition than Non-Travel

---

### Page 3 — Compensation & Segments

![Dashboard Page 3](images/dashboard_page3.png)

**KPI Cards:** Attrition Rate | Avg Years at Company | Avg Monthly Income

**Key Visuals:**
- **Avg Income by JobLevel** — Near-perfect linear progression (r=0.950), confirming well-structured compensation
- **Income by JobRole & Gender** — Visible gender gap in Research Director role; all other roles show parity
- **Attrition by MaritalStatus** — Single employees have highest attrition proportion (more mobility, fewer family commitments)
- **Attrition by EducationField** — Life Sciences and Medical fields have highest attrition counts

---

## 🔑 Key Business Insights & Recommendations

### 1. Fix Early Attrition First
> 46% of HR employees and 33% of Sales employees leave within their first 2 years. Invest in better onboarding, mentoring programs, and 90-day check-ins.

### 2. Address Overtime Policy
> Overtime is statistically significant (p<0.001) in driving attrition. Audit workload distribution and consider compensation adjustments for consistent overtime workers.

### 3. Audit the 63 Underpaid Employees
> 63 employees earning 30%+ below their JobLevel average have a 31.7% attrition rate — nearly 2x the company average. These are identifiable, actionable cases for immediate salary review.

### 4. Target the High-Risk Segment
> Employees with below-average compensation AND low job satisfaction are the highest attrition risk. HR should prioritize retention conversations with this group before they decide to leave.

### 5. Investigate Research Director Pay Equity
> The only statistically significant gender pay gap (p=0.017) exists in the Research Director role. A compensation audit for this specific role is recommended.

---

## ⚙️ Setup & Installation

### Prerequisites
- MySQL 8.0+
- Python 3.9+
- Power BI Desktop
- MySQL Connector/NET (for Power BI connection)

### Installation

```bash
# Clone repository
git clone https://github.com/vinnythepoo1/hr-attrition-analysis.git
cd hr-attrition-analysis

# Install Python dependencies
pip install sqlalchemy pymysql pandas scikit-learn seaborn matplotlib scipy python-dotenv
```

### Environment Setup

Create a `.env` file in the root directory:
```
DB_USERNAME=your_mysql_username
DB_PASSWORD=your_mysql_password
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=hr_attrition
```

### Database Setup

1. Download dataset from [Kaggle](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset)
2. Import `WA_Fn-UseC_-HR-Employee-Attrition.csv` into MySQL as `hr_employee_attrition`
3. Run `sql/01_create_schema.sql` to normalize into 6 tables
4. Run `sql/02_business_queries.sql` to create views, business queries, and stored procedures

### Running the Analysis

```bash
# Open Jupyter Notebook
jupyter notebook

# Run in order:
# 1. python/02_eda_deep_insights.ipynb
# 2. python/03_ml_attrition_prediction.ipynb
```

---

## 📈 Skills Demonstrated

| Domain | Skills |
|---|---|
| **Business Analysis** | Business question framing, insight storytelling, actionable recommendations |
| **Data Analysis** | EDA, statistical testing (Chi-square, T-test), correlation analysis, segmentation |
| **Data Engineering** | Database normalization, relational schema design, ETL pipeline |
| **Advanced SQL** | CTEs, Window Functions, Subqueries, Views, Stored Procedures |
| **Data Science** | Classification ML, class imbalance handling, threshold tuning, feature importance |
| **Data Visualization** | Power BI dashboard (3 pages), seaborn EDA charts |

---

## 👤 Author

**Vitcha** — [@vinnythepoo1](https://github.com/vinnythepoo1)

*Data Analytics Portfolio Project — 2024*
