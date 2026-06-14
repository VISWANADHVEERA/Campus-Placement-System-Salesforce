public with sharing class ApplicationController {
    @AuraEnabled(cacheable=true)
    public static List<Application_c__c> getApplications() {
        return [
            SELECT Id, Name, Student__r.Name, Placement_Drive__r.Name, Placement_Drive__r.Company__r.Name, Status__c
            FROM Application_c__c
            ORDER BY CreatedDate DESC
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<Student_c__c> searchStudents(String searchTerm) {
        if (String.isBlank(searchTerm)) {
            return new List<Student_c__c>();
        }
        String searchPattern = '%' + searchTerm + '%';

        // Query 1: search by student name or Application ID directly on student record
        List<Student_c__c> byName = [
            SELECT Id, Name, Phone_Number__c, CGPA__c, Course__c, Branch__c, Resume_URL__c, Application_ID__c,
                   (SELECT Id, Name, Placement_Drive__r.Name, Status__c FROM Applications__r)
            FROM Student_c__c
            WHERE Name LIKE :searchPattern OR Application_ID__c LIKE :searchPattern
            LIMIT 50
        ];

        // Query 2: find students via related Application Name/ID
        Set<Id> studentIdsFromApps = new Set<Id>();
        for (Application_c__c app : [
            SELECT Student__c FROM Application_c__c WHERE Name LIKE :searchPattern LIMIT 50
        ]) {
            if (app.Student__c != null) {
                studentIdsFromApps.add(app.Student__c);
            }
        }

        // Merge: add any students found by app ID that aren't already in byName results
        if (!studentIdsFromApps.isEmpty()) {
            Set<Id> alreadyFound = new Set<Id>();
            for (Student_c__c s : byName) { alreadyFound.add(s.Id); }
            studentIdsFromApps.removeAll(alreadyFound);

            if (!studentIdsFromApps.isEmpty()) {
                byName.addAll([
                    SELECT Id, Name, Phone_Number__c, CGPA__c, Course__c, Branch__c, Resume_URL__c, Application_ID__c,
                           (SELECT Id, Name, Placement_Drive__r.Name, Status__c FROM Applications__r)
                    FROM Student_c__c
                    WHERE Id IN :studentIdsFromApps
                ]);
            }
        }

        return byName;
    }
}
