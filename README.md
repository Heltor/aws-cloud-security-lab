[![Cloud IaC DevSecOps Pipeline](https://github.com/Heltor/aws-cloud-security-lab/actions/workflows/devsecops-iac.yml/badge.svg)](https://github.com/Heltor/aws-cloud-security-lab/actions/workflows/devsecops-iac.yml)

# AWS Cloud DevSecOps & Penetration Testing Lab (Purple Team)

Учебный полигон и портфолио-проект полного цикла обеспечения безопасности облачной инфраструктуры (Infrastructure as Code + Cloud Penetration Testing + Remediation) на базе **LocalStack**, **Terraform** и **GitHub Actions**.

## Архитектура и концепция (Purple Team Cycle)

Проект демонстрирует полный жизненный цикл работы с уязвимостями в облаке AWS:
1. **Vulnerable Baseline (`terraform/vulnerable/`):** Развертывание типичной облачной инфраструктуры с мисконфигурациями (публичный S3-бакет, захардкоженные ключи доступа, избыточные привилегии `AdministratorAccess`).
2. **Shift-Left DevSecOps (`.github/workflows/`):** Автоматический аудит IaC-кода и поиск утечек секретов в CI/CD с помощью **Checkov** и **Gitleaks**.
3. **Cloud Penetration Testing (`pentest-report/`):** Практическая эксплуатация уязвимостей через `aws-cli` (анонимная эксфильтрация данных из S3, перечисление IAM-политик, эскалация привилегий и закрепление через `backdoor-admin`).
4. **Hardened Remediation (`terraform/hardened/`):** Устранение уязвимостей (S3 Public Access Block, шифрование SSE-AES256, версионирование, перенос секретов в **AWS Secrets Manager**, внедрение **Principle of Least Privilege**).

---

## Структура репозитория

```text
├── .github/workflows/
│   └── devsecops-iac.yml       # CI/CD пайплайн со сканерами Gitleaks и Checkov
├── terraform/
│   ├── vulnerable/             # Исходная уязвимая инфраструктура
│   └── hardened/               # Исправленная безопасная конфигурация
├── pentest-report/
│   ├── images/                 # Скриншоты доказательств эксплуатации (PoC)
│   └── REPORT.md               # Детальный отчет о проведенном пентесте
└── docker-compose.yml          # Конфигурация локального облака LocalStack
```

---

## Быстрый старт (Локальный запуск)

### 1. Запуск эмулятора AWS (LocalStack)
```bash
docker compose up -d
aws configure --profile localstack # Access Key: test, Secret Key: test, Region: us-east-1
```

### 2. Развертывание инфраструктуры
```bash
cd terraform/hardened
terraform init
terraform apply -auto-approve
```

---

## Связанные проекты в портфолио
* **[devsecops-senior](https://github.com/Heltor/devsecops-senior)** — Безопасность приложений, цепочки поставок (SBOM, Cosign) и Runtime-защита кластера Kubernetes (Kyverno, HashiCorp Vault, Falco).
