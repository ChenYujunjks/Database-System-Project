import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, precision_score, recall_score, f1_score
from sklearn.metrics import classification_report, confusion_matrix, roc_curve, roc_auc_score
import joblib
import os
import warnings
warnings.filterwarnings('ignore')

sns.set_style('whitegrid')

DATASETS = {
    'heart_disease': {
        'file': 'datasets/heart.csv',
        'target': 'target',
        'name': 'Heart Disease'
    },
    'diabetes': {
        'file': 'datasets/diabetes.csv',
        'target': 'Outcome',
        'name': 'Diabetes'
    }
}

def train_model(dataset_key, config):
    print(f"\nTraining {config['name']}...")
    
    df = pd.read_csv(config['file'])
    X = df.drop(config['target'], axis=1)
    y = df[config['target']]
    
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42, stratify=y)
    
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)
    
    lr = LogisticRegression(max_iter=1000, random_state=42)
    lr.fit(X_train_scaled, y_train)
    
    rf = RandomForestClassifier(n_estimators=100, max_depth=10, random_state=42)
    rf.fit(X_train, y_train)
    
    lr_pred = lr.predict(X_test_scaled)
    lr_proba = lr.predict_proba(X_test_scaled)[:, 1]
    
    rf_pred = rf.predict(X_test)
    rf_proba = rf.predict_proba(X_test)[:, 1]
    
    lr_acc = accuracy_score(y_test, lr_pred)
    lr_auc = roc_auc_score(y_test, lr_proba)
    
    rf_acc = accuracy_score(y_test, rf_pred)
    rf_auc = roc_auc_score(y_test, rf_proba)
    
    print(f"LR: Acc={lr_acc:.3f}, AUC={lr_auc:.3f}")
    print(f"RF: Acc={rf_acc:.3f}, AUC={rf_auc:.3f}")
    
    os.makedirs('ml_model', exist_ok=True)
    
    fig, axes = plt.subplots(1, 2, figsize=(12, 4))
    sns.heatmap(confusion_matrix(y_test, lr_pred), annot=True, fmt='d', cmap='Blues', ax=axes[0], cbar=False)
    axes[0].set_title(f'LR - {config["name"]}')
    sns.heatmap(confusion_matrix(y_test, rf_pred), annot=True, fmt='d', cmap='Greens', ax=axes[1], cbar=False)
    axes[1].set_title(f'RF - {config["name"]}')
    plt.tight_layout()
    plt.savefig(f'ml_model/{dataset_key}_confusion.png', dpi=300)
    plt.close()
    
    plt.figure(figsize=(8, 6))
    fpr_lr, tpr_lr, _ = roc_curve(y_test, lr_proba)
    fpr_rf, tpr_rf, _ = roc_curve(y_test, rf_proba)
    plt.plot(fpr_lr, tpr_lr, label=f'LR (AUC={lr_auc:.3f})', linewidth=2)
    plt.plot(fpr_rf, tpr_rf, label=f'RF (AUC={rf_auc:.3f})', linewidth=2)
    plt.plot([0, 1], [0, 1], 'k--', alpha=0.3)
    plt.xlabel('FPR')
    plt.ylabel('TPR')
    plt.title(f'{config["name"]}')
    plt.legend()
    plt.savefig(f'ml_model/{dataset_key}_roc.png', dpi=300)
    plt.close()
    
    importance = pd.DataFrame({'feature': X.columns, 'importance': rf.feature_importances_}).sort_values('importance', ascending=True)
    plt.figure(figsize=(8, 6))
    plt.barh(importance['feature'], importance['importance'])
    plt.xlabel('Importance')
    plt.title(f'{config["name"]}')
    plt.tight_layout()
    plt.savefig(f'ml_model/{dataset_key}_features.png', dpi=300)
    plt.close()
    
    with open(f'ml_model/{dataset_key}_results.txt', 'w') as f:
        f.write(f"{config['name']} Results\n")
        f.write("="*50 + "\n\n")
        f.write(f"Dataset: {len(df)} samples\n")
        f.write(f"Train: {len(X_train)}, Test: {len(X_test)}\n\n")
        f.write(f"Logistic Regression:\n")
        f.write(f"  Accuracy: {lr_acc:.4f}\n")
        f.write(f"  ROC AUC: {lr_auc:.4f}\n\n")
        f.write(f"Random Forest:\n")
        f.write(f"  Accuracy: {rf_acc:.4f}\n")
        f.write(f"  ROC AUC: {rf_auc:.4f}\n\n")
        f.write("Top Features:\n")
        for _, row in importance.tail(5).iloc[::-1].iterrows():
            f.write(f"  {row['feature']}: {row['importance']:.4f}\n")
    
    joblib.dump(rf, f'ml_model/{dataset_key}_rf.pkl')
    joblib.dump(lr, f'ml_model/{dataset_key}_lr.pkl')
    joblib.dump(scaler, f'ml_model/{dataset_key}_scaler.pkl')
    
    return {'accuracy': rf_acc, 'auc': rf_auc}

if __name__ == "__main__":
    results = {}
    for key, config in DATASETS.items():
        try:
            metrics = train_model(key, config)
            results[config['name']] = metrics
        except Exception as e:
            print(f"Error: {e}")
    
    print("\nDone!")
    for name, metrics in results.items():
        print(f"{name}: Acc={metrics['accuracy']:.3f}, AUC={metrics['auc']:.3f}")