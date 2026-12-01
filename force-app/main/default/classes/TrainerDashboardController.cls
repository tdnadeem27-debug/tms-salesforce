public with sharing class TrainerDashboardController {
    @AuraEnabled(cacheable=true)
    public static TrainerDashboardWrapper getTrainerDashboardData(Id trainerId) {
        try {
            return TrainerDashboardService.buildTrainerDashboard(trainerId);
        } catch (Exception e) {
            throw new AuraHandledException('Error loading trainer dashboard: ' + e.getMessage());
        }
    }
}