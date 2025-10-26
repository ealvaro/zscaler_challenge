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

_© 2025 Red Canary — Engineering Interview Homework Assignment_
