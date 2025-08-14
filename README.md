# n8n Controlled Node Deployment

A secure, controlled n8n deployment with pre-installed Langfuse community node and configurable base node access control using multi-stage Docker builds.

## 📋 **Project Summary**

This project provides a **production-ready n8n deployment** with:

- **🔒 Controlled Node Access** - Choose between whitelist (restrictive) or blacklist (permissive) approaches
- **🚀 Pre-installed Langfuse Node** - AI prompt management available immediately without manual installation
- **🛡️ Security Focused** - Community node installation disabled, specific base nodes excluded by default
- **🐳 Docker Optimized** - Multi-stage builds ensure nodes persist despite volume mounts
- **⚙️ Easy Configuration** - Simple YAML file to switch between modes and customize node lists

**Default Configuration:** Blacklist mode excluding `executeCommand`, `code`, and `ssh` nodes.

## 🎯 **What This Achieves:**

### **Core Functionality:**
✅ **Pre-installed Langfuse Node** - AI prompt management ready out-of-the-box  
✅ **Configurable Node Access** - Switch between whitelist/blacklist modes  
✅ **Fast Startup** - No runtime node installation delays  
✅ **Volume Mount Safe** - Nodes persist despite volume overrides  
✅ **Reproducible** - Same nodes available every deployment  

### **Security Features:**
✅ **Community Node Installation Disabled** - Prevents unauthorized node installation  
✅ **Configurable Node Access** - Specific base nodes excluded by default  
✅ **Controlled Environment** - Only specified nodes available based on mode  
✅ **Enterprise Ready** - Immutable image approach for production deployment  

## 🏗️ **How It Works:**

### **Multi-Stage Docker Build:**
```dockerfile
# Stage 1: Install community nodes in base image
FROM n8nio/n8n:latest as base
WORKDIR /home/node/.n8n
RUN mkdir -p nodes
RUN npm install --omit=dev --no-package-lock --no-save @langfuse/n8n-nodes-langfuse
RUN chown -R node:node /home/node/.n8n

# Stage 2: Copy nodes to final image
FROM n8nio/n8n:latest
COPY --from=base --chown=node:node /home/node/.n8n/nodes /home/node/.n8n/nodes
WORKDIR /home/node/.n8n
```

### **Node Control Mechanism:**
- **Environment Variables:** `NODES_INCLUDE` (whitelist) or `NODES_EXCLUDE` (blacklist)
- **Runtime Control:** n8n loads only specified nodes at startup
- **Configuration File:** `n8n-deployment.yaml` defines mode and node lists
- **Deployment Script:** `deploy.sh` reads config and sets appropriate environment variables

### **Volume Management:**
- **Data Volume:** `n8n_data` for persistent workflow data
- **Config Mount:** `n8n-config.json` for data persistence (encryption key)
- **Node Installation:** Pre-installed in image, not affected by volumes

## 📁 **Project Structure:**

```
n8n-controlled-node-deployment/
├── README.md              # 📖 Documentation (this file)
├── Dockerfile             # 🐳 Multi-stage build for Langfuse node
├── docker-compose.yml     # 🚀 Deployment configuration
├── n8n-deployment.yaml    # ⚙️ Node control configuration (blacklist default)
├── deploy.sh              # 🚀 Main deployment script
├── test-build.sh          # 🧪 Build validation tests
├── test-deployment.sh     # 🚀 Deployment verification tests
├── n8n-config.template.json # 🔒 Security template
└── .gitignore            # 🚫 Git ignore patterns
```

### **File Requirements:**
- **Required:** `Dockerfile`, `docker-compose.yml`, `README.md`, `.gitignore`, `n8n-config.template.json`
- **User Created:** `n8n-config.json` (create from template with your encryption key)
- **Optional:** `test-build.sh`, `test-deployment.sh` (for automated testing)

## 🚀 **Quick Start:**

### **Prerequisites:**
- Docker Desktop installed
- Docker Compose available

### **1. Clone and Setup:**
```bash
git clone <your-repo>
cd n8n-controlled-node-deployment
```

### **2. Security Setup (Required):**
```bash
# Copy the template and generate a secure encryption key
cp n8n-config.template.json n8n-config.json

# Generate a secure encryption key (32 characters)
openssl rand -base64 24

# Edit n8n-config.json and replace YOUR_ENCRYPTION_KEY_HERE with your generated key
```

**⚠️ Security Note:** Never commit `n8n-config.json` to version control as it contains sensitive encryption keys.

### **3. Create n8n Data Volume (if needed):**
```bash
docker volume create n8n_data
```

### **4. Deploy with Default Configuration (Blacklist):**
```bash
# Deploy with default blacklist configuration
./deploy.sh

# Verify deployment
./test-deployment.sh
```

### **5. Access n8n:**
- **URL:** `http://localhost:5678`
- **Authentication:** Use your existing n8n account or create a new one
- **Langfuse Node:** Available immediately in the node list
- **Excluded Nodes:** Execute Command, Code, and SSH nodes are hidden

## ⚙️ **Configuration Options:**

### **Current Default Configuration (Blacklist):**
```yaml
# n8n-deployment.yaml
mode: "blacklist"  # Default mode

nodes:
  blacklist:
    - "n8n-nodes-base.executeCommand"  # Exclude Execute Command
    - "n8n-nodes-base.code"            # Exclude Code node
    - "n8n-nodes-base.ssh"             # Exclude SSH node

community:
  packagesEnabled: false  # Disable community node installation
  preInstalled:
    - "@langfuse/n8n-nodes-langfuse"  # Pre-installed Langfuse node
```

### **Switching to Whitelist Mode:**

**⚠️ Important:** Always clean your Docker environment before switching modes to avoid conflicts.

#### **Step 1: Clean Docker Environment:**
```bash
# Stop and remove containers
docker-compose down

# Remove custom image
docker rmi n8n-controlled-node-deployment-n8n:latest

# Verify cleanup
docker images | grep n8n
```

#### **Step 2: Edit Configuration:**
```yaml
# n8n-deployment.yaml
mode: "whitelist"  # Change from "blacklist" to "whitelist"

nodes:
  whitelist:
    - "n8n-nodes-base.executeCommand"
    - "n8n-nodes-base.manualTrigger"
    - "n8n-nodes-base.scheduleTrigger"
    - "n8n-nodes-base.webhook"
    - "n8n-nodes-base.httpRequest"
    - "n8n-nodes-base.set"
    - "n8n-nodes-base.if"
    - "n8n-nodes-base.merge"
    - "n8n-nodes-base.splitInBatches"
    - "n8n-nodes-base.wait"
    - "n8n-nodes-base.code"
    - "n8n-nodes-base.filter"
    - "n8n-nodes-base.switch"
    - "n8n-nodes-base.errorTrigger"
    - "n8n-nodes-base.start"
    - "n8n-nodes-base.respondToWebhook"
    - "n8n-nodes-base.trigger"
    - "n8n-nodes-base.cron"
  
  # Comment out blacklist when using whitelist
  # blacklist:
  #   - "n8n-nodes-base.executeCommand"
  #   - "n8n-nodes-base.code"
  #   - "n8n-nodes-base.ssh"
```

#### **Step 3: Redeploy:**
```bash
# Deploy with new whitelist configuration
./deploy.sh

# Verify deployment
./test-deployment.sh
```

### **Mode Comparison:**

| **Aspect** | **Blacklist (Default)** | **Whitelist** |
|-------------|-------------------------|---------------|
| **Security Level** | Medium - excludes specific nodes | High - only specified nodes available |
| **Flexibility** | High - most nodes available | Low - restricted to specified nodes |
| **Use Case** | Development, targeted security | Production, maximum security |
| **Default Exclusions** | Execute Command, Code, SSH | None (all nodes excluded by default) |

## 🧪 **Testing & Deployment:**

### **Three-File Workflow:**
The project uses a three-file approach for complete testing and deployment:

1. **`test-build.sh`** - Pre-deployment testing (validates Docker build)
2. **`deploy.sh`** - Main deployment script (reads config and deploys)
3. **`test-deployment.sh`** - Post-deployment testing (validates running container)

### **Complete Workflow:**
```bash
# 1. Test build (before deployment)
./test-build.sh

# 2. Deploy with configuration (blacklist/whitelist)
./deploy.sh

# 3. Verify deployment (after deployment)
./test-deployment.sh
```

### **Team Configuration Workflow:**
```bash
# 1. Edit configuration file
nano n8n-deployment.yaml  # Change mode: "whitelist" or "blacklist"

# 2. Clean Docker environment (IMPORTANT!)
docker-compose down
docker rmi n8n-controlled-node-deployment-n8n:latest

# 3. Deploy with new configuration
./deploy.sh

# 4. Verify the deployment
./test-deployment.sh
```

## 🔍 **Manual Verification Commands:**

### **Check Container Status:**
```bash
docker-compose ps
```

### **View n8n Logs:**
```bash
docker-compose logs n8n
```

### **Verify Pre-installed Nodes:**
```bash
docker exec n8n-custom ls -la /home/node/.n8n/nodes/
docker exec n8n-custom cat /home/node/.n8n/nodes/package.json
```

### **Check Node Control Environment Variables:**
```bash
# Check current mode configuration
docker exec n8n-custom env | grep -E "(NODES_INCLUDE|NODES_EXCLUDE)"
```

## 🛠️ **Customization:**

### **Add More Community Nodes:**

1. **Update Dockerfile:**
   ```dockerfile
   # Add your community node
   RUN npm install --omit=dev --no-package-lock --no-save @your-org/your-node
   ```

2. **Rebuild and Deploy:**
   ```bash
   docker-compose down
   docker-compose build --no-cache
   ./deploy.sh
   ```

### **Modify Node Lists:**

1. **Edit `n8n-deployment.yaml`:**
   - Change `mode` between "whitelist" and "blacklist"
   - Modify node arrays under the appropriate mode
   - Comment out unused mode section

2. **Clean and Redeploy:**
   ```bash
   docker-compose down
   docker rmi n8n-controlled-node-deployment-n8n:latest
   ./deploy.sh
   ```

## 🚨 **Benefits:**

1. **Pre-installed Langfuse Node** - Available immediately without manual installation
2. **Fast Deployment** - No waiting for node installation during container startup
3. **Consistent Environment** - Same nodes available every time you deploy
4. **Volume Independent** - Nodes persist despite volume mount overrides
5. **Immutable Images** - Nodes baked into image, not runtime installed
6. **Flexible Security** - Choose between whitelist and blacklist approaches
7. **Enterprise Ready** - Production-ready deployment with controlled node access

## 🔄 **Troubleshooting:**

### **If Langfuse Node Not Appearing:**
1. Check build logs: `docker-compose logs n8n`
2. Verify node installation: `docker exec n8n-custom cat /home/node/.n8n/nodes/package.json`
3. Restart container: `docker-compose restart`

### **If Node Control Not Working:**
1. Verify environment variables: `docker exec n8n-custom env | grep -E "(NODES_INCLUDE|NODES_EXCLUDE)"`
2. Check configuration file: `cat n8n-deployment.yaml`
3. Clean Docker environment and redeploy: `docker-compose down && docker rmi n8n-controlled-node-deployment-n8n:latest && ./deploy.sh`

### **If Community Node Installation Not Disabled:**
1. Verify environment variable: `docker exec n8n-custom env | grep N8N_COMMUNITY_PACKAGES_ENABLED`
2. Check n8n version: `docker exec n8n-custom n8n --version`
3. Restart container: `docker-compose restart`

## 🧹 **Docker Cleanup & Fresh Start:**

### **Complete Cleanup (Fresh Start):**
```bash
# Stop and remove containers/networks
docker-compose down

# Remove custom n8n image (keeps official n8n:latest)
docker rmi n8n-controlled-node-deployment-n8n:latest

# Verify cleanup
docker images | grep n8n
docker ps -a | grep n8n
```

### **When to Use Cleanup:**
- **Switching between whitelist/blacklist modes** (ALWAYS required)
- **Testing new configurations** or troubleshooting
- **Starting completely fresh** (⚠️ **WARNING:** This will delete all workflows and credentials)

## 🏢 **Enterprise Deployment:**

This approach is perfect for enterprise deployment because:

- **Immutable Images:** Nodes pre-installed, no runtime changes
- **Fast Scaling:** Quick container startup for horizontal scaling
- **Reproducible:** Same image = same nodes every time
- **Azure/AKS Ready:** Works perfectly with container registries and orchestration

### **Azure/AKS Implementation:**
```yaml
# AKS Deployment with custom n8n image
apiVersion: apps/v1
kind: Deployment
metadata:
  name: n8n
spec:
  replicas: 3
  template:
    spec:
      containers:
      - name: n8n
        image: your-acr.azurecr.io/n8n-with-langfuse:latest
        ports:
        - containerPort: 5678
```

## 🏥 **Health Checks & Kubernetes Deployment:**

### **Docker Health Check (Local Development):**

The current `docker-compose.yml` includes a health check for local development:

```yaml
healthcheck:
  test: ["CMD", "wget", "-qO-", "http://localhost:5678/healthz"]
  interval: 30s
  timeout: 10s
  retries: 3
  start_period: 40s
```

**Purpose:**
- ✅ **Container Status Monitoring** - Docker Desktop shows container health
- ✅ **Deployment Validation** - Ensures n8n is fully ready before marking healthy
- ✅ **Troubleshooting** - Helps identify when containers are having issues

**Note:** This health check is **not available by default** in the n8n container - we implemented it for local development.

### **Kubernetes Deployment Considerations:**

**Important:** Docker health checks are **ignored by Kubernetes**. Kubernetes has its own superior health checking mechanisms:

#### **Kubernetes Health Check Probes:**

| **Probe Type** | **Purpose** | **Action** |
|----------------|-------------|------------|
| **Liveness Probe** | Determines if container is alive | Restart pod if failed |
| **Readiness Probe** | Determines if container is ready for traffic | Remove from service endpoints if failed |
| **Startup Probe** | Determines if container has finished startup | Delay other probes until startup completes |

#### **Recommended Kubernetes Configuration:**

```yaml
# In your K8s deployment YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: n8n
spec:
  template:
    spec:
      containers:
      - name: n8n
        image: your-registry/n8n-with-langfuse:latest
        ports:
        - containerPort: 5678
        
        # Health check probes for Kubernetes
        livenessProbe:
          httpGet:
            path: /healthz
            port: 5678
          initialDelaySeconds: 40
          periodSeconds: 30
          timeoutSeconds: 10
          failureThreshold: 3
        
        readinessProbe:
          httpGet:
            path: /healthz
            port: 5678
          initialDelaySeconds: 10
          periodSeconds: 5
          timeoutSeconds: 3
          failureThreshold: 3
        
        startupProbe:
          httpGet:
            path: /healthz
            port: 5678
          initialDelaySeconds: 10
          periodSeconds: 10
          timeoutSeconds: 3
          failureThreshold: 30
```

### **Deployment Recommendations:**

#### **For Local Development (Docker Compose):**
- ✅ **Keep the Docker health check** - useful for local monitoring
- ✅ **Use current configuration** - optimized for development

#### **For Kubernetes Production:**
- ❌ **Remove Docker health check** - serves no purpose in K8s
- ✅ **Add Kubernetes probes** - native health checking
- ✅ **Use n8n's built-in `/healthz` endpoint** - no additional configuration needed

#### **Health Endpoint Details:**
- **URL:** `http://localhost:5678/healthz`
- **Response:** `{"status":"ok"}`
- **Availability:** Built into n8n by default
- **No Configuration Required:** Works out of the box

### **Migration from Docker to Kubernetes:**

1. **Remove Docker health check** from `docker-compose.yml`
2. **Add Kubernetes probes** to your deployment YAML
3. **Test health checking** in your K8s environment
4. **Monitor pod health** via Kubernetes dashboard

---

## 📖 **References:**

- [n8n Configuration Documentation](https://docs.n8n.io/hosting/configuration/)
- [n8n Community Nodes](https://docs.n8n.io/integrations/community-nodes/)
- [Langfuse n8n Node](https://github.com/langfuse/n8n-nodes-langfuse)
- [Docker Multi-Stage Builds](https://docs.docker.com/develop/dev-best-practices/multistage-build/)
- [Kubernetes Health Check Probes](https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/)

## 🤝 **Contributing:**

To add more community nodes or improve the configuration:

1. Fork the repository
2. Add your community nodes to the Dockerfile
3. Update the README with your changes
4. Submit a pull request

---

**This solution provides a secure, controlled n8n deployment with pre-installed Langfuse node and flexible node access control, perfect for both local development and enterprise production environments.**