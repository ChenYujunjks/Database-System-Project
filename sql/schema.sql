-- ============================================================
-- Physical Database Schema (Part 3)
-- Includes:
--   - Logical schema from Part 2
--   - Physical optimizations (Partitioning, Indexing, MV)
-- Authors: YiTan Li, Yujun Chen
-- Date: November 2025
-- ============================================================


-- =====================================================================
-- 1. LOGICAL SCHEMA (from Part 2)
-- =====================================================================

-- -------------------------
-- Customer entity
-- -------------------------
CREATE TABLE Customer (
    CustLastName VARCHAR(50) NOT NULL,
    CustFirstName VARCHAR(50) NOT NULL,
    CustMiddleInitial VARCHAR(1),
    CustSuffix VARCHAR(10),
    CustDOB DATE NOT NULL,
    SSN_TIN VARCHAR(20),
    CustAddress1 VARCHAR(100),
    CustCity VARCHAR(50),
    CustState VARCHAR(2),
    CustZip VARCHAR(10),
    Phone VARCHAR(20),
    Email VARCHAR(100),
    Gender VARCHAR(10),
    PRIMARY KEY (CustLastName, CustFirstName, CustSuffix, CustDOB)
);

-- -------------------------
-- Account entity
-- -------------------------
CREATE TABLE Account (
    AccountName VARCHAR(100) NOT NULL,
    AccountName2 VARCHAR(100),
    CompanyCode VARCHAR(20) NOT NULL,
    LocationAddress1 VARCHAR(100),
    LocationCity VARCHAR(50),
    LocationState VARCHAR(2),
    TaxIDNumber VARCHAR(20),
    NumberOfEmployees INT,
    PRIMARY KEY (AccountName, AccountName2, CompanyCode)
);

-- -------------------------
-- Contract entity
-- -------------------------
CREATE TABLE Contract (
    ContractNumber VARCHAR(50) PRIMARY KEY,
    CustLastName VARCHAR(50) NOT NULL,
    CustFirstName VARCHAR(50) NOT NULL,
    CustSuffix VARCHAR(10),
    CustDOB DATE NOT NULL,
    AccountName VARCHAR(100),
    CompanyCode VARCHAR(20),
    EffectiveDate DATE,
    TerminationDate DATE,
    Status VARCHAR(20),
    FOREIGN KEY (CustLastName, CustFirstName, CustSuffix, CustDOB)
        REFERENCES Customer(CustLastName, CustFirstName, CustSuffix, CustDOB)
);

-- -------------------------
-- Claim entity
-- -------------------------
CREATE TABLE Claim (
    ClaimNumber VARCHAR(50) PRIMARY KEY,
    ContractNumber VARCHAR(50) NOT NULL,
    ClaimDate DATE,
    ClaimAmount DECIMAL(12,2),
    ClaimStatus VARCHAR(20),
    FOREIGN KEY (ContractNumber) REFERENCES Contract(ContractNumber)
);

-- ============================================================
-- HEALTH DATA INTEGRATION TABLES
-- ============================================================

CREATE TABLE CustomerHealthProfile (
    HealthProfileID INT PRIMARY KEY AUTO_INCREMENT,
    CustLastName VARCHAR(50) NOT NULL,
    CustFirstName VARCHAR(50) NOT NULL,
    CustSuffix VARCHAR(10),
    CustDOB DATE NOT NULL,
    ProfileCreatedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    DataSource VARCHAR(100),
    FOREIGN KEY (CustLastName, CustFirstName, CustSuffix, CustDOB)
        REFERENCES Customer(CustLastName, CustFirstName, CustSuffix, CustDOB),
    INDEX idx_customer (CustLastName, CustFirstName, CustDOB)
);

CREATE TABLE HeartDiseaseData (
    RecordID INT PRIMARY KEY AUTO_INCREMENT,
    HealthProfileID INT NOT NULL,
    Age INT,
    Sex INT,
    ChestPainType INT,
    RestingBloodPressure INT,
    SerumCholesterol INT,
    FastingBloodSugar INT,
    RestingECG INT,
    MaxHeartRate INT,
    ExerciseInducedAngina INT,
    STDepression DECIMAL(3,1),
    STSlope INT,
    NumMajorVessels INT,
    Thalassemia INT,
    HeartDiseasePresent INT,
    RecordDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (HealthProfileID) REFERENCES CustomerHealthProfile(HealthProfileID),
    INDEX idx_age (Age),
    INDEX idx_diagnosis (HeartDiseasePresent)
);

CREATE TABLE DiabetesData (
    RecordID INT PRIMARY KEY AUTO_INCREMENT,
    HealthProfileID INT NOT NULL,
    Pregnancies INT,
    Glucose INT,
    BloodPressure INT,
    SkinThickness INT,
    Insulin INT,
    BMI DECIMAL(5,2),
    DiabetesPedigreeFunction DECIMAL(5,3),
    Age INT,
    DiabetesOutcome INT,
    RecordDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (HealthProfileID) REFERENCES CustomerHealthProfile(HealthProfileID),
    INDEX idx_age (Age),
    INDEX idx_bmi (BMI),
    INDEX idx_diagnosis (DiabetesOutcome)
);

CREATE TABLE BRFSSLifestyleData (
    RecordID INT PRIMARY KEY AUTO_INCREMENT,
    HealthProfileID INT NOT NULL,
    GeneralHealth VARCHAR(20),
    LastCheckup VARCHAR(50),
    Exercise VARCHAR(10),
    SmokingHistory VARCHAR(10),
    AlcoholConsumption INT,
    FruitConsumption INT,
    GreenVegConsumption INT,
    FriedPotatoConsumption INT,
    HeartDisease VARCHAR(10),
    SkinCancer VARCHAR(10),
    OtherCancer VARCHAR(10),
    Depression VARCHAR(10),
    Diabetes VARCHAR(10),
    Arthritis VARCHAR(10),
    Sex VARCHAR(10),
    AgeCategory VARCHAR(10),
    HeightCm DECIMAL(5,2),
    WeightKg DECIMAL(6,2),
    BMI DECIMAL(5,2),
    RecordDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    SurveyYear INT DEFAULT 2021,
    FOREIGN KEY (HealthProfileID) REFERENCES CustomerHealthProfile(HealthProfileID),
    INDEX idx_age_category (AgeCategory),
    INDEX idx_heart_disease (HeartDisease),
    INDEX idx_smoking (SmokingHistory),
    INDEX idx_exercise (Exercise)
);

CREATE TABLE ChronicDiseaseRisk (
    RiskID INT PRIMARY KEY AUTO_INCREMENT,
    HealthProfileID INT NOT NULL,
    DiseaseType VARCHAR(50),
    RiskScore DECIMAL(5,4),
    RiskLevel VARCHAR(20),
    PredictionDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    ModelVersion VARCHAR(50),
    ConfidenceScore DECIMAL(5,4),
    ContributingFactors JSON,
    FOREIGN KEY (HealthProfileID) REFERENCES CustomerHealthProfile(HealthProfileID),
    INDEX idx_disease_type (DiseaseType),
    INDEX idx_risk_level (RiskLevel),
    INDEX idx_prediction_date (PredictionDate)
);

CREATE TABLE HealthDataRaw (
    DataID INT PRIMARY KEY AUTO_INCREMENT,
    DataSource VARCHAR(100),
    DataType VARCHAR(50),
    FileName VARCHAR(255),
    UploadDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    RecordCount INT,
    RawDataContent JSON,
    DatasetMetadata JSON,
    ProcessedFlag BOOLEAN DEFAULT FALSE,
    ProcessedDate TIMESTAMP NULL,
    INDEX idx_source (DataSource),
    INDEX idx_processed (ProcessedFlag),
    INDEX idx_upload_date (UploadDate)
);

CREATE TABLE DataQualityLog (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    TableName VARCHAR(100),
    RecordID INT,
    QualityCheckType VARCHAR(50),
    IssueDescription TEXT,
    IssueDetectedDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    IssueResolved BOOLEAN DEFAULT FALSE,
    ResolvedDate TIMESTAMP NULL,
    INDEX idx_table (TableName),
    INDEX idx_resolved (IssueResolved)
);


-- =====================================================================
-- 2. PHYSICAL OPTIMIZATION (Partitioning, Indexing, MV)
-- =====================================================================

-- -------------------------------------------------------
-- PARTITIONING
-- -------------------------------------------------------

-- HeartDiseaseData partitioned by year of RecordDate
ALTER TABLE HeartDiseaseData
PARTITION BY RANGE (YEAR(RecordDate)) (
    PARTITION p_before_2020 VALUES LESS THAN (2020),
    PARTITION p_2020 VALUES LESS THAN (2021),
    PARTITION p_2021 VALUES LESS THAN (2022),
    PARTITION p_2022 VALUES LESS THAN (2023),
    PARTITION p_2023 VALUES LESS THAN (2024),
    PARTITION p_max VALUES LESS THAN MAXVALUE
);

-- BRFSS Lifestyle Data partitioned by SurveyYear
ALTER TABLE BRFSSLifestyleData
PARTITION BY RANGE (SurveyYear) (
    PARTITION p_2020 VALUES LESS THAN (2021),
    PARTITION p_2021 VALUES LESS THAN (2022),
    PARTITION p_2022 VALUES LESS THAN (2023),
    PARTITION p_max VALUES LESS THAN MAXVALUE
);

-- Claim partitioned by year of ClaimDate
ALTER TABLE Claim
PARTITION BY RANGE (YEAR(ClaimDate)) (
    PARTITION p_before_2020 VALUES LESS THAN (2020),
    PARTITION p_2020 VALUES LESS THAN (2021),
    PARTITION p_2021 VALUES LESS THAN (2022),
    PARTITION p_2022 VALUES LESS THAN (2023),
    PARTITION p_2023 VALUES LESS THAN (2024),
    PARTITION p_max VALUES LESS THAN MAXVALUE
);


-- -------------------------------------------------------
-- INDEXING & CLUSTERING
-- -------------------------------------------------------

-- Optimize customer lookups
CREATE INDEX idx_chp_customer
ON CustomerHealthProfile (CustLastName, CustFirstName, CustDOB);

-- Composite index for heart-disease analytics
CREATE INDEX idx_hd_profile_date
ON HeartDiseaseData (HealthProfileID, RecordDate);

-- Foreign-key join optimization
CREATE INDEX idx_contract_customer
ON Contract (CustLastName, CustFirstName, CustSuffix, CustDOB);

-- Lifestyle analytics composite index
CREATE INDEX idx_lifestyle_year_age
ON BRFSSLifestyleData (SurveyYear, AgeCategory);


-- -------------------------------------------------------
-- MATERIALIZED VIEWS
-- -------------------------------------------------------

-- Summary: Heart-disease incidence by age bucket and sex
CREATE MATERIALIZED VIEW mv_heart_disease_summary AS
SELECT
    Age,
    Sex,
    COUNT(*) AS NumRecords,
    SUM(CASE WHEN HeartDiseasePresent = 1 THEN 1 ELSE 0 END) AS PositiveCases
FROM HeartDiseaseData
GROUP BY Age, Sex;

-- Summary: Diabetes outcome by age group
CREATE MATERIALIZED VIEW mv_diabetes_age_summary AS
SELECT
    Age,
    COUNT(*) AS NumRecords,
    SUM(CASE WHEN DiabetesOutcome = 1 THEN 1 ELSE 0 END) AS PositiveCases
FROM DiabetesData
GROUP BY Age;

-- Lifestyle summary: annual heart disease and smoking correlation
CREATE MATERIALIZED VIEW mv_lifestyle_smoking_heartdisease AS
SELECT
    SurveyYear,
    SmokingHistory,
    COUNT(*) AS NumRecords,
    SUM(CASE WHEN HeartDisease = 'Yes' THEN 1 ELSE 0 END) AS HeartDiseaseCount
FROM BRFSSLifestyleData
GROUP BY SurveyYear, SmokingHistory;
