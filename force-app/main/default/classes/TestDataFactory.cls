@IsTest
public class TestDataFactory {
    public static Trainer__c createResource(String firstName, String lastName, String resourceType) {
        Trainer__c t = new Trainer__c(
            First_Name__c = firstName,
            Last_Name__c = lastName,
            Email__c = firstName.toLowerCase() + '.' + lastName.toLowerCase() + '@example.com',
            Designation__c = 'Senior Technical Trainer',
            Resource_Type__c = resourceType,
            Department__c = 'Salesforce Practice',
            Experience_Years__c = 6.5,
            Employment_Status__c = 'Active',
            Manager__c = UserInfo.getUserId(),
            Location__c = 'Hyderabad'
        );
        insert t;
        return t;
    }

    public static Client__c createClient(String name) {
        Client__c c = new Client__c(
            Name = name,
            Status__c = 'Active',
            Location__c = 'Hyderabad'
        );
        insert c;
        return c;
    }

    public static Training_Program__c createProgram(Id trainerId, Id clientId, String name, Date startDate, Date endDate) {
        Training_Program__c p = new Training_Program__c(
            Name = name,
            Trainer__c = trainerId,
            Client__c = clientId,
            Program_Type__c = 'Corporate',
            Technology_Track__c = 'Salesforce Developer & Agentforce',
            Start_Date__c = startDate,
            End_Date__c = endDate,
            Delivery_Mode__c = 'Online',
            Passing_Score_Threshold__c = 65
        );
        insert p;
        return p;
    }
}