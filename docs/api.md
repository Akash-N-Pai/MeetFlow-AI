# API Documentation - AI Workflow Automation

This document provides detailed API documentation for all workflows and integrations in the AI Workflow Automation system.

## Overview

The system consists of three main workflows:
1. **Meeting Summarizer**: Processes meeting data and generates summaries
2. **Task Generator**: Creates actionable tasks from meeting summaries
3. **Calendar Sync**: Automatically syncs meeting data from Google Calendar

## Webhook Endpoints

### 1. Meeting Data Webhook

**Endpoint**: `POST /webhook/meeting-data`

**Description**: Receives meeting data and triggers the summarization workflow.

**Request Body**:
```json
{
  "title": "string",
  "description": "string",
  "participants": "string",
  "duration": "string",
  "date": "string (ISO 8601)",
  "location": "string (optional)",
  "organizer": "string (optional)"
}
```

**Example Request**:
```bash
curl -X POST http://localhost:5678/webhook/meeting-data \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Weekly Team Sync",
    "description": "Discuss project progress, blockers, and next steps",
    "participants": "john@example.com, jane@example.com",
    "duration": "60 minutes",
    "date": "2024-01-15T10:00:00Z",
    "location": "Conference Room A"
  }'
```

**Response**:
```json
{
  "success": true,
  "message": "Meeting summary created successfully",
  "summary_id": "notion-page-id",
  "timestamp": "2024-01-15T10:05:00Z"
}
```

### 2. Summary Trigger Webhook

**Endpoint**: `POST /webhook/summary-trigger`

**Description**: Triggers task generation from a meeting summary.

**Request Body**:
```json
{
  "summary_id": "string",
  "summary_content": "string"
}
```

**Example Request**:
```bash
curl -X POST http://localhost:5678/webhook/summary-trigger \
  -H "Content-Type: application/json" \
  -d '{
    "summary_id": "notion-page-id",
    "summary_content": "Meeting summary content here..."
  }'
```

**Response**:
```json
{
  "success": true,
  "message": "Tasks generated and created successfully",
  "tasks_created": 3,
  "summary_id": "notion-page-id",
  "timestamp": "2024-01-15T10:10:00Z"
}
```

## OpenAI Integration

### GPT-4 Summarization

**Model**: `gpt-4`

**System Prompt**:
```
You are an expert meeting summarizer. Create concise, actionable summaries of meeting content. Focus on key decisions, action items, and important points discussed.
```

**User Prompt Template**:
```
Please summarize the following meeting content:

{meeting_content}

Provide a structured summary with:
1. Key Points
2. Decisions Made
3. Action Items
4. Next Steps
```

**Parameters**:
- `max_tokens`: 2000
- `temperature`: 0.7
- `model`: gpt-4

### GPT-4 Task Generation

**Model**: `gpt-4`

**System Prompt**:
```
You are an expert task generator. Create actionable, specific tasks from meeting summaries. Always respond with valid JSON format.
```

**User Prompt Template**:
```
Based on the following meeting summary, generate actionable tasks:

{summary_content}

Please create tasks with:
- Clear, actionable descriptions
- Priority levels (High, Medium, Low)
- Estimated effort (1-5 hours)
- Assigned person (if mentioned)
- Due date (if specified)

Format as JSON array with fields: title, description, priority, effort, assignee, due_date
```

**Parameters**:
- `max_tokens`: 1500
- `temperature`: 0.5
- `model`: gpt-4

## Google Calendar Integration

### Event Retrieval

**API**: Google Calendar API v3

**Endpoint**: `GET /calendars/{calendarId}/events`

**Parameters**:
- `timeMin`: ISO 8601 timestamp (24 hours ago)
- `timeMax`: ISO 8601 timestamp (current time)
- `singleEvents`: true
- `orderBy`: startTime
- `maxResults`: 10

**Authentication**: OAuth2

**Event Filtering Logic**:
```javascript
const isMeeting = eventData.attendees && eventData.attendees.length > 0 ||
                 eventData.summary.toLowerCase().includes('meeting') ||
                 eventData.summary.toLowerCase().includes('call') ||
                 eventData.summary.toLowerCase().includes('sync');
```

### Event Data Structure

**Input Event**:
```json
{
  "id": "string",
  "summary": "string",
  "description": "string",
  "start": {
    "dateTime": "string (ISO 8601)"
  },
  "end": {
    "dateTime": "string (ISO 8601)"
  },
  "attendees": [
    {
      "email": "string",
      "responseStatus": "string"
    }
  ],
  "organizer": {
    "email": "string"
  },
  "location": "string",
  "status": "string"
}
```

**Processed Meeting Data**:
```json
{
  "id": "string",
  "title": "string",
  "description": "string",
  "start_time": "string (ISO 8601)",
  "end_time": "string (ISO 8601)",
  "attendees": ["string"],
  "organizer": "string",
  "location": "string",
  "status": "string",
  "created": "string (ISO 8601)",
  "updated": "string (ISO 8601)"
}
```

## Notion Integration

### Database Schema

#### Meeting Summaries Database

**Properties**:
- `Title` (Title): Meeting title
- `Summary` (Text): Generated summary content
- `Date` (Date): Meeting date
- `Type` (Select): "Meeting Summary"
- `Source` (Text): Source of the summary

#### Tasks Database

**Properties**:
- `Task Name` (Title): Task title
- `Description` (Text): Task description
- `Priority` (Select): High, Medium, Low
- `Status` (Select): Pending, In Progress, Completed
- `Effort` (Number): Estimated hours (1-5)
- `Assignee` (Text): Assigned person
- `Due Date` (Date): Task due date
- `Source` (Text): Source summary ID

### API Operations

**Create Page**:
```javascript
POST /v1/pages
{
  "parent": {
    "database_id": "database_id"
  },
  "properties": {
    // Database-specific properties
  }
}
```

**Authentication**: OAuth2

## Error Handling

### HTTP Status Codes

- `200`: Success
- `400`: Bad Request (invalid data)
- `401`: Unauthorized (invalid credentials)
- `429`: Rate Limited
- `500`: Internal Server Error

### Error Response Format

```json
{
  "error": {
    "code": "string",
    "message": "string",
    "details": "object (optional)"
  },
  "timestamp": "string (ISO 8601)"
}
```

### Retry Logic

**Configuration**:
- `max_retry_attempts`: 3
- `retry_delay_ms`: 1000
- `timeout_ms`: 30000

**Retry Conditions**:
- Network timeouts
- Rate limiting (429)
- Temporary server errors (5xx)

## Rate Limits

### OpenAI API
- **Free Tier**: 3 requests per minute
- **Paid Tier**: 3500 requests per minute
- **Model**: gpt-4

### Google Calendar API
- **Quota**: 1,000,000 requests per day
- **Per-user limit**: 1,000 requests per 100 seconds

### Notion API
- **Rate Limit**: 3 requests per second
- **Burst Limit**: 100 requests per minute

## Monitoring and Logging

### Log Levels
- `DEBUG`: Detailed debugging information
- `INFO`: General information about workflow execution
- `WARN`: Warning messages for potential issues
- `ERROR`: Error messages for failed operations

### Log Format
```json
{
  "timestamp": "string (ISO 8601)",
  "level": "string",
  "workflow": "string",
  "node": "string",
  "message": "string",
  "data": "object (optional)"
}
```

### Metrics to Monitor
- Workflow execution time
- API response times
- Error rates
- Token usage (OpenAI)
- Database operation success rates

## Security

### Authentication
- API keys stored in environment variables
- OAuth2 for Google Calendar and Notion
- Webhook signature verification (recommended)

### Data Privacy
- Meeting data processed in memory only
- No persistent storage of sensitive information
- API keys never logged

### Best Practices
- Rotate API keys regularly
- Monitor API usage for unusual activity
- Implement proper access controls
- Use HTTPS for all communications
