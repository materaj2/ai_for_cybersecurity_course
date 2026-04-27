# AI for Cybersecurity: Zero to Hero Training Course

## Overview

This comprehensive Docker-based lab environment teaches advanced AI and machine learning applications in cybersecurity. The course covers 8 hands-on labs that progress from foundational concepts to real-world incident investigation scenarios.

## Course Structure

### Labs Overview

| Lab | Topic | Techniques |
|-----|-------|-----------|
| 1 | Environment Setup | Service connectivity, Python libraries, baseline configuration |
| 2 | AI Log Analysis | Isolation Forest, anomaly detection, Elasticsearch queries |
| 3 | Malware Classification | Random Forest, PE file features, feature importance |
| 4 | Phishing Detection | TF-IDF, NLP, Logistic Regression |
| 5 | OSINT Automation | Data correlation, threat intelligence, risk scoring |
| 6 | Vulnerability Assessment | CVSS/EPSS scoring, remediation prioritization |
| 7 | SOC Automation | Alert triage, incident classification, automated response |
| 8 | Capstone Challenge | Incident investigation, evidence correlation, reporting |

## Prerequisites

### System Requirements

- **Docker**: Latest version (check with `docker --version`)
- **Docker Compose**: Latest version (check with `docker-compose --version`)
- **Memory**: 8GB minimum RAM recommended
- **Disk Space**: 20GB free disk space minimum
- **OS**: Linux, macOS, or Windows with Docker Desktop

### Software Checks

```bash
# Verify prerequisites
docker --version
docker-compose --version
free -h  # Check available memory
df -h    # Check disk space
```

## Quick Start

### 1. Clone or Download the Lab Environment

```bash
cd /path/to/Lab_Setup
```

### 2. Run Setup Script

```bash
chmod +x setup.sh teardown.sh
./setup.sh
```

The setup script will:
- Verify Docker and Docker Compose installation
- Check system resources (RAM, disk space)
- Pull all required Docker images
- Start all services
- Wait for services to become healthy
- Display access URLs and credentials

### 3. Access the Lab Environment

After successful setup, you'll see:

```
======================================
Lab Environment Ready!
======================================

[+] Service URLs:
  Jupyter Notebook: http://localhost:8888
  Token: [your-token-here]
  Elasticsearch: http://localhost:9200
  Kibana: http://localhost:5601
  DVWA: http://localhost:8080
    Default credentials: admin / password

[+] Access Kali Linux:
  docker exec -it kali-linux bash

[+] To stop all services:
  ./teardown.sh
```

### 4. Open Jupyter Notebook

1. Navigate to `http://localhost:8888`
2. Enter the token when prompted
3. Open `notebooks` folder
4. Start with `Lab1_Environment_Setup.ipynb`

## Service Details

### Jupyter Notebook Server (Port 8888)

- Python 3 kernel
- Pre-installed libraries: scikit-learn, pandas, numpy, tensorflow, transformers
- Access: `http://localhost:8888`
- Mounted volumes: `./notebooks`, `./sample_data`

### Elasticsearch (Port 9200)

- Version: 8.x
- Single-node cluster
- For log storage and search
- API: `http://localhost:9200`
- Usage in Labs: 2, 7

### Kibana (Port 5601)

- Web UI for Elasticsearch
- Dashboard and visualization tool
- Access: `http://localhost:5601`
- Connect to Elasticsearch automatically

### DVWA (Port 8080)

- Damn Vulnerable Web Application
- Practice vulnerability scanning
- Credentials: admin / password
- Access: `http://localhost:8080`
- Usage in Labs: 6

### Kali Linux (Interactive)

- Penetration testing tools
- Access: `docker exec -it kali-linux bash`
- For OSINT exercises

### Filebeat

- Log shipping to Elasticsearch
- Collects Docker container logs
- Enables real-time log analysis

## Lab Details

### Lab 1: Environment Setup

**Duration**: 30 minutes
**Skills**: Infrastructure setup, connectivity testing, library verification

**What you'll learn**:
- Verify all services are running
- Test Python library imports
- Understand lab environment architecture
- Create your first security dataset

**Key Outcomes**:
- All services operational
- Libraries validated
- Sample data loaded

### Lab 2: AI Log Analysis

**Duration**: 45 minutes
**Skills**: Anomaly detection, feature engineering, Elasticsearch integration

**What you'll learn**:
- Load security log data
- Apply Isolation Forest for anomaly detection
- Extract features for ML
- Generate Elasticsearch queries programmatically
- Visualize detection results

**Key Outcomes**:
- Identify anomalies in logs
- Reduce false positives
- Real-time threat detection capability

### Lab 3: Malware Classification

**Duration**: 60 minutes
**Skills**: Binary classification, feature importance, model evaluation

**What you'll learn**:
- Extract PE file features
- Train Random Forest classifier
- Evaluate model performance (accuracy, ROC-AUC)
- Analyze feature importance
- Classify malware vs benign

**Key Outcomes**:
- 90%+ accuracy on test set
- Understand malware indicators
- Feature importance analysis

### Lab 4: Phishing Detection

**Duration**: 45 minutes
**Skills**: NLP, text classification, email security

**What you'll learn**:
- Extract TF-IDF features from email text
- Train Logistic Regression classifier
- Identify phishing keywords
- Test with sample emails
- Evaluate detection metrics

**Key Outcomes**:
- Email classification system
- Identify phishing indicators
- Email gateway integration ready

### Lab 5: OSINT Automation

**Duration**: 60 minutes
**Skills**: Data correlation, threat intelligence, risk scoring

**What you'll learn**:
- Simulate subdomain enumeration
- Correlate OSINT data from multiple sources
- Build IP to threat mappings
- Calculate risk scores
- Track threat evolution over time

**Key Outcomes**:
- Threat intelligence pipeline
- Risk prioritization framework
- OSINT automation capability

### Lab 6: Vulnerability Assessment

**Duration**: 60 minutes
**Skills**: CVSS/EPSS scoring, prioritization, remediation planning

**What you'll learn**:
- Parse vulnerability scan results
- Calculate CVSS scores
- Estimate exploit probability (EPSS)
- Prioritize remediation efforts
- Generate actionable remediation reports

**Key Outcomes**:
- Vulnerability prioritization system
- Remediation roadmap
- Impact assessment methodology

### Lab 7: SOC Automation

**Duration**: 90 minutes
**Skills**: Alert triage, incident classification, automated response

**What you'll learn**:
- Aggregate duplicate alerts
- Classify incident priority
- Generate automated response recommendations
- Build security chatbot
- Measure SOC efficiency improvements

**Key Outcomes**:
- 70% reduction in analyst workload
- Alert triage automation
- SOC efficiency metrics

### Lab 8: Capstone Challenge

**Duration**: 120 minutes
**Skills**: Incident investigation, evidence correlation, professional reporting

**Scenario**: "Operation Silent Exfil"
- Data breach investigation
- Multi-source evidence correlation
- Attacker profiling
- Impact assessment
- Remediation planning

**What you'll learn**:
- Integrate all previous techniques
- Investigate complex incidents
- Write professional reports
- Present findings

**Key Outcomes**:
- Complete incident report
- Evidence-based conclusions
- Remediation roadmap
- Portfolio project for resume

## Troubleshooting

### Issue: Services Not Starting

**Solution**:
```bash
# Check Docker daemon status
docker ps

# View service logs
docker-compose logs -f [service-name]

# Restart services
docker-compose down
docker-compose up -d
```

### Issue: Out of Memory

**Solution**:
```bash
# Stop unused containers
docker-compose down

# Increase Docker memory allocation in Docker Desktop settings
# Recommended: 8GB minimum

# Check resource usage
docker stats
```

### Issue: Port Already in Use

**Solution**:
```bash
# Find process using port
lsof -i :8888  # Check Jupyter port

# Kill process
kill -9 [PID]

# Or modify docker-compose.yml to use different ports
```

### Issue: Jupyter Token Not Working

**Solution**:
```bash
# Get new token
docker logs jupyter-server | grep token

# Or restart Jupyter
docker-compose restart jupyter
```

### Issue: Elasticsearch Unhealthy

**Solution**:
```bash
# Check Elasticsearch status
curl http://localhost:9200/_cluster/health

# Check logs
docker logs elasticsearch-server

# Restart Elasticsearch
docker-compose restart elasticsearch
```

## Data Files

### sample_logs.json
- ~50 security log entries
- Includes normal and suspicious activity
- Fields: timestamp, source_ip, destination_ip, event_type, destination_port, bytes_transferred

### pe_features.csv
- ~200 PE file samples
- Features: file_size, num_imports, entropy, num_sections, has_debug, is_packed
- Labels: benign/malware
- Used in Lab 3

### phishing_emails.csv
- ~100 email samples
- Features: subject, body_text, sender, has_links, urgency_score
- Labels: phishing/legitimate
- Used in Lab 4

### vuln_scan_results.json
- ~20 vulnerabilities
- Fields: CVE ID, CVSS score, component, affected systems
- Used in Lab 6

## Key Technologies

### ML/AI Libraries
- **scikit-learn**: Classification, anomaly detection
- **pandas**: Data manipulation
- **numpy**: Numerical computing
- **matplotlib/seaborn**: Visualization

### Security Tools
- **Elasticsearch**: Log storage and search
- **Kibana**: Visualization
- **DVWA**: Vulnerable application testing
- **Kali Linux**: Penetration testing tools

### Container Technology
- **Docker**: Containerization
- **Docker Compose**: Orchestration
- **Filebeat**: Log shipping

## Course Completion

Upon completing all labs, you will be able to:

1. **Identify anomalies** in security logs using ML
2. **Classify malware** from binary features
3. **Detect phishing emails** using NLP
4. **Automate OSINT** data collection and correlation
5. **Prioritize vulnerabilities** using risk scoring
6. **Triage security alerts** and reduce false positives
7. **Investigate incidents** using multiple data sources
8. **Present findings** in professional reports

## Certification and Next Steps

### Skills Demonstrated
- Security Operations (SIEM, log analysis)
- Threat Intelligence
- Incident Response
- Vulnerability Management
- Machine Learning for Security

### Recommended Certifications
- CEH (Certified Ethical Hacker)
- CISSP (Certified Information Systems Security Professional)
- GCIH (GIAC Certified Incident Handler)
- ECIH (Certified Ethical Hacker)

### Career Paths
- SOC Analyst
- Threat Intelligence Analyst
- Incident Response Specialist
- Security Data Scientist
- Vulnerability Management Specialist

## Cleanup

To remove all lab components:

```bash
./teardown.sh
```

This will:
- Stop all running containers
- Remove containers
- Remove volumes
- Clean up Docker resources

## Support and Resources

### Lab Issues
- Check service logs: `docker-compose logs [service]`
- Verify Docker installation
- Check disk space and RAM

### Learning Resources
- Each lab notebook contains detailed explanations
- Code comments explain key concepts
- Lab structure progresses from basics to advanced

### External Resources
- [Elasticsearch Documentation](https://www.elastic.co/guide/index.html)
- [scikit-learn Guide](https://scikit-learn.org/)
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)

## License

This training material is provided for educational purposes.

## Version

- Course Version: 1.0
- Last Updated: 2024-01-01
- Docker Compose Version: 3.8

## Contact

For issues or questions about the lab environment, refer to the troubleshooting section or check service logs using Docker commands.

---

**Ready to start?** Run `./setup.sh` and open Lab 1!
