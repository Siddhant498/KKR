/**
 * @UserStory    KS1-3554 - Bulk Add RM Coverage to Companies
 *               KS1-3543 - Bulk Delete RM Coverage for Companies  
 * @CreatedDate  17 March 2025 
 * @Author       Shital Chavan
 * @description  Apex controller for Insert, Update and Delete the Coverage Team Member.
                 Provides methods to Fetch, Insert, Update and Delete Coverag Team Member associated with a specific company.

    Without Sharing : This allows the Non-System Administrator users to delete the Coverage Team Member as SF have limitations on this.
 */

public without sharing class KCS_BulkCoverageController {
    
    /**
     * @description             To fetch account Team Members details and Accounts
     * @param inputs 
     * @return  `BulkCoverageOutputParameters`
     * @exception 
     */
    @AuraEnabled
    public static BulkCoverageOutputParameters fetchAccountTeamMembers(String inputs){
        BulkCoverageOutputParameters outputParams = new BulkCoverageOutputParameters();
        try {
            InputParameters params = (InputParameters) JSON.deserialize(inputs, InputParameters.class);
           
            List<AccountTeamMember> accountTeamMemberList = new List<AccountTeamMember>();
            if(String.isNotBlank(params.userId) && String.isNotBlank(params.userPrimaryRole)) {
                accountTeamMemberList = [SELECT Id, AccountId, TeamMemberRole, KCS_Secondary_Role__c, Account.Name, toLabel(Account.Territory__c), toLabel(Account.CPGC_Institution_Type__c),Account.Coverage_List__c,Account.Relationship_Manager__c , UserId, User.Name FROM AccountTeamMember WHERE UserId =:params.userId AND Account.RecordType.Name ='CKA' WITH SECURITY_ENFORCED ORDER By Account.Name];
                outputParams = filterAccountTeamMembers(accountTeamMemberList, params);
            }
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_BulkCoverageController', 'Apex Controller');
            throw new AuraHandledException(e.getMessage());
        }
        return outputParams;
    }

    /**
     * @description              Filters Account Team Members based on the user's primary role and secondary role
     * @param accTeamMemberList 
     * @param params 
     * @return  `BulkCoverageOutputParameters`
     */
    private static BulkCoverageOutputParameters filterAccountTeamMembers(List<AccountTeamMember> accTeamMemberList, InputParameters params) {
        
        List<AccountTeamMember> teamsWithPrimaryRole = new List<AccountTeamMember>();
        List<AccountTeamMember> teamsWithSecondaryRole = new List<AccountTeamMember>();
        List<AccountTeamMember> teamsWithPrimaryAndsecondaryRole = new List<AccountTeamMember>();
        List<AccountTeamMember> teamsWithoutPrimaryRole = new List<AccountTeamMember>();
        List<AccountTeamMember> teamsWithoutSecondaryRole = new List<AccountTeamMember>();
        List<AccountTeamMember> relatedAccTeamMemberList = new List<AccountTeamMember>();
        Map<Id, Account> accountMap;
        
        BulkCoverageOutputParameters outputParams = new BulkCoverageOutputParameters();
        Set<Id> accountIdSet = new Set<Id>();
    
        if(!accTeamMemberList.isEmpty()) {
            for(AccountTeamMember accTeam : accTeamMemberList) {
                accountIdSet.add(accTeam.AccountId);
                if(accTeam.TeamMemberRole == params.userPrimaryRole) {
                    teamsWithPrimaryRole.add(accTeam);
                   
                } if(accTeam.KCS_Secondary_Role__c == params.userPrimaryRole) {
                    teamsWithSecondaryRole.add(accTeam);
                } 

                if(params.userPrimaryRole == 'Generalist RM' && accTeam.TeamMemberRole != 'Generalist RM' && params.userPrimaryRole != null && accTeam.KCS_Secondary_Role__c == null && 
                    (accTeam.TeamMemberRole == 'Credit RM' || accTeam.TeamMemberRole == 'Real Estate RM' || accTeam.TeamMemberRole == 'Additional Coverage') ){
                    teamsWithoutPrimaryRole.add(accTeam);
                } else if(params.userPrimaryRole == 'Credit RM' && accTeam.TeamMemberRole != 'Credit RM' && accTeam.TeamMemberRole != 'Real Estate RM' && params.userPrimaryRole != null && accTeam.KCS_Secondary_Role__c == null && accTeam.TeamMemberRole == 'Additional Coverage'){
                    teamsWithoutPrimaryRole.add(accTeam);
                } else if(params.userPrimaryRole == 'Real Estate RM' && accTeam.TeamMemberRole != 'Real Estate RM' && accTeam.TeamMemberRole != 'Real Estate RM' && params.userPrimaryRole != null && accTeam.KCS_Secondary_Role__c == null && accTeam.TeamMemberRole =='Additional Coverage'){
                    teamsWithoutPrimaryRole.add(accTeam);
                }

                if(params.userPrimaryRole == 'Credit RM' && accTeam.KCS_Secondary_Role__c != 'Credit RM' && params.userPrimaryRole != null && accTeam.KCS_Secondary_Role__c == null && (accTeam.TeamMemberRole == 'Generalist RM' || accTeam.TeamMemberRole == 'Real Estate RM')){
                    teamsWithoutSecondaryRole.add(accTeam);
                } else if(params.userPrimaryRole == 'Real Estate RM' && accTeam.KCS_Secondary_Role__c != 'Real Estate RM' && params.userPrimaryRole != null && accTeam.KCS_Secondary_Role__c == null && (accTeam.TeamMemberRole == 'Generalist RM' || accTeam.TeamMemberRole == 'Credit RM')){
                    teamsWithoutSecondaryRole.add(accTeam);
                } else if(params.userPrimaryRole == 'Additional Coverage' && accTeam.KCS_Secondary_Role__c != 'Additional Coverage' && params.userPrimaryRole != null && accTeam.KCS_Secondary_Role__c == null && 
                (accTeam.TeamMemberRole == 'Generalist RM' || accTeam.TeamMemberRole == 'Credit RM' || accTeam.TeamMemberRole == 'Real Estate RM')){
                    teamsWithoutSecondaryRole.add(accTeam);
                }

                if(accTeam.TeamMemberRole != null && accTeam.KCS_Secondary_Role__c != null ){
                    teamsWithPrimaryAndsecondaryRole.add(accTeam);   
                } 
            }
        }
        accountMap = new Map<Id, Account> ([SELECT Id, Name, toLabel(CPGC_Institution_Type__c), toLabel(Territory__c) FROM Account WHERE RecordType.Name = 'CKA' AND AssociatedEmployee_Shadow__c = null AND Id NOT IN : accountIdSet AND Territory__c != null AND Territory__c != '--' WITH SECURITY_ENFORCED]);
        
        outputParams.teamMembersWithPrimaryRole = teamsWithPrimaryRole;
        outputParams.teamMembersWithSecondaryRole = teamsWithSecondaryRole;
        outputParams.teamMembersWithPrimaryAndSecondaryRole = teamsWithPrimaryAndsecondaryRole;
        outputParams.teamMembersWithoutPrimaryRole = teamsWithoutPrimaryRole;
        outputParams.teamMembersWithoutSecondaryRole = teamsWithoutSecondaryRole;
        outputParams.accountsWithoutRM = new List<Account>(accountMap.values());
        return outputParams;
    }

    
    /**
     * @description                 To create RMs for the selected accounts
     * @param members 
     * @exception 
     */

    @AuraEnabled
    public static void createRMsForSelectedAccounts(List<AccountTeamMember> members) {
        try {
            string jsonString = JSON.serialize(members);
            KCS_BulkCoverageController.createAccountTeamMember(jsonString);
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_BulkCoverageController', 'Apex Controller');
            throw new AuraHandledException(e.getMessage());
        }   
    }
   
    /**
     * @description      To add the RMs to the selected accounts.  
     * @param jsonString 
     * @exception 
     */
    @future
    public static void createAccountTeamMember(string jsonString) {
        try {
           string rmUserName;
            List<AccountTeamMember> members = (List<AccountTeamMember>)JSON.deserialize(jsonString, List<AccountTeamMember>.class);
            user u  = [SELECT Id, Name FROM User where Id =: members[0].UserId WITH SECURITY_ENFORCED LIMIT 1];
            rmUserName = u.Name;
            set<String> ExistingAccTeamMembers = new set<String>();
                for(AccountTeamMember accTeam : members) {
                    if(accTeam.AccountId != null && accTeam.UserId != null){
                        ExistingAccTeamMembers.add(accTeam.AccountId + '-' + accTeam.UserId);
                    
                    }
                }
                Map<String, AccountTeamMember> existingAccountTeamMembersMap = new Map<String, AccountTeamMember>();
                for(AccountTeamMember ExiAccTeam : [SELECT Id, AccountId, UserId, User.Name FROM AccountTeamMember WHERE AccountId != null AND UserId != null AND Account.RecordType.Name = 'CKA' WITH SECURITY_ENFORCED]) {
                    string key = ExiAccTeam.AccountId + '-' + ExiAccTeam.UserId;
                    if(ExistingAccTeamMembers.contains(key)) {
                        existingAccountTeamMembersMap.put(key, ExiAccTeam);
                    }
                }
                list<AccountTeamMember> UpsertAccountTeamMembersList = new list<AccountTeamMember>();
                for(AccountTeamMember newAccTeam : members) {
                    string key = newAccTeam.AccountId + '-' + newAccTeam.UserId;
                    if(existingAccountTeamMembersMap.containsKey(key)) {
                        AccountTeamMember existing = existingAccountTeamMembersMap.get(key);
                        existing.TeamMemberRole = newAccTeam.TeamMemberRole;
                        existing.KCS_Secondary_Role__c = newAccTeam.KCS_Secondary_Role__c;
                        existing.KCS_Comments__c = 'Updated by bulk coverage update tool by user'+ ' "' + UserInfo.getName() + '"';
                        UpsertAccountTeamMembersList.add(existing);        
                    
                } else {
                    AccountTeamMember newATM = new AccountTeamMember();
                    newATM.AccountId = newAccTeam.AccountId;
                    newATM.UserId = newAccTeam.UserId;
                    newATM.TeamMemberRole = newAccTeam.TeamMemberRole;
                    newATM.KCS_Comments__c = 'Created by bulk coverage update tool by user'+ ' "' + UserInfo.getName() + '"';
                    UpsertAccountTeamMembersList.add(newATM);
                }
            }
           
            if(!UpsertAccountTeamMembersList.isEmpty() && Schema.sObjectType.AccountTeamMember.isCreateable()) {
                
                upsert UpsertAccountTeamMembersList;
               
            }
            sendEmail(rmUserName, UpsertAccountTeamMembersList.size(), 'Add');
        }catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_BulkCoverageController', 'Apex Controller');
            throw new AuraHandledException(e.getMessage());
        }
    }
    /**
     * @description      Fetches Accounts associated with a specific user(AccountTeamMember)
     * @param rmUserId 
     * @param territory 
     * @param companyId 
     * @param institutionType 
     * @return  `List<AccountTeamMember>`
     * @exception 
     */
    @AuraEnabled
    public static List<AccountTeamMember> fetchAccountDetailsByRM(String rmUserId, String territory, String companyId, String institutionType){
        List<AccountTeamMember> filteredTeamList = new List<AccountTeamMember>();
        try {
            List<AccountTeamMember> accTeamMemList = [SELECT Id, AccountId, Account.Relationship_Manager__c, Account.Coverage_List__c, TeamMemberRole, KCS_Secondary_Role__c, toLabel(Account.Territory__c), Account.CPGC_Institution_Type__c, Account.Name, User.Name, UserId FROM AccountTeamMember WHERE UserId =:rmUserId WITH SECURITY_ENFORCED ORDER By Account.Name];
            if(String.isNotBlank(territory) || String.isNotBlank(companyId)) {
                for(AccountTeamMember accTeamMem : accTeamMemList) {
                    if(accTeamMem.Account.Territory__c == territory || accTeamMem.AccountId == companyId || accTeamMem.Account.CPGC_Institution_Type__c == institutionType) { // 
                        filteredTeamList.add(accTeamMem);
                    }
                }
            }
            if(filteredTeamList.isEmpty()) {
                filteredTeamList.addAll(accTeamMemList);
                filteredTeamList.sort();
            }
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_BulkCoverageController', 'Apex Controller');
            throw new AuraHandledException(e.getMessage());
        }
        return filteredTeamList;
    }

    /**
     * @description                 To remove the RMs from the selected accounts.
     * @param selectedAccountTeamMemIds 
     * @exception 
     */
    @AuraEnabled
    public static void removeRMsFromSelectedAccounts(List<String> selectedAccountTeamMemIds){
        try {
            if(selectedAccountTeamMemIds != null && !selectedAccountTeamMemIds.isEmpty()) {
                KCS_BulkCoverageController.removeAccountTeamMemberAndSendEmail(selectedAccountTeamMemIds);
            }
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_BulkCoverageController', 'Apex Controller');
            throw new AuraHandledException(e.getMessage());
        }
    }

    /**
     * @description      To remove the RMs from the selected accounts.  
     * @param selectedAccountTeamMemIds
     * @exception 
     */
    @future
    public static void removeAccountTeamMemberAndSendEmail(List<String> selectedAccountTeamMemIds) {
        try {
            String rmUserName;
            Integer teamMemberCount;
            
            List<AccountTeamMember> accTeamMemList = [SELECT Id, UserId, User.Name FROM AccountTeamMember WHERE ID IN : selectedAccountTeamMemIds WITH SECURITY_ENFORCED];
                
            if(accTeamMemList != null && !accTeamMemList.isEmpty() && Schema.sObjectType.AccountTeamMember.isDeletable()) {
                teamMemberCount = accTeamMemList.size();
                rmUserName = accTeamMemList[0].User.Name;
                delete accTeamMemList;
            }
            sendEmail(rmUserName, teamMemberCount, 'Remove');
        } catch (Exception e) {
            KCSExceptionHandler.logException(e, 'KCS_BulkCoverageController', 'Apex Controller');
            throw new AuraHandledException(e.getMessage());
        }
    }

    /**
     * @description                 To send an email to the triggered user
     * @param accountTeamMemberName 
     * @param teamMemberCount 
     */
    private static void sendEmail(String accountTeamMemberName, Integer teamMemberCount, string operationType) {
        
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(new List<String>{String.valueOf(userInfo.getUserEmail())});
        string subject = '';
        string body = '';
        if(operationType == 'Add') {
            subject = 'Add Account Team Member';
            body = '<p>' + accountTeamMemberName + ' has been Added to '+ teamMemberCount +' Coverage Teams.</p>';
            
        } else if(operationType == 'Remove') {
            subject = 'Removed Account Team Member';
            body = '<p>' + accountTeamMemberName + ' has been removed from '+ teamMemberCount +' selected accounts.</p>';
        }
        email.setSubject(subject);
        email.setHtmlBody(body);
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'salesforce@kkr.com'];
        if ( owea.size() > 0 ) {
            email.setOrgWideEmailAddressId(owea.get(0).Id);
        }
        email.setCcAddresses(new List<String>{'KCSSalesforce@KKR.com'});
        // Send the email
        try{
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] {email});  
        }
        catch(Exception ex){
            KCSExceptionHandler.logException(ex, 'KCS_BulkCoverageController', 'Apex Controller');
        }    
    }
    
    /**
     * @description wrapper class for output parameters
     */
    public class BulkCoverageOutputParameters {
        @AuraEnabled public List<AccountTeamMember> teamMembersWithPrimaryRole;
        @AuraEnabled public List<AccountTeamMember> teamMembersWithSecondaryRole;
        @AuraEnabled public List<AccountTeamMember> teamMembersWithPrimaryAndSecondaryRole;
        @AuraEnabled public List<AccountTeamMember> teamMembersWithoutPrimaryRole;
        @AuraEnabled public List<AccountTeamMember> teamMembersWithoutSecondaryRole;
        @AuraEnabled public List<Account> accountsWithoutRM;

        public BulkCoverageOutputParameters() { // NOPMD
        }
    }

    /**
     * @descrition Wrapper class
     */
    public class InputParameters { // NOPMD
        @AuraEnabled
        public string userId;
        @AuraEnabled
        public string userPrimaryRole;
        @AuraEnabled
        public string userSecondaryRole; // Not in the current scope
    }

}