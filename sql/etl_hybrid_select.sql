USE health_insurance;
-- Verify.
SELECT DataID, DataSource, JSON_EXTRACT(RawDataContent, '$.sample_record') FROM HealthDataRaw;
SELECT 
  RiskID,
  DiseaseType,
  RiskLevel,
  RiskScore,
  JSON_EXTRACT(ContributingFactors, '$.top_features') AS TopFeatures,
  JSON_EXTRACT(ContributingFactors, '$.model_type') AS ModelType
FROM ChronicDiseaseRisk;
