global class BatchApex_REEDeadReminderEmail implements Database.Batchable<SObject>, Database.AllowsCallouts, Schedulable {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([
            SELECT Id, Deal__c
            FROM Deal_Aux__c
            WHERE Dead_Deal_Email_REE__c = TODAY 
            AND Dead_Deal_Process_Reminder__c = NULL
        ]);
    }

    global void execute(Database.BatchableContext BC, List<Deal_Aux__c> dealAuxList) {
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        List<Deal_Aux__c> dealAuxToUpdate = new List<Deal_Aux__c>();
        OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = 'polaris@kkr.com' LIMIT 1];
        Set<Id> dealIds = new Set<Id>();
        for (Deal_Aux__c dealAux : dealAuxList) {
            if (dealAux.Deal__c != null) {
                dealIds.add(dealAux.Deal__c);
            }
        }
        Map<Id, CT_PE__Project__c> projectMap = new Map<Id, CT_PE__Project__c>(
            [SELECT Id, Name FROM CT_PE__Project__c WHERE Id IN :dealIds]
        );
        Map<Id, List<String>> dealTeamEmails = new Map<Id, List<String>>();
        for (CT_PE__Project_Team_Member__c teamMember : [
            SELECT CT_PE__Project__c, CT_PE__Team_Member__r.Email, CT_PE__Team_Member__r.Title
            FROM CT_PE__Project_Team_Member__c 
            WHERE CT_PE__Project__c IN :dealIds
            AND (CT_PE__Team_Member__r.Title = 'Associate' OR CT_PE__Team_Member__r.Title = 'Analyst')
        ]) {
            if (teamMember.CT_PE__Team_Member__r.Email != null) {
                if (!dealTeamEmails.containsKey(teamMember.CT_PE__Project__c)) {
                    dealTeamEmails.put(teamMember.CT_PE__Project__c, new List<String>());
                }
                dealTeamEmails.get(teamMember.CT_PE__Project__c).add(teamMember.CT_PE__Team_Member__r.Email);
            }
        }
        String baseUrl = URL.getOrgDomainUrl().toExternalForm() + '/';
        for (Deal_Aux__c dealAux : dealAuxList) {
            if (dealTeamEmails.containsKey(dealAux.Deal__c) && projectMap.containsKey(dealAux.Deal__c)) {
                List<String> recipients = dealTeamEmails.get(dealAux.Deal__c);
                String projectName = projectMap.get(dealAux.Deal__c).Name;                
                String dealLink = baseUrl + dealAux.Deal__c;
                String htmlBody = '<html><body>'
                    + '<div style="font-size:11pt; font-family:Aptos, Arial, sans-serif;">'
                    + 'This is a reminder that <b>' + projectName + '</b> requires details about the winning bids.<br><br>'
                    + 'Please use the link below to navigate to the Polaris record, and update the Dead Deal banner by ' 
                    + 'selecting Mark Deal As Eliminated and fill in the appropriate information.<br><br>'
                    + '<a href="' + dealLink + '" style="font-size:11pt;">Link to Deal in Polaris</a><br><br>'
                    + 'Thank you,<br>'
                    + 'The Polaris Team'
                    + '</div></body></html>';
                
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(recipients);
                email.setSubject('Polaris: Dead Deal Detail Reminder - ' + projectName);
                email.setHtmlBody(htmlBody);
                if (!owea.isEmpty()) {
                    email.setOrgWideEmailAddressId(owea[0].Id);
                }

                System.debug('Sending email to: ' + recipients);
                System.debug('Email Subject: Polaris: Dead Deal Detail Reminder - ' + projectName);
                System.debug('Email Body: ' + htmlBody);

                emails.add(email);

                dealAux.Dead_Deal_Process_Reminder__c = Date.today();
                dealAuxToUpdate.add(dealAux);
            }
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }

        if (!dealAuxToUpdate.isEmpty()) {
            update dealAuxToUpdate;
            System.debug('Updated ' + dealAuxToUpdate.size() + ' Deal_Aux__c records');
        }
    }

    global void finish(Database.BatchableContext BC) {}

    global void execute(SchedulableContext SC) {
        BatchApex_REEDeadReminderEmail batch = new BatchApex_REEDeadReminderEmail();
        Database.executeBatch(batch, 200);
    }
}