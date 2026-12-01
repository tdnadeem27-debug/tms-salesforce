@IsTest
private class CandidateCertificationTriggerTest {
    @IsTest
    static void testCertificationCountsRollup() {
        Trainer__c trainer = TestDataFactory.createResource('Dev', 'Kapoor', 'Trainer');
        Client__c client = TestDataFactory.createClient('FinServe');
        Training_Program__c prog = TestDataFactory.createProgram(
            trainer.Id, client.Id, 'Cert Cohort', Date.today().addDays(-30), Date.today()
        );

        Program_Enrollment__c enr = new Program_Enrollment__c(
            Training_Program__c = prog.Id,
            Candidate_Name__c = 'Neha Singh',
            Candidate_Email__c = 'neha@example.com',
            Enrollment_Status__c = 'Completed'
        );
        insert enr;

        List<Candidate_Certification__c> certs = new List<Candidate_Certification__c>{
            new Candidate_Certification__c(
                Program_Enrollment__c = enr.Id,
                Certification_Type__c = 'Platform Developer I (PD1)',
                Certification_Status__c = 'Certified',
                Certified_Date__c = Date.today()
            ),
            new Candidate_Certification__c(
                Program_Enrollment__c = enr.Id,
                Certification_Type__c = 'Business Analyst (BA)',
                Certification_Status__c = 'Certified',
                Certified_Date__c = Date.today()
            ),
            new Candidate_Certification__c(
                Program_Enrollment__c = enr.Id,
                Certification_Type__c = 'Agentforce Specialist',
                Certification_Status__c = 'Certified',
                Certified_Date__c = Date.today()
            )
        };

        Test.startTest();
        insert certs;
        Test.stopTest();

        Training_Program__c updatedProg = [
            SELECT PD1_Certified_Count__c, BA_Certified_Count__c, Agentforce_Certified_Count__c
            FROM Training_Program__c
            WHERE Id = :prog.Id
        ];
        System.assertEquals(1, updatedProg.PD1_Certified_Count__c);
        System.assertEquals(1, updatedProg.BA_Certified_Count__c);
        System.assertEquals(1, updatedProg.Agentforce_Certified_Count__c);
    }
}