public with sharing class TeamDashboardController {
    @AuraEnabled(cacheable=true)
    public static TeamDashboardWrapper getTeamDashboardData(String resourceTypeFilter, String programStatusFilter) {
        try {
            return TeamDashboardService.buildTeamDashboard(resourceTypeFilter, programStatusFilter);
        } catch (Exception e) {
            throw new AuraHandledException('Error loading team dashboard: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Program_Enrollment__c> getProgramEnrollments(Id programId) {
        try {
            if (programId == null) {
                return new List<Program_Enrollment__c>();
            }
            return EnrollmentSelector.getEnrollmentsByProgramIds(new Set<Id>{ programId });
        } catch (Exception e) {
            throw new AuraHandledException('Error loading enrollments: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static void updatePhaseAssignment(Id phaseId, Id newTrainerId, String newStatus) {
        try {
            TeamDashboardService.updatePhaseTrainerAssignment(phaseId, newTrainerId, newStatus);
        } catch (Exception e) {
            throw new AuraHandledException('Error updating phase assignment: ' + e.getMessage());
        }
    }
}