-- ============================================
-- STEP 1: Database Initialization
-- ============================================
DROP DATABASE IF EXISTS health_insurance;
CREATE DATABASE health_insurance;
USE health_insurance;

SOURCE C:/Users/bruce/Desktop/Chen_Li_p2_fa25/schema.sql;

-- ============================================
-- STEP 2: Load Datasets
-- ============================================

-- Heart Disease Dataset
LOAD DATA LOCAL INFILE '../heart.csv'
INTO TABLE HeartDiseaseData
FIELDS TERMINATED BY ',' 
IGNORE 1 LINES
(Age, Sex, ChestPainType, RestingBloodPressure, SerumCholesterol, 
 FastingBloodSugar, RestingECG, MaxHeartRate, ExerciseInducedAngina, 
 STDepression, STSlope, NumMajorVessels, Thalassemia, HeartDiseasePresent);

-- Diabetes Dataset
LOAD DATA LOCAL INFILE '../diabetes.csv'
INTO TABLE DiabetesData
FIELDS TERMINATED BY ',' 
IGNORE 1 LINES
(Pregnancies, Glucose, BloodPressure, SkinThickness, Insulin, 
 BMI, DiabetesPedigreeFunction, Age, DiabetesOutcome);

-- BRFSS / CVD Lifestyle Dataset
LOAD DATA LOCAL INFILE '../CVD_cleaned.csv'
INTO TABLE BRFSSLifestyleData
FIELDS TERMINATED BY ',' 
IGNORE 1 LINES
(GeneralHealth, LastCheckup, Exercise, SmokingHistory, AlcoholConsumption, 
 FruitConsumption, GreenVegConsumption, FriedPotatoConsumption,
 HeartDisease, SkinCancer, OtherCancer, Depression, Diabetes, Arthritis,
 Sex, AgeCategory, HeightCm, WeightKg, BMI);

-- ============================================
-- STEP 3: Verification Queries
-- ============================================

SELECT 'HeartDiseaseData' AS TableName, COUNT(*) AS RecordCount FROM HeartDiseaseData;
SELECT 'DiabetesData' AS TableName, COUNT(*) AS RecordCount FROM DiabetesData;
SELECT 'BRFSSLifestyleData' AS TableName, COUNT(*) AS RecordCount FROM BRFSSLifestyleData;

SELECT AVG(Age) AS AvgAge, AVG(SerumCholesterol) AS AvgChol
FROM HeartDiseaseData;

SELECT AVG(BMI) AS AvgBMI, AVG(Glucose) AS AvgGlucose
FROM DiabetesData;

SELECT 
    COUNT(*) AS Total,
    SUM(CASE WHEN SmokingHistory='Yes' THEN 1 ELSE 0 END) AS Smokers,
    SUM(CASE WHEN Exercise='Yes' THEN 1 ELSE 0 END) AS ActivePeople
FROM BRFSSLifestyleData;

-- ============================================
-- STEP 4: Create Test Customer and HealthProfile
-- ============================================

INSERT INTO Customer (CustLastName, CustFirstName, CustDOB, Gender)
VALUES ('Chen', 'Yujun', '2000-02-15', 'Male');

INSERT INTO CustomerHealthProfile (CustLastName, CustFirstName, CustDOB, DataSource)
VALUES ('Chen', 'Yujun', '2000-02-15', 'Heart Disease'),
       ('Chen', 'Yujun', '2000-02-15', 'Diabetes'),
       ('Chen', 'Yujun', '2000-02-15', 'BRFSS');

SELECT * FROM CustomerHealthProfile;
