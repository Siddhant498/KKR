global with sharing class EmailService_Survey_Approval implements Messaging.InboundEmailHandler {
        global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
                if (email != null && String.isNotBlank(email.plainTextBody)) {
                        system.debug(email.plainTextBody);
                        List<String> lstEmailRows = email.plainTextBody.split('\n');
                        String sResponse = lstEmailRows.get(0).trim().toLowerCase();
                        system.debug(sResponse);
                        if (String.isNotBlank(sResponse) && email.plainTextBody.contains('[')) {
                                String dealId = email.plainTextBody.substringBetween('[', ']').trim();
                                if (String.isNotBlank(dealId)) {
                                        Set<String> setYesResponse = new Set<String>{'y','yes','approve','approved'};
                                        Set<String> setNoResponse = new Set<String>{'n','no','reject','rejected'};
                                        if (setYesResponse.contains(sResponse)) {
                                                update new CT_PE__Project__c(Id=dealId, Survey_Status__c='Approved');
                                        } else if (setNoResponse.contains(sResponse)) {
                                                update new CT_PE__Project__c(Id=dealId, Survey_Status__c='Rejected');
                                        }
                                }
                        }
                } else {
                        system.debug('Email is null');
                }

                Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
                return result;
        }
}