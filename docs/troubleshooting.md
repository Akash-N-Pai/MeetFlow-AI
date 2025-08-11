# Troubleshooting Guide - AI Workflow Automation

This guide provides solutions for common issues encountered when setting up and running the AI Workflow Automation system.

## Common Issues and Solutions

### 1. n8n Installation Issues

#### Issue: n8n fails to install
**Symptoms**: npm install -g n8n fails with errors

**Solutions**:
```bash
# Clear npm cache
npm cache clean --force

# Update npm to latest version
npm install -g npm@latest

# Install n8n with verbose logging
npm install -g n8n --verbose

# Alternative: Use yarn
yarn global add n8n
```

#### Issue: n8n won't start
**Symptoms**: n8n start command fails or hangs

**Solutions**:
```bash
# Check if port 5678 is already in use
lsof -i :5678

# Kill process using the port
sudo kill -9 <PID>

# Start n8n on different port
n8n start --port 5679

# Check n8n logs
n8n start --verbose
```

### 2. API Authentication Issues

#### Issue: OpenAI API Key Invalid
**Symptoms**: "Invalid API key" error in workflow execution

**Solutions**:
1. **Verify API Key**:
   ```bash
   curl -H "Authorization: Bearer YOUR_API_KEY" \
        https://api.openai.com/v1/models
   ```

2. **Check Environment Variables**:
   ```bash
   echo $OPENAI_API_KEY
   ```

3. **Update API Key in n8n**:
   - Go to n8n Settings > Credentials
   - Update OpenAI API key
   - Test the credential

#### Issue: Google Calendar OAuth2 Issues
**Symptoms**: "Invalid credentials" or OAuth2 flow fails

**Solutions**:
1. **Verify OAuth2 Setup**:
   - Check Google Cloud Console project
   - Ensure Calendar API is enabled
   - Verify redirect URIs include n8n URL

2. **Re-authenticate**:
   - Delete existing Google Calendar credentials in n8n
   - Create new OAuth2 credentials
   - Follow authentication flow again

3. **Check Scopes**:
   - Ensure `https://www.googleapis.com/auth/calendar.readonly` scope is included

#### Issue: Notion API Authentication Fails
**Symptoms**: "Unauthorized" error when accessing Notion

**Solutions**:
1. **Verify Integration Token**:
   ```bash
   curl -H "Authorization: Bearer YOUR_NOTION_TOKEN" \
        -H "Notion-Version: 2022-06-28" \
        https://api.notion.com/v1/users/me
   ```

2. **Check Database Permissions**:
   - Ensure database is shared with integration
   - Verify integration has read/write access

3. **Update Notion Version**:
   - Use latest Notion API version in headers

### 3. Workflow Execution Issues

#### Issue: Webhook Not Receiving Data
**Symptoms**: Workflow doesn't trigger when webhook is called

**Solutions**:
1. **Check Webhook URL**:
   ```bash
   # Test webhook endpoint
   curl -X POST http://localhost:5678/webhook/meeting-data \
        -H "Content-Type: application/json" \
        -d '{"test": "data"}'
   ```

2. **Verify Workflow is Active**:
   - Check workflow status in n8n
   - Ensure webhook node is enabled

3. **Check n8n Logs**:
   ```bash
   # View n8n logs
   tail -f ~/.n8n/logs/n8n.log
   ```

#### Issue: Workflow Fails at OpenAI Node
**Symptoms**: Error in GPT-4 summarization or task generation

**Solutions**:
1. **Check API Quota**:
   - Verify OpenAI account has sufficient credits
   - Check rate limits

2. **Validate Input Data**:
   - Ensure meeting data is properly formatted
   - Check for special characters or encoding issues

3. **Adjust Model Parameters**:
   - Reduce max_tokens if hitting limits
   - Increase temperature for more creative responses

#### Issue: Notion Database Operations Fail
**Symptoms**: Error creating pages in Notion

**Solutions**:
1. **Verify Database Schema**:
   - Check that required properties exist
   - Ensure property types match expected format

2. **Validate Page Data**:
   - Check for required fields
   - Ensure data format matches Notion requirements

3. **Handle Rate Limits**:
   - Implement retry logic
   - Add delays between requests

### 4. Performance Issues

#### Issue: Slow Workflow Execution
**Symptoms**: Workflows take too long to complete

**Solutions**:
1. **Optimize API Calls**:
   - Batch requests where possible
   - Implement caching for repeated data

2. **Check Network Latency**:
   ```bash
   # Test API response times
   curl -w "@curl-format.txt" -o /dev/null -s \
        https://api.openai.com/v1/models
   ```

3. **Monitor Resource Usage**:
   ```bash
   # Check system resources
   htop
   df -h
   free -h
   ```

#### Issue: High API Costs
**Symptoms**: Unexpected charges from OpenAI

**Solutions**:
1. **Monitor Token Usage**:
   - Track tokens per request
   - Set up usage alerts

2. **Optimize Prompts**:
   - Reduce prompt length
   - Use more efficient models when appropriate

3. **Implement Caching**:
   - Cache similar requests
   - Store summaries to avoid regeneration

### 5. Data Quality Issues

#### Issue: Poor Summary Quality
**Symptoms**: Generated summaries are inaccurate or incomplete

**Solutions**:
1. **Improve Prompts**:
   - Make prompts more specific
   - Add examples to guide the model

2. **Validate Input Data**:
   - Ensure meeting descriptions are detailed
   - Clean up formatting issues

3. **Adjust Model Parameters**:
   - Increase temperature for more creative summaries
   - Adjust max_tokens for appropriate length

#### Issue: Task Generation Issues
**Symptoms**: Generated tasks are not actionable or relevant

**Solutions**:
1. **Enhance Task Prompts**:
   - Add specific task format requirements
   - Include priority and effort guidelines

2. **Post-process Tasks**:
   - Implement validation logic
   - Filter out low-quality tasks

3. **Human Review**:
   - Add manual review step
   - Implement approval workflow

### 6. Integration Issues

#### Issue: Calendar Sync Not Working
**Symptoms**: No meetings detected from Google Calendar

**Solutions**:
1. **Check Calendar Permissions**:
   - Verify OAuth2 scopes include calendar access
   - Ensure calendar is accessible

2. **Validate Event Filtering**:
   - Check meeting detection logic
   - Verify event properties

3. **Test Calendar API**:
   ```bash
   curl -H "Authorization: Bearer $GOOGLE_TOKEN" \
        "https://www.googleapis.com/calendar/v3/calendars/primary/events"
   ```

#### Issue: Webhook Chain Breaking
**Symptoms**: Workflow chain stops at intermediate step

**Solutions**:
1. **Add Error Handling**:
   - Implement try-catch blocks
   - Add fallback logic

2. **Validate Data Flow**:
   - Check data format between nodes
   - Ensure required fields are present

3. **Add Logging**:
   - Log intermediate results
   - Monitor data transformation

### 7. Security Issues

#### Issue: API Keys Exposed
**Symptoms**: API keys visible in logs or error messages

**Solutions**:
1. **Secure Environment Variables**:
   ```bash
   # Use .env file (not committed to git)
   echo "OPENAI_API_KEY=your_key" >> .env
   ```

2. **Mask Sensitive Data**:
   - Configure n8n to mask sensitive fields
   - Use credential storage

3. **Rotate Keys Regularly**:
   - Set up key rotation schedule
   - Monitor for unauthorized usage

#### Issue: Unauthorized Access
**Symptoms**: Unauthorized users accessing workflows

**Solutions**:
1. **Enable Authentication**:
   ```bash
   # Set up basic auth
   export N8N_BASIC_AUTH_ACTIVE=true
   export N8N_BASIC_AUTH_USER=admin
   export N8N_BASIC_AUTH_PASSWORD=secure_password
   ```

2. **Restrict Network Access**:
   - Use firewall rules
   - Limit access to specific IPs

3. **Monitor Access Logs**:
   - Enable access logging
   - Set up alerts for suspicious activity

## Diagnostic Tools

### 1. Health Check Script

Create `scripts/health-check.sh`:
```bash
#!/bin/bash

echo "AI Workflow Automation Health Check"
echo "=================================="

# Check n8n status
echo "1. Checking n8n status..."
if curl -s http://localhost:5678 > /dev/null; then
    echo "✅ n8n is running"
else
    echo "❌ n8n is not accessible"
fi

# Check API connectivity
echo "2. Checking API connectivity..."
if curl -s -H "Authorization: Bearer $OPENAI_API_KEY" \
    https://api.openai.com/v1/models > /dev/null; then
    echo "✅ OpenAI API accessible"
else
    echo "❌ OpenAI API not accessible"
fi

# Check environment variables
echo "3. Checking environment variables..."
if [ -n "$OPENAI_API_KEY" ]; then
    echo "✅ OpenAI API key set"
else
    echo "❌ OpenAI API key not set"
fi

# Check workflow files
echo "4. Checking workflow files..."
if [ -d "workflows" ] && [ "$(ls -A workflows)" ]; then
    echo "✅ Workflow files present"
else
    echo "❌ No workflow files found"
fi

echo "Health check completed."
```

### 2. Log Analysis Script

Create `scripts/analyze-logs.sh`:
```bash
#!/bin/bash

echo "AI Workflow Log Analysis"
echo "======================="

# Analyze n8n logs
echo "1. Analyzing n8n logs..."
if [ -f ~/.n8n/logs/n8n.log ]; then
    echo "Recent errors:"
    tail -n 50 ~/.n8n/logs/n8n.log | grep -i error
    echo ""
    echo "Recent warnings:"
    tail -n 50 ~/.n8n/logs/n8n.log | grep -i warning
else
    echo "No n8n logs found"
fi

# Analyze application logs
echo "2. Analyzing application logs..."
if [ -f workflow.log ]; then
    echo "Recent errors:"
    tail -n 50 workflow.log | grep -i error
    echo ""
    echo "Recent warnings:"
    tail -n 50 workflow.log | grep -i warning
else
    echo "No application logs found"
fi
```

## Getting Help

### 1. Self-Service Resources

- **Documentation**: Check `docs/` directory
- **Examples**: Review `examples/` directory
- **Configuration**: Check `config/` directory

### 2. Community Support

- **n8n Community**: [n8n.io/community](https://n8n.io/community)
- **OpenAI Help**: [help.openai.com](https://help.openai.com)
- **Notion Developers**: [developers.notion.com](https://developers.notion.com)

### 3. Debugging Checklist

Before seeking help, ensure you have:

- [ ] Checked all logs for error messages
- [ ] Verified API credentials are correct
- [ ] Tested individual components
- [ ] Reviewed configuration files
- [ ] Checked network connectivity
- [ ] Validated input data format

### 4. Issue Reporting

When reporting issues, include:

1. **Error Messages**: Complete error text
2. **Environment**: OS, Node.js version, n8n version
3. **Steps to Reproduce**: Detailed reproduction steps
4. **Expected vs Actual**: What you expected vs what happened
5. **Logs**: Relevant log entries
6. **Configuration**: Relevant config files (without secrets)

This troubleshooting guide should help resolve most common issues. For persistent problems, consider checking the community forums or creating an issue in the repository.
