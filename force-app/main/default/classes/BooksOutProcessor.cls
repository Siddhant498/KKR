public class BooksOutProcessor implements Queueable {
    private List<Books_Out__c> records;
    private Id bulkActionId;
    

    public BooksOutProcessor(List<Books_Out__c> records, Id bulkActionId) {
        this.records = records;
        this.bulkActionId = bulkActionId;
    }

    public void execute(QueueableContext context) {
        processBooksOutRecords();
    }

    public void processBooksOutRecords() {
        Integer batchSize = 100; // Set the desired batch size
        Integer totalRecordsSize = records.size();
        Integer batchCount = (totalRecordsSize + batchSize - 1) / batchSize;

        // Process each batch asynchronously
        for (Integer i = 0; i < batchCount; i++) {
            Integer start = i * batchSize;
            Integer batchEnd = Math.min((i + 1) * batchSize, totalRecordsSize);
            List<Books_Out__c> batch = new List<Books_Out__c>();

            for (Integer j = start; j < batchEnd; j++) {
                batch.add(records[j]);
            }

            // Convert the batch to JSON for serialization
            String batchJson = JSON.serialize(batch);

            // Enqueue a future method to insert the batch of records
            processBooksOutBatchAsync(batchJson, bulkActionId);
        }
    }

    @future
    public static void processBooksOutBatchAsync(String batchJson, Id bulkActionId) {
        List<Books_Out__c> batch = (List<Books_Out__c>) JSON.deserialize(batchJson, List<Books_Out__c>.class);

        // Use Database.insert to insert the batch of records
        Database.SaveResult[] saveResults = Database.insert(batch, false);

        // Process the saveResults array to handle any errors or retrieve additional information
        String errorMessage = '';
        List<String> bulkActionUploadItemIds = new List<String>(); // List to store Bulk_Action_Books_Out_Upload_Item__c field values
        List<Id> successfulInsertIds = new List<Id>();
        List<Bulk_Action_Books_Out_Upload_Item__c> updateBABOUI = new List<Bulk_Action_Books_Out_Upload_Item__c>();

        for (Integer i = 0; i < saveResults.size(); i++) {
            Database.SaveResult saveResult = saveResults[i];

            if (!saveResult.isSuccess()) {
                Books_Out__c failedRecord = batch[i];
                bulkActionUploadItemIds.add(failedRecord.Bulk_Action_Books_Out_Upload_Item__c); // Collecting Bulk_Action_Books_Out_Upload_Item__c field values for error records

                for (Database.Error error : saveResult.getErrors()) {
                    errorMessage += error.getMessage() + '\n';
                }
            } else {
                successfulInsertIds.add(saveResult.getId());
            }
        }

        if (!bulkActionUploadItemIds.isEmpty()) {
            updateBulkActionUploadItemError(bulkActionUploadItemIds, errorMessage);
        }

        if (!successfulInsertIds.isEmpty()) {
            List<Books_Out__c> uploadItemsToUpdate = [
                SELECT Id, Bulk_Action_Books_Out_Upload_Item__c
                FROM Books_Out__c
                WHERE Id IN :successfulInsertIds
            ];

            for (Books_Out__c uploadItem : uploadItemsToUpdate) {
                Bulk_Action_Books_Out_Upload_Item__c baboUI = new Bulk_Action_Books_Out_Upload_Item__c();
                baboUI.Books_Out_In__c = uploadItem.Id;
                baboUI.Id = uploadItem.Bulk_Action_Books_Out_Upload_Item__c;
                updateBABOUI.add(baboUI);
            }

            if (!updateBABOUI.isEmpty()) {
                Database.update(updateBABOUI);
            }
        }

        if (allRecordsInserted(bulkActionId)) {
            updateBulkActionStatus(bulkActionId);
        }
    }

    public static void updateBulkActionUploadItemError(List<String> bulkActionUploadItemIds, String errorMessage) {
        List<Bulk_Action_Books_Out_Upload_Item__c> uploadItemsToUpdate = [
            SELECT Id, Comment__c
            FROM Bulk_Action_Books_Out_Upload_Item__c
            WHERE Id IN :bulkActionUploadItemIds
        ];

        for (Bulk_Action_Books_Out_Upload_Item__c uploadItem : uploadItemsToUpdate) {
            uploadItem.Comment__c = errorMessage.substring(0, Math.min(errorMessage.length(), 255));
        }

        if (!uploadItemsToUpdate.isEmpty()) {
            update uploadItemsToUpdate;
        }
    }

    public static void updateBulkActionStatus(Id bulkActionId) {
    Bulk_Action__c bulkAction = new Bulk_Action__c(
        Id = bulkActionId,
        Status__c = 'Completed'
    );

    Database.SaveResult updateResult = Database.update(bulkAction, true); // Set allOrNone to true

    if (updateResult.isSuccess()) {
        /******************************************************************
         * To send email after bulk action job is completed.
         *****************************************************************/
        String orgURL = URL.getSalesforceBaseUrl().toExternalForm() + '/';
        List<Messaging.SingleEmailMessage> lstEmail = new List<Messaging.SingleEmailMessage>();
        OrgWideEmailAddress owea = [select id, Address, DisplayName from OrgWideEmailAddress where Address = 'transactionloaderadmin@kkr.com' limit 1];
        Bulk_Action__c ba = [SELECT Id, Platform__r.Check_In_Date__c, Platform__r.Name, Transaction_Type__c, Name, Fund__r.Launch_Date__c, Platform__c, Owner.Email, Owner.Name, OwnerId FROM Bulk_Action__c WHERE Id = :bulkActionId];
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        if (ba.Owner.Email != null || Test.isRunningTest()) {
            if(Test.isRunningTest())
            {
               mail.setToAddresses(new List<String> { 'test@test.com'});
            }  else{
                mail.setToAddresses(new List<String> { ba.Owner.Email });
            }
            
            mail.setSaveAsActivity(false);
            String emailBody = '<p>Dear ' + ba.Owner.Name + ',</p>' +
                '<p>We are delighted to inform you that your file has been successfully processed.</p>' +
                '<p>To view the detailed status and obtain further information, please click on the following link: <a href="' + orgURL + ba.Id + '" target="_blank">' + ba.Name + '</a></p><p>If you have any questions or require additional assistance, please feel free to contact our team at cpgcentralsupport@kkr.com.</p>' +
                '<p>Best regards,</p>' +
                '<p>KKR CPGC+</p>' +
                '<p><br></p>';
            mail.setHtmlBody(emailBody);
            mail.setOrgWideEmailAddressId(owea.id);
            mail.setSubject(ba.Name + '- ' + ba.Transaction_Type__c + ' upload process completed');
            lstEmail.add(mail);
            if (lstEmail.size() > 0)
                Messaging.SendEmail(lstEmail);
        }
    }
}


    private static Boolean allRecordsInserted(Id bulkActionId) {
        List<Bulk_Action_Books_Out_Upload_Item__c> uploadItems = [
            SELECT Id
            FROM Bulk_Action_Books_Out_Upload_Item__c
            WHERE Bulk_Action__c = :bulkActionId
                AND Books_Out_In__c = null
        ];

        return uploadItems.isEmpty();
    }
    
}