FROM n8nio/n8n:latest

# Switch to root to install build tools
USER root

# Install build tools
RUN npm install -g typescript rimraf

# Create the custom nodes directory
RUN mkdir -p /home/node/.n8n/custom

# Clone, build, and deploy Langfuse node
RUN cd /tmp && \
    git clone https://github.com/langfuse/n8n-nodes-langfuse.git && \
    cd n8n-nodes-langfuse && \
    npm install && \
    npx rimraf dist && \
    npx tsc && \
    mkdir -p /home/node/.n8n/custom/n8n-nodes-langfuse-custom && \
    cp -r dist/* /home/node/.n8n/custom/n8n-nodes-langfuse-custom/ && \
    cp package.json /home/node/.n8n/custom/n8n-nodes-langfuse-custom/

# Set proper permissions
RUN chown -R node:node /home/node/.n8n

# Switch back to node user
USER node

# Set working directory
WORKDIR /home/node/.n8n
