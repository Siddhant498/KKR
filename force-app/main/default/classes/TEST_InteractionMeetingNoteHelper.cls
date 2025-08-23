@isTest
public with sharing class TEST_InteractionMeetingNoteHelper {

    class xObjectNoteMock extends ExternalObjectQuery{
        final List<CT_PE_Activity_Note_c__x> externalRecords;
        xObjectNoteMock(List<CT_PE_Activity_Note_c__x> externalRecords){
            this.externalRecords = externalRecords;
        }

        protected override List<SObject> passThrough(List<SObject> records){
            super.passThrough(records);
            return externalRecords;
        }
    }

    @IsTest
    public static void testSearchForExternalRecords() {
        ExternalObjectQuery.setMock(new xObjectNoteMock(TestDataFactory.createInteractionMeetingNotes()));
        Test.startTest();
        List<CT_PE_Activity_Note_c__x> records = ExternalObjectQuery.records([SELECT Id, Author_Name_c__c, CT_PE_Author_Email_c__c,Note__c,CT_PE_Plaintext_c__c,CT_PE_Original_Email_Body_c__c,CT_PE_Activity_c__c,CT_PE_Activity_c__r.Id,CT_PE_Activity_c__r.Name__c,Created_By__c,CreatedDate__c,Last_Modified_By__c,LastModifiedDate__c FROM CT_PE_Activity_Note_c__x]);
        Assert.isNotNull(records);
        Assert.isNotNull(records[0].Id);
        Assert.areEqual(3,records.size());
        CT_PE_Activity_Note_c__x recordFound = InteractionMeetingNoteHelper.queryRecords(records[0].Id);
        Assert.isNotNull(recordFound);
    }
}