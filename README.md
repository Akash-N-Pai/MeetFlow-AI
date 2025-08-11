# MeetFlow AI - AI Workflow Automation Using n8n and OpenAI

A comprehensive workflow automation system that leverages n8n and OpenAI GPT-4 to streamline team productivity through intelligent meeting summarization and task generation.

## 🚀 Features

- **Meeting Note Summarization**: Automatically summarize meeting notes using OpenAI GPT-4
- **Task Auto-Generation**: Generate actionable tasks from meeting content
- **Calendar Integration**: Sync with Google Calendar for meeting data
- **Notion Integration**: Store and organize tasks in Notion workspace
- **Webhook Triggers**: Real-time workflow activation
- **Error Handling**: Robust error handling and logging
- **Documentation**: Comprehensive setup and usage guides

## 🛠️ Tech Stack

- **n8n**: Workflow automation platform
- **OpenAI GPT-4**: AI-powered text processing
- **Google Calendar API**: Meeting data retrieval
- **Notion API**: Task management and storage
- **REST APIs**: Service integration
- **Webhooks**: Real-time triggers

## 📋 Prerequisites

- n8n instance (local or cloud)
- OpenAI API key
- Google Calendar API credentials
- Notion API integration token
- Node.js (for local development)

## 🚀 Quick Start

1. **Clone the repository**
   ```bash
   git clone https://github.com/Akash-N-Pai/MeetFlow-AI.git
   cd MeetFlow-AI
   ```

2. **Set up environment variables**
   ```bash
   cp .env.example .env
   # Edit .env with your API keys
   ```

3. **Import workflows to n8n**
   - Open your n8n instance
   - Import the workflow files from `workflows/`
   - Configure API credentials

4. **Test the workflows**
   - Follow the testing guide in `docs/testing.md`

## 📁 Project Structure

```
MeetFlow-AI/
├── workflows/           # n8n workflow exports
├── docs/               # Documentation
├── scripts/            # Utility scripts
├── config/             # Configuration files
├── examples/           # Example data and outputs
└── tests/              # Test files
```

## 🔧 Configuration

See `docs/configuration.md` for detailed setup instructions.

## 📖 Documentation

- [Setup Guide](docs/setup.md)
- [API Documentation](docs/api.md)
- [Testing Guide](docs/testing.md)
- [Troubleshooting](docs/troubleshooting.md)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

MIT License - see [LICENSE](LICENSE) for details.

## 🆘 Support

For support and questions, please open an issue in the repository.
