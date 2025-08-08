# n8n Controlled Node Deployment

A secure, controlled n8n deployment with pre-installed community nodes using multi-stage Docker builds.

## 🎯 **What This Achieves:**

✅ **Pre-installed Community Nodes** - Langfuse node available immediately  
✅ **Controlled Environment** - Only approved nodes accessible  
✅ **Fast Startup** - No runtime node installation delays  
✅ **Volume Mount Safe** - Nodes persist despite volume overrides  
✅ **Enterprise Ready** - Immutable image approach for production deployment  

## 🏗️ **Architecture:**

```
Custom n8n Image (Multi-Stage Build)
├── Base Stage: Install community nodes
│   ├── npm install @langfuse/n8n-nodes-langfuse
│   └── Proper permissions and structure
├── Final Stage: Copy nodes to clean image
│   ├── Official n8n image
│   └── Pre-installed nodes copied in
└── Runtime: Fast startup with nodes ready
    ├── Volume mounts for data persistence
    └── Configuration for controlled access
```

## 📁 **Project Structure:**

```
n8n-controlled-node-deployment/
├── README.md              # 📖 Documentation (required)
├── Dockerfile             # 🐳 Multi-stage build (required)
├── docker-compose.yml     # 🚀 Deployment config (required)
├── n8n-config.template.json # 🔒 Security template (required)
├── .gitignore            # 🚫 Git ignore patterns (required)
└── n8n-config.json       # 🔐 Your config (create from template)
```

### **File Requirements:**
- **Required:** `Dockerfile`, `docker-compose.yml`, `README.md`, `.gitignore`, `n8n-config.template.json`
- **User Created:** `n8n-config.json` (create from template with your encryption key)
- **Optional:** None (all environment variables are in docker-compose.yml)

### **Security Considerations:**
- **🔐 Encryption Key:** Generate a secure 32-character key for `n8n-config.json`
- **🚫 Never Commit:** `n8n-config.json` is in `.gitignore` to prevent accidental commits
- **📋 Template:** Use `n8n-config.template.json` as a starting point
- **🔒 Data Protection:** Encryption key protects your n8n data and credentials

### **Why n8n-config.json is Recommended:**
- **🔒 Security:** Disables Code/SSH nodes and controls community node access
- **💾 Data Persistence:** Contains encryption key for existing n8n data
- **🎯 Controlled Access:** Whitelists only approved core nodes
- **🛡️ Enterprise Compliance:** Provides audit trail of available nodes

**Note:** n8n will work without this file, but you'll lose security controls and may need to recreate your account data.

## 🚀 **Quick Start:**

### **Prerequisites:**
- Docker Desktop installed
- Docker Compose available
- Existing n8n data volume (optional)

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

### **4. Build and Start:**
```bash
# Build the custom n8n image with pre-installed nodes
docker-compose build

# Start n8n with controlled node access
docker-compose up -d
```

### **5. Access n8n:**
- **URL:** `http://localhost:5678`
- **Username:** `admin`
- **Password:** `password`

### **6. Verify Installation:**
- ✅ Langfuse node should be available in the node list
- ✅ Community nodes should be disabled (controlled access)
- ✅ Code/SSH nodes should be hidden (security)

## 📋 **Current Configuration:**

### **Pre-installed Community Nodes:**
- ✅ `@langfuse/n8n-nodes-langfuse@0.2.3` - Langfuse Prompt Management

### **Disabled for Security:**
- ❌ All community nodes (except pre-installed ones)
- ❌ Code/SSH nodes (prevents arbitrary code execution)
- ❌ Automatic community node installations

### **Enabled Core Nodes:**
- ✅ HTTP Request, Set, If, Switch, Merge, Split in Batches
- ✅ Wait, Schedule, Webhook, Manual Trigger, Cron
- ✅ All essential workflow and trigger nodes

## 🔧 **How It Works:**

### **Multi-Stage Docker Build:**
```dockerfile
# Stage 1: Install nodes in base image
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

### **Node Access Control:**
The `n8n-config.json` file controls which nodes are available:

```json
{
  "nodes": {
    "include": {
      "community": false,
      "core": ["n8n-nodes-base.httpRequest", "n8n-nodes-base.set", ...]
    }
  }
}
```

### **Volume Management:**
- **Data Volume:** `n8n_data` for persistent workflow data
- **Config Mount:** `n8n-config.json` for controlled node access
- **Node Installation:** Pre-installed in image, not affected by volumes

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
   docker-compose up -d
   ```

### **Modify Allowed Core Nodes:**

Edit `n8n-config.json` to include/exclude specific core nodes:

```json
{
  "nodes": {
    "include": {
      "community": false,
      "core": [
        "n8n-nodes-base.httpRequest",
        "n8n-nodes-base.set",
        // Add/remove nodes as needed
      ]
    }
  }
}
```

### **Enable Community Nodes (if needed):**

```json
{
  "nodes": {
    "include": {
      "community": true,  // Change to true
      "core": [...]
    }
  }
}
```

## 🔍 **Verification Commands:**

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

### **Check Node Modules:**
```bash
docker exec n8n-custom ls -la /home/node/.n8n/nodes/node_modules/@langfuse/
```

## 🚨 **Security Benefits:**

1. **Prevents Code Execution:** No Code/SSH nodes available
2. **Controlled Access:** Only pre-approved nodes can be used
3. **No Community Risks:** Community nodes disabled by default
4. **Audit Trail:** All nodes are pre-approved and documented
5. **Immutable Images:** Nodes baked into image, not runtime installed

## 📚 **Key Learnings:**

### **Why Multi-Stage Build Works:**
- **Pre-installed:** Nodes baked into image during build
- **Volume Independent:** Not affected by volume mount overrides
- **Fast Startup:** No runtime installation needed
- **Reproducible:** Same image = same nodes every time
- **Enterprise Ready:** Immutable image approach for production

### **Why Previous Approaches Failed:**
- **Volume Mount Override:** Docker volumes override build-time installations
- **Runtime Installation:** Slower startup and potential failures
- **Custom Node Approach:** Wrong method for community nodes

## 🔄 **Troubleshooting:**

### **If Langfuse Node Not Appearing:**
1. Check build logs: `docker-compose logs n8n`
2. Verify node installation: `docker exec n8n-custom cat /home/node/.n8n/nodes/package.json`
3. Restart container: `docker-compose restart`

### **If Community Nodes Still Appear:**
1. Check that `n8n-config.json` is properly mounted
2. Verify the configuration syntax is correct
3. Restart the container: `docker-compose restart`

### **If Configuration Changes Don't Apply:**
1. Restart the container: `docker-compose restart`
2. Check file permissions: `docker exec n8n-custom ls -la /home/node/.n8n/config.json`
3. Verify JSON syntax: `docker exec n8n-custom cat /home/node/.n8n/config.json | jq .`

## 🏢 **Enterprise Deployment:**

This approach is perfect for enterprise deployment because:

- **Immutable Images:** Nodes pre-installed, no runtime changes
- **Fast Scaling:** Quick container startup for horizontal scaling
- **Security Focused:** No runtime installations or arbitrary code execution
- **Audit Compliant:** All nodes documented and pre-approved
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

## 📖 **References:**

- [n8n Configuration Documentation](https://docs.n8n.io/hosting/configuration/)
- [n8n Community Nodes](https://docs.n8n.io/integrations/community-nodes/)
- [Langfuse n8n Node](https://github.com/langfuse/n8n-nodes-langfuse)
- [Docker Multi-Stage Builds](https://docs.docker.com/develop/dev-best-practices/multistage-build/)

## 🤝 **Contributing:**

To add more community nodes or improve the configuration:

1. Fork the repository
2. Add your community nodes to the Dockerfile
3. Update the README with your changes
4. Submit a pull request

---

**This solution provides a secure, controlled n8n deployment with pre-installed community nodes, perfect for both local development and enterprise production environments.**
