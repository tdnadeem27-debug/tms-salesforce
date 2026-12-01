trigger CandidateCertificationTrigger on Candidate_Certificate__c (
    after insert,
    after update,
    after delete,
    after undelete
) {
    if (Trigger.isAfter) {
        CandidateCertificationTriggerHandler.recalculateProgramCertifications(
            Trigger.new,
            Trigger.old
        );
    }
}