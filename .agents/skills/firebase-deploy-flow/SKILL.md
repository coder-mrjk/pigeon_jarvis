---
name: firebase-deploy-flow
description: Playbook for auditing and deploying Firebase rules and indexes under the 100% Free Spark plan
---

# Firebase Free-Tier Spark Deploy Playbook

## Purpose
Guarantees zero-cost cloud footprint on Google Firebase by strictly adhering to the Spark plan quotas.

## Quota Checks
- Cloud Firestore: 50,000 reads/day, 20,000 writes/day, 1GB stored data.
- Firebase Auth: Free unlimited email/password and Google Sign-in.
- Firebase Hosting: 10GB storage, 360MB/day bandwidth.

## Deployment Commands
```bash
# Verify security rules
firebase deploy --only firestore:rules

# Verify Firestore indexes
firebase deploy --only firestore:indexes
```
