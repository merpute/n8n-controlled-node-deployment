# n8n Controlled Node Deployment

A secure, controlled n8n deployment with pre-installed community nodes using multi-stage Docker builds.

## 🎯 **What This Achieves:**

✅ **Pre-installed Community Nodes** - Langfuse node available immediately  
✅ **Fast Startup** - No runtime node installation delays  
✅ **Volume Mount Safe** - Nodes persist despite volume overrides  
✅ **Reproducible** - Same nodes available every deployment  
✅ **Enterprise Ready** - Immutable image approach for production deployment
✅ **Controlled Environment** - Community node installation disabled for security
✅ **Base Node Control** - Only specified base nodes available (executeCommand)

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
├── test-build.sh         # 🧪 Build validation tests (optional)
├── test-deployment.sh    # 🚀 Deployment verification tests (optional)
└── n8n-config.json       # 🔐 Your config (create from template)
```

### **File Requirements:**
- **Required:** `Dockerfile`, `docker-compose.yml`, `README.md`, `.gitignore`, `n8n-config.template.json`
- **User Created:** `n8n-config.json` (create from template with your encryption key)
- **Optional:** `test-build.sh`, `test-deployment.sh` (for automated testing)

### **Security Considerations:**
- **🔐 Encryption Key:** Generate a secure 32-character key for `n8n-config.json`
- **🚫 Never Commit:** `n8n-config.json` is in `.gitignore` to prevent accidental commits
- **📋 Template:** Use `n8n-config.template.json` as a starting point
- **💾 Data Protection:** Encryption key protects your n8n data and credentials (not node access control)

### **Why n8n-config.json is Recommended:**
- **💾 Data Persistence:** Contains encryption key for existing n8n data
- **🔐 Credential Protection:** Encrypts stored credentials
- **🔄 Account Continuity:** Preserves your existing n8n account and workflows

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

### **4. Test and Deploy:**
```bash
# Test the build (optional but recommended)
./test-build.sh

# Build the custom n8n image with pre-installed nodes
docker-compose build

# Start n8n with controlled node access
docker-compose up -d

# Verify deployment (optional but recommended)
./test-deployment.sh
```

### **5. Access n8n:**
- **URL:** `http://localhost:5678`
- **Authentication:** Use your existing n8n account or create a new one
- **Note:** Basic auth is not configured by default

### **6. Verify Installation:**
- ✅ Langfuse node should be available in the node list
- ✅ Community nodes will be available (not disabled by default)
- ✅ Your existing n8n data and workflows should be preserved

## 📋 **Current Configuration:**

### **Pre-installed Community Nodes:**
- ✅ `@langfuse/n8n-nodes-langfuse@0.2.3` - Langfuse Prompt Management

### **Default n8n Behavior:**
- ✅ All community nodes available for installation
- ✅ All base nodes available
- ✅ Standard n8n authentication (no basic auth configured)

### **Community Node Control:**
- ✅ **Community node installation disabled** - `N8N_COMMUNITY_PACKAGES_ENABLED=false`
- ✅ **Pre-installed nodes preserved** - Langfuse node remains available
- ✅ **Settings interface clean** - No community node management options

### **Base Node Control:**
- ✅ **Whitelist approach** - `NODES_INCLUDE=["n8n-nodes-base.executeCommand"]`
- ✅ **executeCommand node available** - Only specified base node loaded
- ✅ **Other base nodes excluded** - All other base nodes not available
- ✅ **Security focused** - Prevents access to potentially risky base nodes

### **What This Project Provides:**
- ✅ **Pre-installed Langfuse Node** - Available immediately without manual installation
- ✅ **Fast Startup** - No waiting for node installation
- ✅ **Volume Mount Safe** - Nodes persist despite volume overrides
- ✅ **Reproducible** - Same nodes available every deployment
- ✅ **Controlled Environment** - Community node installation disabled for security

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

### **Volume Management:**
- **Data Volume:** `n8n_data` for persistent workflow data
- **Config Mount:** `n8n-config.json` for data persistence (encryption key)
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

### **Control Community Node Installation:**

#### **Disable Community Node Installation (Current Setting):**
```yaml
environment:
  - N8N_COMMUNITY_PACKAGES_ENABLED=false
```
**Effect:** Prevents users from browsing/installing community nodes from NPM registry

#### **Enable Community Node Installation:**
```yaml
environment:
  - N8N_COMMUNITY_PACKAGES_ENABLED=true
```
**Effect:** Allows users to browse and install community nodes

#### **Additional Control Options:**
```yaml
environment:
  - N8N_UNVERIFIED_PACKAGES_ENABLED=false  # Disable unverified packages
  - N8N_VERIFIED_PACKAGES_ENABLED=false    # Disable verified packages
  - N8N_COMMUNITY_PACKAGES_PREVENT_LOADING=true  # Prevent loading installed nodes
```

**Note:** These variables only work when `N8N_COMMUNITY_PACKAGES_ENABLED=true`

### **Control Base Node Access:**

#### **Whitelist Specific Base Nodes (Phase 1 - Completed):**
```yaml
environment:
  - NODES_INCLUDE=["n8n-nodes-base.executeCommand","n8n-nodes-base.manualTrigger","n8n-nodes-base.schedule","n8n-nodes-base.webhook","n8n-nodes-base.httpRequest","n8n-nodes-base.set","n8n-nodes-base.if","n8n-nodes-base.merge","n8n-nodes-base.splitInBatches","n8n-nodes-base.wait","n8n-nodes-base.code","n8n-nodes-base.filter","n8n-nodes-base.switch","n8n-nodes-base.errorTrigger","n8n-nodes-base.start","n8n-nodes-base.respondToWebhook","n8n-nodes-base.trigger","n8n-nodes-base.cron"]
```
**Effect:** Only specified base nodes are loaded, all others are excluded

#### **Blacklist Specific Base Nodes (Phase 2 - Current):**
```yaml
environment:
  - NODES_EXCLUDE=["n8n-nodes-base.executeCommand","n8n-nodes-base.code","n8n-nodes-base.ssh"]
```
**Effect:** Specified base nodes are excluded, all others remain available

#### **Include Multiple Base Nodes:**
```yaml
environment:
  - NODES_INCLUDE=["n8n-nodes-base.executeCommand", "n8n-nodes-base.httpRequest", "n8n-nodes-base.set"]
```
**Effect:** Only the specified base nodes are available in n8n

#### **Include All Base Nodes (Default Behavior):**
```yaml
# Remove NODES_INCLUDE or set to empty array
environment:
  - NODES_INCLUDE=[]
```
**Effect:** All base nodes are available (standard n8n behavior)

**Note:** `NODES_INCLUDE` works independently of community node settings and provides fine-grained control over which base nodes are available.

### **Current Implementation Status:**

#### **Phase 1: Whitelist Approach (Completed) ✅**
- **Status:** Successfully implemented and tested
- **Method:** `NODES_INCLUDE` environment variable
- **Result:** Only specified base nodes available, all others excluded
- **Nodes Available:** 18 essential base nodes for core n8n functionality
- **Security:** High - prevents access to potentially risky base nodes

#### **Phase 2: Blacklist Approach (Current) 🔄**
- **Status:** Successfully implemented and tested
- **Method:** `NODES_EXCLUDE` environment variable
- **Result:** Specified base nodes excluded, all others remain available
- **Currently Excluded:** `executeCommand`, `code`, `ssh` (security-focused exclusions)
- **Security:** Targeted - excludes specific risky nodes while maintaining functionality

#### **Key Findings:**
- **`NODES_EXCLUDE` works at runtime level** - Files remain but nodes are not loaded
- **Both approaches are effective** for controlling base node access
- **No performance impact** observed with either method
- **n8n remains stable** with both whitelist and blacklist approaches

#### **Next Phase (Toggle Implementation):**
- **Goal:** Create user-friendly toggle between whitelist and blacklist approaches
- **Approach:** New branch for configuration management and better UX
- **Features:** Easy node list management, configuration validation, and deployment options

## 🧪 **Testing:**

### **Automated Testing:**
The project includes two test scripts for validation:

#### **Pre-Deployment Testing (`test-build.sh`):**
```bash
# Test Docker build and node installation
./test-build.sh
```
**Validates:**
- ✅ Dockerfile builds successfully
- ✅ Langfuse node installs in correct location
- ✅ Package.json contains correct dependency
- ✅ Node structure is complete

#### **Post-Deployment Testing (`test-deployment.sh`):**
```bash
# Test running container and n8n interface
./test-deployment.sh
```
**Validates:**
- ✅ Container starts and runs
- ✅ n8n web interface responds
- ✅ Langfuse node persists in running container
- ✅ Base node control works (whitelist or blacklist as configured)
- ✅ No critical errors in logs

### **Testing Workflow:**
```bash
# 1. Test build (before deployment)
./test-build.sh

# 2. Deploy if tests pass
docker-compose up -d

# 3. Verify deployment (after deployment)
./test-deployment.sh
```

**Benefits:**
- 🎯 **Early Detection:** Catch build issues before deployment
- ✅ **Confidence:** Know changes work before committing
- 📚 **Documentation:** Tests serve as usage examples
- 🤖 **Automation:** Can be integrated into CI/CD
- 🔧 **Troubleshooting:** Quick validation of fixes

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

### **Check Node Modules:**
```bash
docker exec n8n-custom ls -la /home/node/.n8n/nodes/node_modules/@langfuse/
```

### **Verify Base Node Control:**

#### **For Whitelist Approach (`NODES_INCLUDE`):**
```bash
# Check if executeCommand base node is available
docker exec n8n-custom ls -la /usr/local/lib/node_modules/n8n/node_modules/.pnpm/n8n-nodes-base*/node_modules/n8n-nodes-base/dist/nodes/ExecuteCommand

# Check if other base nodes are excluded (should not exist)
docker exec n8n-custom ls -la /usr/local/lib/node_modules/n8n/node_modules/.pnpm/n8n-nodes-base*/node_modules/n8n-nodes-base/dist/nodes/HttpRequest
docker exec n8n-custom ls -la /usr/local/lib/node_modules/n8n/node_modules/.pnpm/n8n-nodes-base*/node_modules/n8n-nodes-base/dist/nodes/Set
```

#### **For Blacklist Approach (`NODES_EXCLUDE`):**
```bash
# Check if excluded nodes are still in filesystem (they should be)
docker exec n8n-custom ls -la /usr/local/lib/node_modules/n8n/node_modules/.pnpm/n8n-nodes-base*/node_modules/n8n-nodes-base/dist/nodes/ExecuteCommand

# Check if other base nodes are available (they should be)
docker exec n8n-custom ls -la /usr/local/lib/node_modules/n8n/node_modules/.pnpm/n8n-nodes-base*/node_modules/n8n-nodes-base/dist/nodes/HttpRequest
docker exec n8n-custom ls -la /usr/local/lib/node_modules/n8n/node_modules/.pnpm/n8n-nodes-base*/node_modules/n8n-nodes-base/dist/nodes/Set
```

**Note:** `NODES_EXCLUDE` works at runtime level - files remain but nodes are not loaded by n8n

## 🚨 **Benefits:**

1. **Pre-installed Nodes:** Langfuse node available immediately without manual installation
2. **Fast Deployment:** No waiting for node installation during container startup
3. **Consistent Environment:** Same nodes available every time you deploy
4. **Volume Independent:** Nodes persist despite volume mount overrides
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

### **Community Node Control Success:**
- **Correct Variable:** `N8N_COMMUNITY_PACKAGES_ENABLED=false` from [official documentation](https://docs.n8n.io/hosting/configuration/environment-variables/nodes/)
- **Proper Configuration:** Environment variable in docker-compose.yml
- **Current n8n Version:** 1.103.2 supports this feature
- **Pre-installed Nodes Preserved:** Langfuse node remains available despite community installation being disabled

### **Base Node Control Success:**
- **Whitelist Approach:** `NODES_INCLUDE` successfully restricts to specified nodes only
- **Blacklist Approach:** `NODES_EXCLUDE` successfully excludes specified nodes while keeping others
- **Runtime Level Control:** Both approaches work at n8n runtime, not file system level
- **No Performance Impact:** Both methods maintain n8n stability and functionality
- **Security Focused:** Can exclude potentially risky nodes like `executeCommand`, `code`, `ssh`

## 🔄 **Troubleshooting:**

### **If Langfuse Node Not Appearing:**
1. Check build logs: `docker-compose logs n8n`
2. Verify node installation: `docker exec n8n-custom cat /home/node/.n8n/nodes/package.json`
3. Restart container: `docker-compose restart`

### **If Community Node Installation Not Disabled:**
1. Verify environment variable: `docker exec n8n-custom env | grep N8N_COMMUNITY_PACKAGES_ENABLED`
2. Check n8n version: `docker exec n8n-custom n8n --version`
3. Restart container: `docker-compose restart`
4. Clear browser cache and refresh n8n interface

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

**This solution provides a n8n deployment with pre-installed community nodes, perfect for both local development and enterprise production environments.**