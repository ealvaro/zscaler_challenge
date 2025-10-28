# EDR Activity Generator - Quick Reference

## 🚀 Installation

```bash
bundle install
bundle exec rspec  # Verify installation (61 tests should pass)
```

## 📋 Supported OS

- ✅ macOS
- ✅ Linux
- ❌ Windows

## 🎯 Quick Commands

### Interactive Mode
```bash
bundle exec bin/edr_activity_generator --interactive
```

### Demo Mode
```bash
# Run demo process
bundle exec bin/edr_activity_generator --demo-process

# Full demo with all activities
./main.rb demo
```

### Process Activities
```bash
# Via CLI
bundle exec bin/edr_activity_generator --demo-process

# Via main.rb (custom commands)
./main.rb process /bin/echo "Hello, World!"
./main.rb process /bin/ls -la /tmp
./main.rb process /usr/bin/whoami
```

### File Activities
```bash
# Create
bundle exec bin/edr_activity_generator --create-file /tmp/test.txt
./main.rb file create /tmp/test.txt "Content here"

# Modify
bundle exec bin/edr_activity_generator --modify-file /tmp/test.txt
./main.rb file modify /tmp/test.txt "New content"

# Delete
bundle exec bin/edr_activity_generator --delete-file /tmp/test.txt
./main.rb file delete /tmp/test.txt
```

### Network Activities
```bash
# TCP connection
bundle exec bin/edr_activity_generator --network 127.0.0.1 8080
./main.rb network localhost 9999 "Test payload"
```

### View Summary
```bash
bundle exec bin/edr_activity_generator --summary
```

## 📊 Log File Location

All activities are logged to:
```
logs/activity_log.json
```

## 🔍 View Logs

```bash
# View raw log
cat logs/activity_log.json

# Pretty print
cat logs/activity_log.json | python -m json.tool

# Count by event type
cat logs/activity_log.json | grep -o '"type":"[^"]*"' | sort | uniq -c
```

## 🧪 Testing

```bash
# Run all tests
bundle exec rspec

# Run specific test suite
bundle exec rspec spec/process_activity_spec.rb
bundle exec rspec spec/file_activity_spec.rb
bundle exec rspec spec/network_activity_spec.rb

# Run integration tests
bundle exec rspec spec/integration/

# Verbose output
bundle exec rspec --format documentation
```

## 📝 Log Entry Structure

### Process Start Event
```json
{
  "type": "process_start",
  "timestamp": "2025-10-28T19:00:00Z",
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

### File Event
```json
{
  "type": "file_event",
  "timestamp": "2025-10-28T19:00:00Z",
  "username": "user",
  "hostname": "hostname",
  "process_name": "ruby",
  "process_id": 12346,
  "details": {
    "activity": "create",
    "full_path": "/tmp/test.txt",
    "username": "user",
    "process_id": 12346,
    "process_name": "ruby",
    "command_line": "bin/edr_activity_generator --create-file /tmp/test.txt"
  }
}
```

### Network Event
```json
{
  "type": "network_event",
  "timestamp": "2025-10-28T19:00:00Z",
  "username": "user",
  "hostname": "hostname",
  "process_name": "ruby",
  "process_id": 12347,
  "details": {
    "source_address": "127.0.0.1",
    "source_port": 54321,
    "destination_address": "127.0.0.1",
    "destination_port": 8080,
    "bytes_sent": 15,
    "protocol": "TCP",
    "payload_preview": "Test payload...",
    "username": "user",
    "process_id": 12347,
    "process_name": "ruby",
    "command_line": "bin/edr_activity_generator --network 127.0.0.1 8080"
  }
}
```

## 🛠️ Troubleshooting

### Permission Errors
If you encounter permission errors:
```bash
chmod +x bin/edr_activity_generator
chmod +x main.rb
```

### Bundle Install Issues
```bash
# Update bundler
gem install bundler

# Clean and reinstall
rm -rf vendor/bundle
bundle install
```

### Test Failures
```bash
# Clear logs and rerun
rm -f logs/activity_log.json
bundle exec rspec
```

## 📚 Help

```bash
# CLI help
bundle exec bin/edr_activity_generator --help

# main.rb help
./main.rb --help
```

---

**For full documentation, see [README.md](README.md)**
