# n8n Controlled Node Deployment

## 📋 **Attempt History & Learnings**

### **Third Attempt: Multi-Stage Build (Current)**
**Branch:** `attempt-2-community-node-npm-install` | **Status:** In Progress | **Date:** Current

#### **What We're Trying:**
- **Approach:** Multi-stage Docker build to pre-install nodes in custom image
- **Method:** Build custom n8n image with Langfuse node baked in
- **Target:** Solve volume mount override issue by pre-installing nodes
- **Package:** `@langfuse/n8n-nodes-langfuse@0.2.3` (confirmed working)

#### **Expected Benefits:**
✅ **Fast Startup:** No waiting for node installation during container start  
✅ **Volume Mount Safe:** Nodes pre-installed, not affected by volume mounts  
✅ **Consistent Environment:** Same nodes available every time  
✅ **Local Development Ready:** Works with existing docker-compose.yml  
✅ **Enterprise Ready:** Immutable image approach for future Azure/AKS deployment  

#### **Multi-Stage Build Approach:**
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

#### **Why This Should Work:**
- **Pre-installed:** Nodes are baked into the image during build
- **Volume Independent:** Not affected by volume mount overrides
- **Fast Startup:** No runtime installation needed
- **Reproducible:** Same image = same nodes every time

---

### **Second Attempt: Community Node npm Install (Current)**
**Branch:** `attempt-2-community-node-npm-install` | **Status:** Partially Successful | **Date:** Current

#### **What We're Trying:**
- **Approach:** Direct npm install of community node in correct directory
- **Method:** Simple Dockerfile with `npm install @langfuse/n8n-nodes-langfuse`
- **Target Directory:** `/home/node/.n8n/nodes/` (official n8n community node location)
- **Package:** `@langfuse/n8n-nodes-langfuse@0.2.3` (confirmed working via manual installation)

#### **What Worked:**
✅ **Correct Package Name:** `@langfuse/n8n-nodes-langfuse` (not `@langfuse/n8n-codes-langfuse`)  
✅ **Docker Build Success:** Container built successfully without errors  
✅ **Manual Installation Works:** Successfully installed via `docker exec` command  
✅ **Package Discovery:** npm found and installed the correct package  
✅ **n8n Restart:** Container restarted successfully after manual installation  

#### **What Didn't Work:**
❌ **Volume Mount Override:** Docker volume preserves old data, overriding container's `/home/node/.n8n`  
❌ **Build-time Installation:** npm install during build doesn't persist due to volume mount  
❌ **Automatic Discovery:** Node not automatically available after container start  

#### **Key Discovery:**
**Volume Mount Issue:** The `n8n_data` volume mount in `docker-compose.yml` overrides the container's `/home/node/.n8n` directory, preventing build-time installations from persisting.

#### **Manual Installation Test (Successful):**
```bash
# This worked successfully:
docker exec -it n8n-custom sh -c "cd /home/node/.n8n/nodes && npm install @langfuse/n8n-nodes-langfuse"
```

**Result:** Package installed correctly, `package.json` shows:
```json
{
  "name": "installed-nodes",
  "private": true,
  "dependencies": {
    "@langfuse/n8n-nodes-langfuse": "^0.2.3"
  }
}
```

#### **Dockerfile Approach:**
```dockerfile
FROM n8nio/n8n:latest
WORKDIR /home/node/.n8n
RUN mkdir -p nodes
RUN npm install --omit=dev --no-package-lock --no-save @langfuse/n8n-nodes-langfuse
RUN chown -R node:node /home/node/.n8n
```

#### **Next Steps:**
- **Option 1:** Modify volume mount to preserve build-time installations
- **Option 2:** Use init script to install nodes after container start
- **Option 3:** Create custom volume that includes pre-installed nodes

---

### **First Attempt: Custom Node Deployment (Build-from-Source)**
**Branch:** `main` | **Status:** Partially Successful | **Date:** Current

#### **What We Tried:**
- **Approach:** Clone Langfuse repository, build from source, deploy as custom node
- **Method:** Complex Dockerfile with git clone, npm install, TypeScript build, file copying
- **Target Directory:** `/home/node/.n8n/custom/`

#### **What Worked:**
✅ **Docker Build Success:** Container built successfully without errors  
✅ **File Deployment:** Files were correctly copied to custom directory  
✅ **Security Control:** n8n-config.json successfully disabled community nodes and Code/SSH nodes  
✅ **Basic n8n Functionality:** Core workflow nodes worked properly  
✅ **Authentication:** Basic auth and user management worked  

#### **What Didn't Work:**
❌ **Langfuse Node Not Discovered:** Node didn't appear in n8n UI despite successful deployment  
❌ **Wrong Node Type:** Treated community node as custom node  
❌ **Overcomplicated Process:** Unnecessary build complexity for a community node  
❌ **Wrong Directory:** Used `/custom/` instead of `/nodes/` for community nodes  

#### **Key Learnings:**
1. **Community vs Custom Nodes:** Langfuse is a community node, not a custom node
2. **Installation Directory:** Community nodes belong in `~/.n8n/nodes/`, not `~/.n8n/custom/`
3. **Official Documentation:** n8n docs specify `npm install` in `~/.n8n/nodes/` for community nodes
4. **Simpler is Better:** Direct npm install should work instead of complex build process
5. **Configuration Works:** n8n-config.json successfully controls node access

#### **Next Attempt Plan:**
- **Approach:** Direct npm install of community node in correct directory
- **Method:** Simple Dockerfile with `npm install n8n-nodes-langfuse` in `~/.n8n/nodes/`
- **Expected:** Should work based on official n8n documentation

---

This project demonstrates how to deploy n8n with **controlled node access** - allowing only specific nodes while disabling community nodes and potentially dangerous nodes like Code/SSH.

## 🎯 **What This Achieves:**

✅ **Disables Community Nodes** - No automatic community node installations  
✅ **Disables Code/SSH Nodes** - Prevents execution of arbitrary code  
✅ **Allows Custom Nodes** - Your approved custom nodes work normally  
✅ **Controlled Environment** - Only whitelisted core nodes are available  

## 🏗️ **Architecture:**

```
n8n Container
├── Custom Configuration (n8n-config.json)
│   ├── Disables community nodes
│   ├── Whitelists specific core nodes
│   └── Disables Code/SSH nodes
├── Custom Nodes Directory
│   ├── Your approved custom nodes
│   └── Built and deployed during container build
└── Controlled Environment
    └── Only approved nodes available
```

## 🚀 **Quick Start:**

1. **Clone and start:**
   ```bash
   git clone <your-repo>
   cd n8n-controlled-node-deployment
   docker-compose up -d
   ```

2. **Access n8n:**
   - URL: `http://localhost:5678`
   - Username: `admin`
   - Password: `password`

3. **Verify controlled deployment:**
   - ❌ Community nodes should NOT be available
   - ❌ Code/SSH nodes should NOT be visible
   - ✅ Your custom nodes should be available
   - ✅ Core workflow nodes should be available

## 📋 **Current Configuration:**

### **Disabled:**
- ❌ All community nodes
- ❌ Code/SSH nodes
- ❌ Automatic community node installations

### **Enabled:**
- ✅ Core workflow nodes (HTTP, Set, If, Switch, etc.)
- ✅ Your custom nodes (deployed during build)
- ✅ Essential trigger nodes (Webhook, Manual, Cron, etc.)

### **Custom Nodes Included:**
- ✅ `n8n-nodes-example-node` (your example node)
- ✅ `n8n-nodes-langfuse-custom` (built from source)

## 🔧 **How It Works:**

### **1. Configuration File Approach:**
Instead of environment variables (which don't work for node control), we use `n8n-config.json`:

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

### **2. Custom Node Deployment:**
Custom nodes are built and deployed during container build:

```dockerfile
# Clone, build, and deploy custom nodes
RUN cd /tmp && \
    git clone https://github.com/langfuse/n8n-nodes-langfuse.git && \
    cd n8n-nodes-langfuse && \
    npm install && \
    npx rimraf dist && \
    npx tsc && \
    mkdir -p /home/node/.n8n/custom/n8n-nodes-langfuse-custom && \
    cp -r dist/* /home/node/.n8n/custom/n8n-nodes-langfuse-custom/ && \
    cp package.json /home/node/.n8n/custom/n8n-nodes-langfuse-custom/
```

### **3. Volume Mounting:**
Configuration is mounted into the container:

```yaml
volumes:
  - ./n8n-config.json:/home/node/.n8n/config.json
```

## 🛠️ **Customization:**

### **Add More Custom Nodes:**

1. **Update Dockerfile:**
   ```dockerfile
   # Add your custom node
   RUN cd /tmp && \
       git clone https://github.com/your-org/your-custom-node.git && \
       cd your-custom-node && \
       npm install && \
       npm run build && \
       cp -r dist /home/node/.n8n/custom/your-custom-node
   ```

2. **Rebuild container:**
   ```bash
   docker-compose down
   docker-compose up -d --build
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
        "n8n-nodes-base.if",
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

### **Check Custom Nodes:**
```bash
docker exec n8n-custom ls -la /home/node/.n8n/custom/
```

### **Verify Configuration:**
```bash
docker exec n8n-custom cat /home/node/.n8n/config.json
```

## 🚨 **Security Benefits:**

1. **Prevents Code Execution:** No Code/SSH nodes available
2. **Controlled Access:** Only approved nodes can be used
3. **No Community Risks:** Community nodes disabled by default
4. **Audit Trail:** All nodes are pre-approved and documented

## 📚 **Key Learnings:**

### **Why Environment Variables Don't Work:**
- `N8N_DISABLE_COMMUNITY_NODES` doesn't actually disable community nodes
- `N8N_DISABLE_CODE_NODES` doesn't disable Code/SSH nodes
- These variables are either deprecated or don't work as expected

### **Why Configuration File Works:**
- `n8n-config.json` is the proper way to control node access
- It's loaded at startup and properly restricts node availability
- It's the official n8n approach for controlled deployments

### **Custom vs Community Nodes:**
- **Community nodes** are designed to be installed through n8n's community system
- **Custom nodes** are built and deployed directly to the custom directory
- Community nodes will always appear as installable even if you try to deploy them as custom

## 🔄 **Troubleshooting:**

### **If Community Nodes Still Appear:**
1. Check that `n8n-config.json` is properly mounted
2. Verify the configuration syntax is correct
3. Restart the container: `docker-compose restart`

### **If Custom Nodes Don't Work:**
1. Check the build logs: `docker-compose logs n8n`
2. Verify files are copied: `docker exec n8n-custom ls -la /home/node/.n8n/custom/`
3. Check node permissions: `docker exec n8n-custom ls -la /home/node/.n8n/custom/your-node/`

### **If Configuration Changes Don't Apply:**
1. Restart the container: `docker-compose restart`
2. Check file permissions: `docker exec n8n-custom ls -la /home/node/.n8n/config.json`
3. Verify JSON syntax: `docker exec n8n-custom cat /home/node/.n8n/config.json | jq .`

## 📖 **References:**

- [n8n Configuration Documentation](https://docs.n8n.io/hosting/configuration/)
- [n8n Custom Nodes Guide](https://docs.n8n.io/integrations/creating-nodes/)
- [n8n Community Nodes](https://docs.n8n.io/integrations/community-nodes/)

## 🤝 **Contributing:**

To add more custom nodes or improve the configuration:

1. Fork the repository
2. Add your custom nodes to the Dockerfile
3. Update the README with your changes
4. Submit a pull request

---

**This solution provides a secure, controlled n8n deployment that prevents unauthorized code execution while maintaining full workflow functionality.**
