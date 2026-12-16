# Serverless Random Number Generator (AWS Fargate Demo)

A lightweight, containerized Python/Flask web application built for **EN.605.635.82 (Fall 2026) — Project 2: Exploring Serverless Containers with AWS Fargate** by Bryam Ayvar.

The application serves a web interface that generates a random number between `1` and `100` on each request, packaged as a Docker container for local testing or serverless deployment on Amazon ECS with AWS Fargate.

## Repository Structure

```text
.
├── gen_random.py       # Flask web application and HTML template
├── requirements.txt    # Python dependencies
├── Dockerfile          # Container image definition (python:3.11-slim)
├── deploy.sh           # Build/run script for local testing and Amazon ECR pushes
└── README.md           # Project documentation
