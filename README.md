# 🧠 Engineering Interview Homework Assignment (2025)

**Last Updated:** October 2025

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

## 🚀 Usage Examples

### Installation

```bash
# Install dependencies
bundle install

# Run all tests
bundle exec rspec
```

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
# Run all tests
bundle exec rspec

# Run specific test files
bundle exec rspec spec/process_activity_spec.rb
bundle exec rspec spec/file_activity_spec.rb
bundle exec rspec spec/network_activity_spec.rb
bundle exec rspec spec/edr_activity_generator_cli_spec.rb

# Run with verbose output
bundle exec rspec --format documentation
```

---

_© 2025 Red Canary — Engineering Interview Homework Assignment_
