# 🧠 EDR Activity Generator

**Last Updated:** October 2025

---

## 📖 Overview

The **EDR Activity Generator** is a Ruby-based testing framework designed to generate and log endpoint detection and response (EDR) activities. This tool simulates real-world system activities—such as process execution, file operations, and network connections—and maintains a detailed, machine-readable log of all actions for correlation with EDR agent telemetry.

### **What This Tool Does**

- **Generates Endpoint Activities**: Simulates process creation, file operations (create/modify/delete), and network connections
- **Comprehensive Logging**: Maintains JSON logs with complete metadata (timestamps, usernames, PIDs, command lines, etc.)
- **Multiple Interfaces**: Provides both CLI and interactive menu modes for flexibility
- **Testing Framework**: Includes 61 comprehensive tests (unit + integration) ensuring reliability
- **EDR Validation**: Helps validate that EDR agents correctly capture and report system activities

### **Supported Operating Systems**

✅ **macOS** (Primary)  
✅ **Linux** (Fully compatible)  
❌ Windows (Not supported in this implementation)

### **Key Features**

- 🚀 Process spawning with full command-line capture
- 📁 File operations with detailed activity tracking
- 🌐 TCP network connections with payload transmission
- 📊 JSON-formatted activity logs with ISO 8601 timestamps
- 🧪 Comprehensive test coverage (61 tests, 100% passing)
- 🔄 Log rotation support for large-scale testing
- 🛡️ Graceful error handling for edge cases

---

## 📋 Background

Red Canary processes telemetry from Endpoint Detection and Response (**EDR**) agents.  
This telemetry includes activity such as:

- Process creation  
- File creation, modification, and deletion  
- Registry key creation, modification, and deletion (Windows)  
- Registry value creation, modification, and deletion (Windows)

When an EDR agent is updated, there is a risk of regressions in the data it emits.  
Red Canary needs a reliable way to ensure that core telemetry is still properly emitted after updates.

---

## 🎯 Assignment

Your task is to **create a framework** that generates endpoint activity across at least **two of the three supported platforms**:

- Windows  
- macOS  
- Linux  

This framework will test an EDR agent by generating various system activities and ensuring it produces the correct telemetry.

---

## ⚙️ Requirements

Your program should trigger the following types of activity:

1. **Start a process**  
   - Given a path to an executable file and optional command-line arguments.  

2. **Create a file**  
   - Create a file of a specified type at a specified location.  

3. **Modify a file**  

4. **Delete a file**  

5. **Establish a network connection**  
   - Transmit data over a network connection.

---

## 🧾 Activity Logging

Your program should maintain a **machine-friendly log** (e.g. CSV, TSV, JSON, YAML) of all activity it triggers.  
This log allows Red Canary to correlate generated test data with actual telemetry observed by the EDR agent.

Each logged event should contain the following details:

### **Process Start**
- Timestamp of start time  
- Username that started the process  
- Process name  
- Process command line  
- Process ID  

### **File Creation / Modification / Deletion**
- Timestamp of activity  
- Full path to the file  
- Activity descriptor (e.g. create, modify, delete)  
- Username of the process owner  
- Process name  
- Process command line  
- Process ID  

### **Network Connection & Data Transmission**
- Timestamp of activity  
- Username that initiated the network activity  
- Destination address and port  
- Source address and port  
- Amount of data sent  
- Protocol of data sent  
- Process name  
- Process command line  
- Process ID  

---

## 💻 Implementation Notes

- You may use **any programming language** you choose, provided it supports **2 of the 3 target platforms** (Windows, macOS, Linux).  
- Red Canary can assist in setting up a test environment if you lack access to a platform.  
- Your code should be hosted on **GitHub** (or a similar platform) for review.

---

## 🧩 Deliverables

1. **Coding Project**
   - Implements the functionality described above.  

2. **Brief Documentation (1 page)**
   - Describes what you created and how it works.  

---

## 💬 Collaboration Guidelines

You are encouraged to:
- Ask questions.
- Brainstorm ideas with Red Canary engineers.

However, **all submitted code must be written by you**.

---

## 🚀 Quick Start

### Prerequisites

- **Ruby 3.3.0** or higher
- **Bundler** gem installed
- **macOS** or **Linux** operating system

### Installation

1. **Clone the repository** (or navigate to the project directory):
   ```bash
   cd zscaler_challenge
   ```

2. **Install dependencies**:
   ```bash
   bundle install
   ```

3. **Verify installation** by running the test suite:
   ```bash
   bundle exec rspec
   ```
   You should see: `61 examples, 0 failures`

4. **Make CLI executable** (optional):
   ```bash
   chmod +x bin/edr_activity_generator
   chmod +x main.rb
   ```

### Quick Demo

Run a complete demonstration of all features:

```bash
# Using the dedicated CLI
bundle exec bin/edr_activity_generator --demo-process

# Or using main.rb
./main.rb demo
```

This will generate sample activities and create a log file at `logs/activity_log.json`.

### Using `main.rb` CLI

The `main.rb` script provides a comprehensive command-line interface for all EDR activities:

#### Run Full Demo
```bash
./main.rb demo
```
This executes a complete demonstration including:
- File creation, modification, and deletion
- Process execution (echo, date)
- Network TCP connection
- All activities logged to `logs/activity_log.json`

#### Process Activity
```bash
# Launch a process
./main.rb process /bin/echo 'Hello, World!'
./main.rb process /bin/ls -la /tmp
./main.rb process /bin/date
```

#### File Activity
```bash
# Create a file
./main.rb file create /tmp/test.txt 'Hello, World!'

# Modify a file
./main.rb file modify /tmp/test.txt 'Updated content'

# Delete a file
./main.rb file delete /tmp/test.txt
```

#### Network Activity
```bash
# Send TCP data
./main.rb network 127.0.0.1 8080 'GET / HTTP/1.1'
./main.rb network localhost 9999 'Test payload'
```

#### Help
```bash
./main.rb --help
```

### Using `bin/edr_activity_generator` CLI

The dedicated CLI tool provides both interactive and command-line modes:

#### Interactive Mode
```bash
bundle exec bin/edr_activity_generator --interactive
```
Launches an interactive menu with options for:
1. Start a demo process
2. Create a test file
3. Modify a test file
4. Delete a test file
5. Establish a local TCP connection
6. Show activity summary
7. Exit

#### Command-Line Mode
```bash
# Start a demo process
bundle exec bin/edr_activity_generator --demo-process

# File operations
bundle exec bin/edr_activity_generator --create-file /tmp/test.txt
bundle exec bin/edr_activity_generator --modify-file /tmp/test.txt
bundle exec bin/edr_activity_generator --delete-file /tmp/test.txt

# Network connection
bundle exec bin/edr_activity_generator --network 127.0.0.1 8080

# View activity summary
bundle exec bin/edr_activity_generator --summary

# Help
bundle exec bin/edr_activity_generator --help
```

### Activity Log

All activities are logged to `logs/activity_log.json` in JSON format with complete metadata:

```json
{
  "type": "process_start",
  "timestamp": "2025-10-26T18:00:00Z",
  "username": "user",
  "hostname": "hostname",
  "process_name": "echo",
  "process_id": 12345,
  "details": {
    "executable": "/bin/echo",
    "arguments": ["Hello, World!"],
    "process_info": {
      "pid": 12345,
      "process_name": "echo",
      "command_line": "/bin/echo Hello, World!"
    }
  }
}
```

### Running Tests

```bash
# Run all tests (unit + integration)
bundle exec rspec

# Run specific test files
bundle exec rspec spec/process_activity_spec.rb
bundle exec rspec spec/file_activity_spec.rb
bundle exec rspec spec/network_activity_spec.rb
bundle exec rspec spec/edr_activity_generator_cli_spec.rb

# Run integration tests only
bundle exec rspec spec/integration/

# Run with verbose output
bundle exec rspec --format documentation
```

---

## 📚 Example Commands

### Basic Usage

```bash
# Run interactive menu
bundle exec bin/edr_activity_generator --interactive

# Show help
bundle exec bin/edr_activity_generator --help
```

### Process Activities

```bash
# Start a simple process
bundle exec bin/edr_activity_generator --demo-process

# Using main.rb for custom processes
./main.rb process /bin/ls -la /tmp
./main.rb process /bin/ps aux
./main.rb process /usr/bin/whoami
```

### File Activities

```bash
# Create a file
bundle exec bin/edr_activity_generator --create-file /tmp/test.txt

# Modify a file
bundle exec bin/edr_activity_generator --modify-file /tmp/test.txt

# Delete a file
bundle exec bin/edr_activity_generator --delete-file /tmp/test.txt

# Using main.rb with custom content
./main.rb file create /tmp/myfile.txt 'Custom content here'
./main.rb file modify /tmp/myfile.txt 'Updated content'
./main.rb file delete /tmp/myfile.txt
```

### Network Activities

```bash
# Connect to a local service
bundle exec bin/edr_activity_generator --network 127.0.0.1 8080

# Using main.rb with custom payload
./main.rb network localhost 9999 'Test payload data'
./main.rb network 127.0.0.1 8080 'GET / HTTP/1.1'
```

### View Activity Summary

```bash
# Display summary of all logged activities
bundle exec bin/edr_activity_generator --summary
```

### Viewing Logs

```bash
# View the activity log
cat logs/activity_log.json

# Pretty print JSON log
cat logs/activity_log.json | python -m json.tool

# Count events by type
cat logs/activity_log.json | grep -o '"type":"[^"]*"' | sort | uniq -c
```

---

## 🏗️ Architecture

### Project Structure

```
zscaler_challenge/
├── bin/
│   └── edr_activity_generator    # Main CLI executable
├── lib/
│   ├── activity_logger.rb        # JSON logging functionality
│   ├── edr_activity_generator.rb # Core generator & CLI classes
│   ├── file_activity.rb          # File operations
│   ├── network_activity.rb       # Network connections
│   └── process_activity.rb       # Process spawning
├── spec/
│   ├── integration/              # End-to-end tests
│   │   └── edr_activity_generator_spec.rb
│   ├── edr_activity_generator_spec.rb
│   ├── file_activity_spec.rb
│   ├── network_activity_spec.rb
│   ├── process_activity_spec.rb
│   └── spec_helper.rb
├── logs/
│   └── activity_log.json         # Generated activity logs
├── main.rb                       # Alternative CLI interface
├── Gemfile                       # Ruby dependencies
├── Rakefile                      # Rake tasks
└── README.md                     # This file
```

### Core Components

- **ActivityLogger**: Handles structured JSON logging with timestamps, usernames, and system metadata
- **ProcessActivity**: Spawns processes and captures execution details
- **FileActivity**: Performs file operations (create, modify, delete) with logging
- **NetworkActivity**: Establishes TCP connections and transmits data
- **CLI**: Command-line interface with interactive and flag-based modes

---

_© 2025 Red Canary — Engineering Interview Homework Assignment_
