# Testing Guide - AI Workflow Automation

This guide provides comprehensive testing procedures for validating all workflows and integrations in the AI Workflow Automation system.

## Testing Overview

The testing strategy covers:
- **Unit Testing**: Individual workflow components
- **Integration Testing**: API interactions and data flow
- **End-to-End Testing**: Complete workflow execution
- **Performance Testing**: Load and stress testing
- **Error Handling**: Failure scenarios and recovery

## Prerequisites

Before running tests, ensure:
- n8n instance is running and accessible
- All API credentials are configured
- Test databases are set up in Notion
- Test calendar events are available

## Test Environment Setup

### 1. Test Data Preparation

Create test meeting data:
```json
{
  "test_meetings": [
    {
      "title": "Weekly Team Sync",
      "description": "Discuss project progress, blockers, and next steps. Review sprint goals and assign tasks.",
      "participants": "john@example.com, jane@example.com, bob@example.com",
      "duration": "60 minutes",
      "date": "2024-01-15T10:00:00Z",
      "location": "Conference Room A"
    },
    {
      "title": "Product Planning Meeting",
      "description": "Review Q1 roadmap, prioritize features, and discuss resource allocation.",
      "participants": "product@example.com, dev@example.com, design@example.com",
      "duration": "90 minutes",
      "date": "2024-01-16T14:00:00Z",
      "location": "Virtual Meeting"
    }
  ]
}
```

### 2. Test Notion Databases

Create test databases with the following structure:

**Meeting Summaries Database**:
- Title (Title)
- Summary (Text)
- Date (Date)
- Type (Select: "Meeting Summary")
- Source (Text)

**Tasks Database**:
- Task Name (Title)
- Description (Text)
- Priority (Select: "High", "Medium", "Low")
- Status (Select: "Pending", "In Progress", "Completed")
- Effort (Number)
- Assignee (Text)
- Due Date (Date)
- Source (Text)

## Unit Testing

### 1. Meeting Summarizer Workflow

**Test Case 1: Valid Meeting Data**
```bash
curl -X POST http://localhost:5678/webhook/meeting-data \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Test Meeting",
    "description": "This is a test meeting with detailed discussion points.",
    "participants": "test@example.com",
    "duration": "30 minutes",
    "date": "2024-01-15T10:00:00Z"
  }'
```

**Expected Result**:
- HTTP 200 response
- Summary created in Notion
- Response contains summary_id

**Test Case 2: Invalid Meeting Data**
```bash
curl -X POST http://localhost:5678/webhook/meeting-data \
  -H "Content-Type: application/json" \
  -d '{
    "title": "",
    "description": ""
  }'
```

**Expected Result**:
- HTTP 400 response
- Error message about missing required fields

### 2. Task Generator Workflow

**Test Case 1: Valid Summary Data**
```bash
curl -X POST http://localhost:5678/webhook/summary-trigger \
  -H "Content-Type: application/json" \
  -d '{
    "summary_id": "test-summary-id",
    "summary_content": "Meeting discussed project timeline, assigned tasks to team members, and set deadlines for next week."
  }'
```

**Expected Result**:
- HTTP 200 response
- Tasks created in Notion
- Response contains tasks_created count

**Test Case 2: Invalid Summary Data**
```bash
curl -X POST http://localhost:5678/webhook/summary-trigger \
  -H "Content-Type: application/json" \
  -d '{
    "summary_id": "",
    "summary_content": ""
  }'
```

**Expected Result**:
- HTTP 400 response
- Error message about missing required data

### 3. Calendar Sync Workflow

**Test Case 1: Manual Trigger**
- Manually trigger the calendar sync workflow
- Verify it fetches events from Google Calendar
- Check if meeting events are filtered correctly

**Expected Result**:
- Workflow executes successfully
- Meeting events are processed
- Webhook calls are made to meeting summarizer

## Integration Testing

### 1. End-to-End Workflow Test

**Test Scenario**: Complete workflow from calendar sync to task creation

1. **Setup**: Create test calendar events
2. **Execute**: Trigger calendar sync workflow
3. **Verify**: Check meeting summarizer execution
4. **Validate**: Confirm task generation
5. **Check**: Verify data in Notion databases

**Test Script**:
```bash
#!/bin/bash

echo "Starting end-to-end workflow test..."

# Step 1: Create test calendar event
echo "Creating test calendar event..."
# (Calendar API call to create test event)

# Step 2: Wait for calendar sync
echo "Waiting for calendar sync..."
sleep 60

# Step 3: Check meeting summarizer execution
echo "Checking meeting summarizer..."
curl -X POST http://localhost:5678/webhook/meeting-data \
  -H "Content-Type: application/json" \
  -d @test_meeting_data.json

# Step 4: Verify summary creation
echo "Verifying summary creation..."
# (Check Notion database for new summary)

# Step 5: Trigger task generation
echo "Triggering task generation..."
# (Extract summary content and trigger task generator)

# Step 6: Verify task creation
echo "Verifying task creation..."
# (Check Notion tasks database)

echo "End-to-end test completed."
```

### 2. API Integration Tests

**OpenAI API Test**:
```bash
curl -H "Authorization: Bearer $OPENAI_API_KEY" \
     -H "Content-Type: application/json" \
     -d '{
       "model": "gpt-4",
       "messages": [
         {"role": "system", "content": "You are a test assistant."},
         {"role": "user", "content": "Hello, this is a test."}
       ],
       "max_tokens": 50
     }' \
     https://api.openai.com/v1/chat/completions
```

**Google Calendar API Test**:
```bash
curl -H "Authorization: Bearer $GOOGLE_ACCESS_TOKEN" \
     "https://www.googleapis.com/calendar/v3/calendars/primary/events?timeMin=2024-01-01T00:00:00Z&maxResults=5"
```

**Notion API Test**:
```bash
curl -H "Authorization: Bearer $NOTION_API_KEY" \
     -H "Notion-Version: 2022-06-28" \
     "https://api.notion.com/v1/databases/$NOTION_DATABASE_ID"
```

## Performance Testing

### 1. Load Testing

**Test Scenario**: Multiple concurrent meeting submissions

```bash
#!/bin/bash

# Test with 10 concurrent requests
for i in {1..10}; do
  curl -X POST http://localhost:5678/webhook/meeting-data \
    -H "Content-Type: application/json" \
    -d "{
      \"title\": \"Load Test Meeting $i\",
      \"description\": \"This is load test meeting number $i\",
      \"participants\": \"test$i@example.com\",
      \"duration\": \"30 minutes\",
      \"date\": \"2024-01-15T10:00:00Z\"
    }" &
done

wait
echo "Load test completed."
```

**Expected Results**:
- All requests processed successfully
- Response times under 30 seconds
- No rate limiting errors

### 2. Stress Testing

**Test Scenario**: High volume of requests

```bash
#!/bin/bash

# Test with 100 requests over 5 minutes
for i in {1..100}; do
  curl -X POST http://localhost:5678/webhook/meeting-data \
    -H "Content-Type: application/json" \
    -d "{
      \"title\": \"Stress Test Meeting $i\",
      \"description\": \"This is stress test meeting number $i\",
      \"participants\": \"stress$i@example.com\",
      \"duration\": \"30 minutes\",
      \"date\": \"2024-01-15T10:00:00Z\"
    }"
  
  # Add delay to avoid overwhelming the system
  sleep 3
done
```

## Error Handling Testing

### 1. API Failure Scenarios

**Test Case 1: OpenAI API Unavailable**
- Temporarily disable OpenAI API access
- Submit meeting data
- Verify graceful error handling

**Test Case 2: Notion API Rate Limited**
- Exceed Notion API rate limits
- Verify retry logic implementation
- Check error logging

**Test Case 3: Invalid API Credentials**
- Use invalid API keys
- Verify authentication error handling
- Check error messages

### 2. Network Failure Scenarios

**Test Case 1: Network Timeout**
- Simulate network timeouts
- Verify retry mechanism
- Check timeout configuration

**Test Case 2: Intermittent Connectivity**
- Simulate intermittent network issues
- Verify workflow resilience
- Check data consistency

## Data Validation Testing

### 1. Input Validation

**Test Cases**:
- Empty required fields
- Invalid date formats
- Malformed JSON
- Oversized payloads
- SQL injection attempts
- XSS payloads

### 2. Output Validation

**Test Cases**:
- Summary content quality
- Task generation accuracy
- Data format consistency
- Database schema compliance

## Monitoring and Logging Tests

### 1. Log Generation

**Test Scenario**: Verify logging functionality

```bash
# Check log file creation
ls -la workflow.log

# Check log content
tail -f workflow.log

# Verify log format
grep -E "timestamp|level|workflow|node" workflow.log
```

### 2. Error Logging

**Test Scenario**: Verify error logging

```bash
# Trigger an error
curl -X POST http://localhost:5678/webhook/meeting-data \
  -H "Content-Type: application/json" \
  -d '{"invalid": "data"}'

# Check error logs
grep "ERROR" workflow.log
```

## Test Automation

### 1. Automated Test Suite

Create `tests/run_tests.sh`:
```bash
#!/bin/bash

echo "Running AI Workflow Automation Test Suite"
echo "=========================================="

# Run unit tests
echo "1. Running unit tests..."
./tests/unit_tests.sh

# Run integration tests
echo "2. Running integration tests..."
./tests/integration_tests.sh

# Run performance tests
echo "3. Running performance tests..."
./tests/performance_tests.sh

# Run error handling tests
echo "4. Running error handling tests..."
./tests/error_tests.sh

echo "Test suite completed."
```

### 2. Continuous Integration

**GitHub Actions Workflow**:
```yaml
name: Test AI Workflow Automation

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v2
    
    - name: Setup Node.js
      uses: actions/setup-node@v2
      with:
        node-version: '16'
    
    - name: Install dependencies
      run: npm install
    
    - name: Run tests
      run: ./tests/run_tests.sh
      env:
        OPENAI_API_KEY: ${{ secrets.OPENAI_API_KEY }}
        NOTION_API_KEY: ${{ secrets.NOTION_API_KEY }}
```

## Test Results Documentation

### 1. Test Report Template

```markdown
# Test Report - AI Workflow Automation

## Test Summary
- **Date**: 2024-01-15
- **Test Suite Version**: 1.0.0
- **Total Tests**: 25
- **Passed**: 23
- **Failed**: 2
- **Success Rate**: 92%

## Detailed Results

### Unit Tests
- Meeting Summarizer: ✅ PASS
- Task Generator: ✅ PASS
- Calendar Sync: ❌ FAIL

### Integration Tests
- End-to-End Workflow: ✅ PASS
- API Integrations: ✅ PASS

### Performance Tests
- Load Testing: ✅ PASS
- Stress Testing: ⚠️ WARNING

## Issues Found
1. Calendar sync timeout under high load
2. OpenAI rate limiting in stress tests

## Recommendations
1. Implement better rate limiting
2. Add more robust error handling
3. Optimize calendar sync performance
```

## Maintenance Testing

### 1. Regular Health Checks

**Daily Checks**:
- Verify all workflows are active
- Check API quota usage
- Monitor error rates
- Validate database connectivity

**Weekly Checks**:
- Run full test suite
- Review performance metrics
- Update test data
- Validate backup procedures

### 2. Regression Testing

**Before Deployments**:
- Run complete test suite
- Verify all integrations
- Check data consistency
- Validate error handling

This comprehensive testing guide ensures the AI Workflow Automation system is robust, reliable, and performs well under various conditions.
