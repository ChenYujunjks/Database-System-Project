USE health_insurance;

-- Example 1: Raw data JSON
INSERT INTO HealthDataRaw (DataSource, DataType, FileName, RecordCount, RawDataContent, DatasetMetadata)
VALUES (
  'BRFSS Survey',
  'CSV',
  'CVD_cleaned.csv',
  2450,
  JSON_OBJECT(
    'columns', JSON_ARRAY('AgeCategory', 'Exercise', 'SmokingHistory', 'BMI'),
    'sample_record', JSON_OBJECT('AgeCategory', '45-49', 'Exercise', 'Yes', 'SmokingHistory', 'No', 'BMI', 27.5)
  ),
  JSON_OBJECT(
    'import_date', NOW(),
    'validated', TRUE,
    'notes', 'Data imported from CDC BRFSS 2022 dataset.'
  )
);

-- Example 2: AI model output JSON
INSERT INTO ChronicDiseaseRisk
(HealthProfileID, DiseaseType, RiskScore, RiskLevel, ModelVersion, ConfidenceScore, ContributingFactors)
VALUES (
  1,
  'Cardiovascular Disease',
  0.82,
  'High',
  'v2.1',
  0.93,
  JSON_OBJECT(
    'top_features', JSON_ARRAY('Age', 'Cholesterol', 'BMI'),
    'feature_importance', JSON_OBJECT('Age', 0.35, 'Cholesterol', 0.28, 'BMI', 0.20),
    'model_type', 'Gradient Boosted Tree'
  )
);

-- Verify.
SELECT DataID, DataSource, JSON_EXTRACT(RawDataContent, '$.sample_record') FROM HealthDataRaw;

SELECT * FROM HealthDataRaw;
SELECT * FROM ChronicDiseaseRisk;
