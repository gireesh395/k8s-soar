# Scenario 10 — Cloud Metadata Service Theft

## What is this scenario about?
When companies run applications in cloud systems like AWS or Google Cloud, the servers can talk to an internal background service called the Instance Metadata Service (IMDS). This service holds configuration data and highly confidential security keys that let the server do its job.

If an attacker manages to hack a container running inside Kubernetes, one of the very first things they will do is try to reach out to this hidden service to steal those master security keys. If they get them, they can hijack control of the cloud account.

## The Working Mechanism (How it works)

1. The Attack: The script inside this folder launches a basic container that simulates a hacked application. Once inside, it runs a loop that tries to connect to the universal cloud background IP address: 169.254.169.254. It continuously asks this IP to give up its configuration data.

2. The Detection: Our cluster security tools (Falco and Tetragon) monitor all network traffic moving out of containers. The moment they notice a regular container trying to talk to the secret 169.254.169.254 IP address, they flag it instantly as suspicious.

3. The Automation Response: Falco shoots an alert to our central handler. The handler immediately steps in, labels the hacked container as dangerous, and puts it into an isolated network quarantine so it cannot talk to the outside world or steal any keys.

## How to run it
Run the automated script inside this folder:
```bash
./run.sh
