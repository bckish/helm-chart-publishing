# Local Helm Chart Packaging and Publishing Lab

[Upstream attribution](UPSTREAM.md) · [MIT license](LICENSE)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-Helm-blue)](https://kubernetes.io/)
[![GitHub license](https://img.shields.io/github/license/AmanPathak-DevOps/Helm-Charts)](https://github.com/AmanPathak-DevOps/Helm-Charts/blob/main/LICENSE)

## Verified local publishing workflow (29 November 2026)

```bash
bash scripts/verify-packages.sh
```

Both inherited charts passed lint and rendering. The script packaged both charts, generated a temporary Helm repository index, served it only on `127.0.0.1:18088`, fetched both packages with Helm, verified byte equality, and rendered the downloaded archives. It removed the temporary repository after the test. GitHub CI repeats these checks; no GitHub Pages publication, external registry or workload deployment occurred. The inherited images themselves were not run or verified.

![Architecture Banner](assets/Architecture.png)
## 🚀 Introduction

This repository contains custom Helm charts for deploying and managing your Kubernetes applications. Helm simplifies Kubernetes deployments by packaging and automating application setup, allowing developers and teams to ship applications with greater speed and reliability.

These custom charts provide flexibility for advanced configurations, multiple environment support, and scalability in cloud-native environments. Whether you're deploying microservices, databases, or any other apps in your Kubernetes cluster, these Helm charts will serve as reusable templates.

## 🎯 Objective

The main goal of this project is to:
- **Create Custom Helm Charts** tailored for Kubernetes applications.
- **Package and Publish** Helm charts on GitHub Pages for public or private use.
- **Enable Reusability** by providing easily configurable Helm charts to simplify future deployments.

## 📘 Comprehensive Guide

For the original step-by-step guide by Aman Pathak, see Medium:
🔗 [Comprehensive Guide on Medium](https://amanpathakdevops.medium.com/how-to-package-and-publish-your-custom-helm-charts-a-hands-on-tutorial-c922c54f94a4)

This guide will walk you through:
- Setting up Helm charts from scratch.
- Structuring and organizing your Helm repository.
- Publishing your charts to GitHub Pages for easy reuse.
  
## 🚀 Getting Started

To install one of the Helm charts from this repository, you can add the Helm repo and install the chart as follows:

```bash
# Add the repository
helm repo add <repo_name> <repo_url>

# Install a chart
helm install <release_name> <repo_name>/<chart_name>
```

## 🌟 Features

- Customizable Values: Modify configurations via values.yaml to suit different environments.
- CI/CD Ready: Easily integrate with CI/CD pipelines for automated deployments.
- GitHub Pages Hosting: Host your Helm repository for public or private consumption.

## 📄 License
This project is licensed under the [MIT License](LICENSE).

Keep Learning! 🚀
