# Multi-stage build to create custom n8n image with pre-installed nodes
FROM n8nio/n8n:latest as base

# Install the Langfuse community node in the base image
WORKDIR /home/node/.n8n
RUN mkdir -p nodes
RUN npm install --omit=dev --no-package-lock --no-save @langfuse/n8n-nodes-langfuse

# Ensure proper permissions
RUN chown -R node:node /home/node/.n8n

# Final stage - use the official n8n image and copy the nodes
FROM n8nio/n8n:latest

# Copy the pre-installed nodes from the base stage
COPY --from=base --chown=node:node /home/node/.n8n/nodes /home/node/.n8n/nodes

# Copy config file from build context (not mounted)
COPY --chown=node:node n8n-config.json /home/node/.n8n/config.json

# Set working directory
WORKDIR /home/node/.n8n
