# Autonomous SRE Self-Healing, Chaos Engineering & OPA Policy-as-Code Platform

[English Documentation](#english-version) | [Türkçe Dokümantasyon](#turkce-versiyon)

```mermaid
flowchart TD
    subgraph Governance [1. Policy-as-Code Gate]
        Manifest[K8s Manifest] --> OPA{OPA Rego v1}
        OPA -- Non-Compliant --> Block[Deployment Blocked]
        OPA -- Compliant --> Deploy[Approved Workload]
    end

    subgraph Chaos_SRE [2. Chaos & Autonomous Self-Healing]
        Chaos[Chaos Monkey Fault Injection] -->|Kills Service| Target[Target Microservice]
        Engine[Python Remediator Engine] -->|Health Check Loop| Target
        Engine -->|Detects Outage & Restarts| Target
        Engine -->|Calculates MTTR| Report[Auto-Generated Post-Mortem .md]
    end

    Governance ~~~ Chaos_SRE
```

---

## <a name="english-version"></a>English Version

This repository demonstrates an enterprise **Platform Engineering & Site Reliability Engineering (SRE)** architecture combining **Policy-as-Code Governance (Open Policy Agent - Rego v1)**, **Chaos Engineering fault injection**, and an event-driven **Autonomous Self-Healing Engine** that automatically recovers degraded services and generates **SRE Incident Post-Mortem** reports with zero human intervention.

### Key Platform Engineering & SRE Capabilities

* **Policy-as-Code Security & FinOps Guardrails (`policies/k8s_guardrails.rego`):** Uses Open Policy Agent (OPA Rego v1) to audit Kubernetes manifests pre-deployment, blocking containers that lack `runAsNonRoot: true` (Security) or `resources.limits.memory` (FinOps).
* **Chaos Engineering Fault Injection (`chaos/chaos_monkey.sh`):** Simulates unexpected production outages by terminating critical runtime services to validate platform resilience.
* **Autonomous Self-Healing Engine (`remediator/engine.py`):** Continuously monitors target service health endpoints, detects failures within seconds, executes automated container recovery via Docker Engine API, and calculates **MTTR (Mean Time To Recovery)**.
* **Automated Incident Post-Mortem Generation (`incidents/`):** Produces structured Markdown SRE post-mortem reports capturing detection timestamps, recovery timestamps, root cause, and MTTR metrics after every self-healing event.

### Quick Start & Demo Flow

#### 1. Validate Policy-as-Code Guardrails (OPA)
```bash
# Test non-compliant manifest (Expected: Violation warnings)
opa eval -d policies/k8s_guardrails.rego -i samples/bad-deployment.yaml "data.kubernetes.admission.deny"

# Test hardened manifest (Expected: Empty/Pass)
opa eval -d policies/k8s_guardrails.rego -i samples/good-deployment.yaml "data.kubernetes.admission.deny"
```

#### 2. Spin Up the Self-Healing Stack
```bash
docker-compose up -d --build
```

#### 3. Trigger Chaos Engineering & Observe Recovery
```bash
# Inject fault by terminating the target service
chmod +x chaos/chaos_monkey.sh
./chaos/chaos_monkey.sh

# Watch the autonomous remediator logs in real-time
docker logs -f remediator
```
> **Result:** Once recovered, check the `incidents/` directory for the newly generated `POSTMORTEM_INC-*.md` report containing exact MTTR metrics.

### Project Structure

```text
autonomous-self-healing-policy-platform/
|-- policies/
|   `-- k8s_guardrails.rego      # OPA Rego v1 Security & FinOps admission policies
|-- samples/

|   |-- bad-deployment.yaml      # Non-compliant manifest (blocked by OPA)
|   `-- good-deployment.yaml     # Hardened & bounded manifest (approved by OPA)
|-- remediator/

|   |-- engine.py                # Event-driven self-healing & MTTR post-mortem engine
|   `-- Dockerfile               # Alpine Python runtime with Docker CLI integration
|-- chaos/
|   `-- chaos_monkey.sh          # Controlled fault injection script
|-- incidents/
|   `-- POSTMORTEM_INC-*.md      # Auto-generated SRE incident post-mortem reports
|-- docker-compose.yml           # Target microservice & autonomous remediator stack
|-- .gitignore
`-- README.md
```

---

## <a name="turkce-versiyon"></a>Türkçe Versiyon

Bu depo; **Policy-as-Code Yönetişimi (Open Policy Agent - Rego v1)**, **Kaos Mühendisliği (Chaos Engineering)** ve insan müdahalesine gerek kalmadan bozulan servisleri kurtarıp otomatik **SRE Post-Mortem** raporu üreten **Otonom Self-Healing Motorunu** bir araya getiren kurumsal bir **Platform Engineering & SRE** mimarisidir.

### Öne Çıkan Platform Engineering ve SRE Yetenekleri

* **Policy-as-Code Güvenlik ve FinOps Anayasası (`policies/k8s_guardrails.rego`):** Open Policy Agent (OPA) kullanarak Kubernetes manifestlerini dağıtım öncesi denetler; `runAsNonRoot: true` (Güvenlik) veya `resources.limits.memory` (FinOps) eksik olan konteynerleri reddeder.
* **Kaos Mühendisliği Simülasyonu (`chaos/chaos_monkey.sh`):** Sistem dayanıklılığını test etmek için kritik servisleri beklenmedik şekilde sonlandırarak arıza enjeksiyonu yapar.
* **Otonom Self-Healing Motoru (`remediator/engine.py`):** Hedef servis sağlığını sürekli izler, kesintiyi saniyeler içinde tespit eder, otomatik kurtarma aksiyonu alır ve **MTTR (Ortalama Kurtarma Süresi)** değerini hesaplar.
* **Otomatik Olay Sonrası Analiz Raporu (`incidents/`):** Her kurtarma operasyonu sonrasında tespit zamanı, kurtarma süresi ve kök neden analizini içeren kurumsal Markdown Post-Mortem raporu oluşturur.

### Hızlı Başlangıç ve Demo Akışı

#### 1. Policy-as-Code Kurallarını Test Etme (OPA)
```bash
# Kurallara uymayan manifest testi (Beklenen: İhlal uyarıları)
opa eval -d policies/k8s_guardrails.rego -i samples/bad-deployment.yaml "data.kubernetes.admission.deny"

# Güvenlik ve kaynak limitleri tanımlı manifest testi (Beklenen: Onay)
opa eval -d policies/k8s_guardrails.rego -i samples/good-deployment.yaml "data.kubernetes.admission.deny"
```

#### 2. Self-Healing Altyapısını Ayağa Kaldırma
```bash
docker-compose up -d --build
```

#### 3. Kaos Testini Başlatma ve Kurtarmayı İzleme
```bash
# Hedef servisi sonlandırarak arıza enjekte edin
chmod +x chaos/chaos_monkey.sh
./chaos/chaos_monkey.sh

# Otonom kurtarma motorunun loglarını canlı izleyin
docker logs -f remediator
```
> **Sonuç:** Kurtarma tamamlandığında `incidents/` klasörü altında oluşan `POSTMORTEM_INC-*.md` dosyasından **MTTR** metriklerini inceleyebilirsiniz.

