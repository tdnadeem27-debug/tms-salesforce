public with sharing class CandidateCertificationTriggerHandler {
    public static void recalculateProgramCertifications(
        List<Candidate_Certificate__c> newList,
        List<Candidate_Certificate__c> oldList
    ) {
        Set<Id> enrollmentIds = new Set<Id>();
        if (newList != null) {
            for (Candidate_Certificate__c cc : newList) {
                if (cc.Program_Enrollment__c != null) {
                    enrollmentIds.add(cc.Program_Enrollment__c);
                }
            }
        }
        if (oldList != null) {
            for (Candidate_Certificate__c cc : oldList) {
                if (cc.Program_Enrollment__c != null) {
                    enrollmentIds.add(cc.Program_Enrollment__c);
                }
            }
        }
        if (enrollmentIds.isEmpty()) {
            return;
        }

        Set<Id> programIds = new Set<Id>();
        for (Program_Enrollment__c enr : [
            SELECT Id, Training_Program__c
            FROM Program_Enrollment__c
            WHERE Id IN :enrollmentIds
        ]) {
            if (enr.Training_Program__c != null) {
                programIds.add(enr.Training_Program__c);
            }
        }
        if (programIds.isEmpty()) {
            return;
        }

        Map<Id, Training_Program__c> programsToUpdate = new Map<Id, Training_Program__c>();
        for (Id progId : programIds) {
            programsToUpdate.put(progId, new Training_Program__c(
                Id = progId,
                PD1_Certified_Count__c = 0,
                BA_Certified_Count__c = 0,
                Agentforce_Certified_Count__c = 0
            ));
        }

        for (AggregateResult ar : [
            SELECT Program_Enrollment__r.Training_Program__c progId,
                   Certification_Type__c certType,
                   COUNT(Id) totalCount
            FROM Candidate_Certificate__c
            WHERE Program_Enrollment__r.Training_Program__c IN :programIds
              AND Certification_Status__c = 'Certified'
            GROUP BY Program_Enrollment__r.Training_Program__c, Certification_Type__c
        ]) {
            Id progId = (Id) ar.get('progId');
            String certType = (String) ar.get('certType');
            Integer cnt = (Integer) ar.get('totalCount');
            Training_Program__c prog = programsToUpdate.get(progId);
            if (prog == null) {
                continue;
            }
            if (certType == 'Platform Developer I (PD1)') {
                prog.PD1_Certified_Count__c = cnt;
            } else if (certType == 'Business Analyst (BA)') {
                prog.BA_Certified_Count__c = cnt;
            } else if (certType == 'Agentforce Specialist') {
                prog.Agentforce_Certified_Count__c = cnt;
            }
        }

        if (!programsToUpdate.isEmpty()) {
            Database.update(programsToUpdate.values(), AccessLevel.SYSTEM_MODE);
        }
    }
}