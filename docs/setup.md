# Setup Guide - AI Workflow Automation

This guide will walk you through setting up the AI Workflow Automation system using n8n and OpenAI.

## Prerequisites

Before you begin, ensure you have the following:

- **n8n Instance**: Either local installation or cloud instance
- **OpenAI API Key**: Access to GPT-4 API
- **Google Calendar API**: OAuth2 credentials
- **Notion API**: Integration token and database access
- **Node.js**: Version 16 or higher (for local development)

## Step 1: Environment Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd ai-workflow-automation
   ```

2. **Configure environment variables**
   ```bash
   cp env.example .env
   ```

3. **Edit the `.env` file** with your API credentials:
   ```bash
   # OpenAI Configuration
   OPENAI_API_KEY=your_actual_openai_api_key
   
   # Google Calendar Configuration
   GOOGLE_CALENDAR_CLIENT_ID=your_google_client_id
   GOOGLE_CALENDAR_CLIENT_SECRET=your_google_client_secret
   
   # Notion Configuration
   NOTION_API_KEY=your_notion_api_key
   NOTION_DATABASE_ID=your_notion_database_id
   ```

## Step 2: n8n Installation

### Option A: Local Installation

1. **Install n8n globally**
   ```bash
   npm install -g n8n
   ```

2. **Start n8n**
   ```bash
   n8n start
   ```

3. **Access n8n interface**
   - Open browser and go to `http://localhost:5678`
   - Complete the initial setup

### Option B: Docker Installation

1. **Create docker-compose.yml**
   ```yaml
   version: '3.8'
   services:
     n8n:
       image: n8nio/n8n
       ports:
         - "5678:5678"
       environment:
         - N8N_BASIC_AUTH_ACTIVE=true
         - N8N_BASIC_AUTH_USER=admin
         - N8N_BASIC_AUTH_PASSWORD=your_password
       volumes:
         - n8n_data:/home/node/.n8n
   
   volumes:
     n8n_data:
   ```

2. **Start with Docker**
   ```bash
   docker-compose up -d
   ```

## Step 3: API Credentials Setup

### OpenAI API Setup

1. **Get OpenAI API Key**
   - Visit [OpenAI Platform](https://platform.openai.com/)
   - Create an account or sign in
   - Navigate to API Keys section
   - Create a new API key
   - Copy the key to your `.env` file

2. **Verify API Access**
   ```bash
   curl -H "Authorization: Bearer YOUR_API_KEY" \
        https://api.openai.com/v1/models
   ```

### Google Calendar API Setup

1. **Create Google Cloud Project**
   - Go to [Google Cloud Console](https://console.cloud.google.com/)
   - Create a new project or select existing one
   - Enable Google Calendar API

2. **Create OAuth2 Credentials**
   - Go to APIs & Services > Credentials
   - Click "Create Credentials" > "OAuth 2.0 Client IDs"
   - Configure OAuth consent screen
   - Add authorized redirect URIs for n8n

3. **Download Credentials**
   - Download the JSON credentials file
   - Store securely and reference in n8n

### Notion API Setup

1. **Create Notion Integration**
   - Go to [Notion Developers](https://developers.notion.com/)
   - Create a new integration
   - Copy the integration token

2. **Create Database**
   - Create a new page in Notion
   - Add a database with required properties:
     - Title (Title)
     - Summary (Text)
     - Date (Date)
     - Type (Select)
     - Priority (Select)
     - Status (Select)

3. **Share Database**
   - Share the database with your integration
   - Copy the database ID from the URL

## Step 4: Import Workflows

1. **Access n8n Interface**
   - Open your n8n instance
   - Navigate to Workflows section

2. **Import Workflows**
   - Click "Import from File"
   - Select the workflow files from `workflows/` directory:
     - `meeting-summarizer.json`
     - `task-generator.json`
     - `calendar-sync.json`

3. **Configure Credentials**
   - For each workflow, configure the required credentials:
     - OpenAI API Key
     - Google Calendar OAuth2
     - Notion OAuth2

## Step 5: Test the Setup

1. **Test Meeting Summarizer**
   ```bash
   curl -X POST http://localhost:5678/webhook/meeting-data \
        -H "Content-Type: application/json" \
        -d '{
          "title": "Test Meeting",
          "description": "This is a test meeting to verify the workflow",
          "participants": "test@example.com",
          "duration": "30 minutes",
          "date": "2024-01-15T10:00:00Z"
        }'
   ```

2. **Check Notion Database**
   - Verify that the summary was created in your Notion database

3. **Test Calendar Sync**
   - The calendar sync workflow runs automatically every 15 minutes
   - Check the execution logs in n8n

## Step 6: Monitoring and Maintenance

1. **Enable Logging**
   - Configure log levels in your `.env` file
   - Monitor workflow executions in n8n

2. **Set up Alerts**
   - Configure error notifications
   - Monitor API usage and costs

3. **Regular Maintenance**
   - Update API keys regularly
   - Monitor workflow performance
   - Review and optimize prompts

## Troubleshooting

### Common Issues

1. **Webhook Not Receiving Data**
   - Check n8n webhook URL
   - Verify network connectivity
   - Check firewall settings

2. **API Rate Limits**
   - Monitor OpenAI API usage
   - Implement retry logic
   - Consider upgrading API plan

3. **Authentication Errors**
   - Verify API keys are correct
   - Check OAuth2 token expiration
   - Re-authenticate if needed

### Getting Help

- Check the [Troubleshooting Guide](troubleshooting.md)
- Review [API Documentation](api.md)
- Open an issue in the repository

## Next Steps

After successful setup:

1. **Customize Workflows**: Modify prompts and logic for your specific needs
2. **Add Error Handling**: Implement robust error handling and retry logic
3. **Scale Up**: Add more workflows and integrations as needed
4. **Monitor Performance**: Track workflow efficiency and optimize

## Security Considerations

- Never commit API keys to version control
- Use environment variables for sensitive data
- Regularly rotate API keys
- Implement proper access controls
- Monitor API usage for unusual activity
