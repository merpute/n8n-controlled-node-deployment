FROM n8nio/n8n:latest

# Set working directory to n8n home
WORKDIR /home/node/.n8n

# Create the nodes directory for community nodes
RUN mkdir -p nodes

# Install the Langfuse community node
RUN npm install --omit=dev --no-package-lock --no-save @langfuse/n8n-nodes-langfuse

# Ensure proper permissions
RUN chown -R node:node /home/node/.n8n
