@IsTest
private class TeamDashboardControllerTest {
    @IsTest
    static void testTeamDashboardAndPhaseHandoff() {
        Trainer__c liveTrainer = TestDataFactory.createResource('Kiran', 'Patel', 'Trainer');
        Trainer__c mentorTrainer = TestDataFactory.createResource('Sneha', 'Rao', 'Trainer & Mentor');
        Client__c client = TestDataFactory.createClient('Global Tech');

        insert new Trainer_Skill__c(
            Name = 'Apex & LWC',
            Trainer__c = liveTrainer.Id,
            Skill_Category__c = 'Salesforce',
            Proficiency__c = 'Expert',
            Years_of_Experience__c = 5,
            Certified__c = true
        );
        insert new Trainer_Certification__c(
            Name = 'Platform Developer I',
            Trainer__c = liveTrainer.Id,
            Certification_Provider__c = 'Salesforce',
            Issue_Date__c = Date.today().addYears(-1)
        );
        insert new Trainer_Availability__c(
            Trainer__c = liveTrainer.Id,
            Available_From__c = Date.today(),
            Available_To__c = Date.today().addDays(30),
            Availability_Percentage__c = 80,
            Status__c = 'Partially Available'
        );

        Training_Program__c prog = TestDataFactory.createProgram(
            liveTrainer.Id, client.Id, 'Agentforce Bootcamp', Date.today().addDays(-2), Date.today().addDays(28)
        );

        Program_Phase__c livePhase = new Program_Phase__c(
            Training_Program__c = prog.Id,
            Phase_Type__c = 'Live / In-Person Training',
            Sequence_Order__c = 1,
            Assigned_Trainer__c = liveTrainer.Id,
            Assignment_Status__c = 'Active',
            Start_Date__c = Date.today().addDays(-2),
            End_Date__c = Date.today().addDays(10)
        );
        Program_Phase__c mentorPhase = new Program_Phase__c(
            Training_Program__c = prog.Id,
            Phase_Type__c = 'Mentoring (Self-Paced)',
            Sequence_Order__c = 2,
            Assigned_Trainer__c = mentorTrainer.Id,
            Assignment_Status__c = 'Assigned',
            Start_Date__c = Date.today().addDays(11),
            End_Date__c = Date.today().addDays(20)
        );
        insert new List<Program_Phase__c>{ livePhase, mentorPhase };

        Program_Enrollment__c enr = new Program_Enrollment__c(
            Training_Program__c = prog.Id,
            Candidate_Name__c = 'Vikram Joshi',
            Candidate_Email__c = 'vikram@example.com',
            Enrollment_Status__c = 'Active',
            Mock_Test_1_Score__c = 75,
            Mock_Test_2_Score__c = 80,
            Mock_Test_3_Score__c = 85,
            Voucher_Issued__c = true,
            Voucher_Code__c = 'VCH-1001',
            Voucher_Issued_Date__c = Date.today()
        );
        insert enr;

        Test.startTest();
        TeamDashboardWrapper teamData = TeamDashboardController.getTeamDashboardData('All', 'All');
        List<Program_Enrollment__c> enrollments = TeamDashboardController.getProgramEnrollments(prog.Id);
        TeamDashboardController.updatePhaseAssignment(livePhase.Id, liveTrainer.Id, 'Relieved');
        Test.stopTest();

        System.assertEquals(2, teamData.resources.size(), 'Expected 2 active resources');
        System.assertEquals(1, teamData.programs.size(), 'Expected 1 program');
        System.assertEquals(1, enrollments.size(), 'Expected 1 candidate enrollment');

        Program_Phase__c updatedPhase = [
            SELECT Assignment_Status__c, Relieved_Date__c
            FROM Program_Phase__c
            WHERE Id = :livePhase.Id
        ];
        System.assertEquals('Relieved', updatedPhase.Assignment_Status__c);
        System.assertEquals(Date.today(), updatedPhase.Relieved_Date__c);
    }
}