# 🎓 Campus Placement System (Salesforce DX Project)

Welcome to the **Campus Placement System**, a Salesforce DX project designed to manage and streamline college recruitment drives, student details, company registration, and application processing.

This project is built using Salesforce Custom Objects, Apex (Triggers and Controllers), and Lightning Web Components (LWC).

---

## 🏗️ Architecture & Data Model

The system utilizes four core custom objects:

```mermaid
erDiagram
    COMPANY ||--o{ PLACEMENT_DRIVE : "hosts"
    STUDENT ||--o{ APPLICATION : "submits"
    PLACEMENT_DRIVE ||--o{ APPLICATION : "receives"

    COMPANY {
        String Name
        String Website__c
        String Industry__c
        Email HR_Email__c
        Number Total_Hires__c
    }
    STUDENT {
        String Name
        String Application_ID__c
        Phone Phone_Number__c
        Decimal CGPA__c
        String Course__c
        String Branch__c
        Url Resume_URL__c
        String Status__c
    }
    PLACEMENT_DRIVE {
        String Name
        Lookup Company__c
        String Role_Type__c
        Decimal Min_CGPA__c
        Date Drive_Date__c
        Date Deadline__c
        String Location__c
        Email HR_Support_Mail__c
    }
    APPLICATION {
        Lookup Student__c
        Lookup Placement_Drive__c
        String Status__c
        Phone Phone_Number__c
        Decimal CGPA__c
        String Course__c
        String Branch__c
        Url Resume_URL__c
    }
```

### 1. Company (`Company_c__c`)
Tracks companies participating in campus recruitment.
- **Key Fields**: Website, Industry, HR Email, Total Hires.

### 2. Student (`Student_c__c`)
Represents the student profiles eligible for placements.
- **Key Fields**: CGPA, Course, Branch, Resume URL, Application ID, Phone, Status.

### 3. Placement Drive (`Placement_Drive_c__c`)
Represents scheduled recruitment drives hosted by companies.
- **Key Fields**: Company Lookup, Role Type, Min CGPA criteria, Drive Date, Deadline, Location, HR Support Mail.

### 4. Application (`Application_c__c`)
Junction object connecting a Student to a Placement Drive.
- **Key Fields**: Student Lookup, Placement Drive Lookup, Status (`Applied`, `Shortlisted`, `Offered`, `Withdrawn`), and applicant contact/academic snapshots.

---

## ⚡ Business Logic & Backend (Apex)

### Trigger: `ApplicationTrigger` (on `Application_c__c`)
Automates application workflow when an applicant is successfully placed.
- **Functionality**: When an application's `Status__c` is updated to `'Offered'`, the trigger automatically updates all of that student's other active/pending applications to `'Withdrawn'`. This ensures students do not hold multiple concurrent offers, keeping opportunities open for others.

### Controller: [ApplicationController](file:///force-app/main/default/classes/ApplicationController.cls)
Serves data queries to the Lightning Web Components:
- `getApplications()`: Fetches all placement applications with details on students, drives, and companies.
- `searchStudents(searchTerm)`: Runs multi-layered SOQL queries to find student profiles by Name, Application ID, or associated Application records.

---

## 🖥️ Frontend: Lightning Web Components (LWC)

### Component: `applicationsList`
A dashboard and control panel for student applications:
- **📊 Dashboard**: Displays aggregate metrics (Total Applications, Offered/Placed, Shortlisted, Withdrawn) and a tabular overview of all applications.
- **🔍 HR Student Search**: Enables recruiters/admins to look up detailed student profiles, academic records, resume downloads, and their application history.
- **📝 Apply for Placement**: An integrated intake form utilizing `lightning-record-edit-form` to submit new applications and dynamically refresh the dashboard metrics.

---

## 🧪 Testing and Quality Assurance
Apex test class [ApplicationTriggerTest](file:///force-app/main/default/classes/ApplicationTriggerTest.cls) ensures high test coverage. It validates that when a student is marked as "Offered" on one application, their second pending application is successfully transitioned to "Withdrawn".

---

## 🚀 Deployment Instructions

To deploy this project to your Salesforce Org:

1. **Authorize your Org**:
   ```bash
   sf org login web -d
   ```
2. **Deploy Source**:
   ```bash
   sf project deploy start
   ```
3. **Run Tests**:
   ```bash
   sf apex run test -c -r human
   ```
