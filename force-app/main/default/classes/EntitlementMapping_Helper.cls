public without sharing class EntitlementMapping_Helper {
    public static final String ENTITLEMENT = 'Entitlements Grid';
    public static final String OWNER = 'Owner';
    public static final String DEAL_TEAM_MEMBER = 'Deal Team Member';
    public static final String LEGAL_COMPLIANCE = 'Legal / Compliance';
    public static final String GEOGRAPHIC = 'Geographic';
    public static final String BUSINESS = 'Business';
    public static final String COMMITTEE = 'Committee';
    public static final String REGION_ASIA = 'Asia';
    public static final String REGION_AMERICAS = 'Americas';
    public static final String REGION_EMEA = 'EMEA';

    public static Set<Id> userUpdatedRecords = new Set<Id>();
    private static Set<String> recursionCheck;
    private static UEM_Wrapper uemTree;
    private static Map<String, Entitlement_Group_Mapping__c> egmMap;
    private static Map<String, Team__c> teamMap;
    private static Map<String, KKR_Office__c> officeMap;
    private static Map<Id, Set<String>> groupExceptionMap;
    private static Map<String, Grouping__c> groupingMap;
    private static Map<String, List<Country__c>> countryMap;
    private static Map<String, Country__c> countryWithOfficeMap;
    private static Map<String, Set<String>> securityFlagMap;
    private static Id ctAdminId;

    public Id getCTAdminId() {
        if (ctAdminId == null)
            ctAdminId = [SELECT Id FROM user WHERE name = 'CT Admin' LIMIT 1].Id;
        return ctAdminId;
    }

    public List<CT_PE__Project__c> getDealListByIds(Set<Id> dealIds) {
        List<CT_PE__Project__c> dealList = [
            SELECT
                Id,
                Name,
                CT_PE__Status__c,
                Industry_Team__c,
                Primary_Office__c,
                BU__c,
                Re__c,
                HQ_Country__c,
                High_Security__c,
                Ultrasecure__c,
                Confi_Locked__c,
                Confidential_Deal__c
            FROM CT_PE__Project__c
            WHERE Id IN :dealIds
        ];
        return dealList;
    }

    private void setSecurityFlagMap() {
        securityFlagMap = new Map<String, Set<String>>();
        securityFlagMap.put('Normal', new Set<String>());
        securityFlagMap.get('Normal').add(ENTITLEMENT);
        securityFlagMap.get('Normal').add(DEAL_TEAM_MEMBER);
        securityFlagMap.get('Normal').add(LEGAL_COMPLIANCE);
        securityFlagMap.get('Normal').add(GEOGRAPHIC);
        securityFlagMap.get('Normal').add(BUSINESS);
        //securityFlagMap.get('Normal').add(COMMITTEE);

        securityFlagMap.put('High Security', new Set<String>());
        securityFlagMap.get('High Security').add(DEAL_TEAM_MEMBER);
        securityFlagMap.get('High Security').add(LEGAL_COMPLIANCE);
        //securityFlagMap.get('High Security').add(COMMITTEE);

        securityFlagMap.put('Confidential Deal', new Set<String>());
        securityFlagMap.get('Confidential Deal').add(DEAL_TEAM_MEMBER);
        securityFlagMap.get('Confidential Deal').add(LEGAL_COMPLIANCE);

        securityFlagMap.put('Confi-Locked', new Set<String>());
        securityFlagMap.get('Confi-Locked').add(OWNER);
        securityFlagMap.get('Confi-Locked').add(LEGAL_COMPLIANCE);

        securityFlagMap.put('Ultrasecure', new Set<String>());
        securityFlagMap.get('Ultrasecure').add(DEAL_TEAM_MEMBER);
        //securityFlagMap.get('Ultrasecure').add(COMMITTEE);
    }

    public Boolean hasAccess_SecurityFlag(String sharingType, CT_PE__Project__c deal) {
        if (securityFlagMap == null)
            setSecurityFlagMap();
        Boolean confiDeal = false;
        Boolean confiLocked = false;
        Boolean highSecurity = false;
        Boolean ultrasecure = false;
        if (deal != null) {
            confiDeal = deal.Confidential_Deal__c == true;
            confiLocked = deal.Confi_Locked__c == true;
            highSecurity = deal.High_Security__c == true;
            ultrasecure = deal.Ultrasecure__c == true;
        }

        if (!highSecurity && !confiLocked && !confiDeal) {
            System.debug('Access Level: Normal/Ultrasecure - ' + sharingType);
            /*if (ultrasecure && sharingType == COMMITTEE) {
                return true;
            }*/
            return securityFlagMap.get('Normal').contains(sharingType);
        } else {
            Boolean hasAccess = false;
            if (confiLocked && securityFlagMap.get('Confi-Locked').contains(sharingType)) {
                System.debug('Access Level: Confi-Locked - ' + sharingType);
                hasAccess = true;
            }
            if (highSecurity && securityFlagMap.get('High Security').contains(sharingType)) {
                System.debug('Access Level: High Security - ' + sharingType);
                hasAccess = true;
            }
            if (confiDeal && securityFlagMap.get('Confidential Deal').contains(sharingType)) {
                System.debug('Access Level: Confidential Deal - ' + sharingType);
                hasAccess = true;
            }
            return hasAccess;
        }
    }

    // Recursion Check
    public static Boolean triggerHasNotRun(String triggerKey) {
        if (recursionCheck == null)
            recursionCheck = new Set<String>();

        return recursionCheck.add(triggerKey);
    }

    // -----------------
    // Country Map
    // -----------------
    private void setCountryMap() {
        countryMap = new Map<String, List<Country__c>>();
        for (Country__c c : [
            SELECT Id, Name, Abbreviation__c, Office_Code__c
            FROM Country__c
            ORDER BY Name, Order__c NULLS LAST
        ]) {
            if (countryMap.get(c.Name) == null) {
                countryMap.put(c.Name, new List<Country__c>());
            }
            countryMap.get(c.Name).add(c);
        }
    }
    public Country__c getCountry(String countryName, Set<String> officeCodes) {
        if (countryMap == null)
            setCountryMap();
        if (countryMap.get(countryName) != null) {
            for (Country__c c : countryMap.get(countryName)) {
                if (officeCodes == null || c.Office_Code__c == null || officeCodes.contains(c.Office_Code__c)) {
                    return c;
                }
            }
        }
        return null;
    }

    // -----------------
    // Country Map w/ Office
    // -----------------
    /*private void setCountryMapWithOffice() {
        countryWithOfficeMap = new Map<String,Country__c>();
        for (Country__c c : [SELECT Id, Name, Office__c, Abbreviation__c FROM Country__c]) {
            countryWithOfficeMap.put(c.Name + '|' + c.Office__c, c);
        }
    }
    public Country__c getCountryWithOffice(String countryName, String office) {
        if (countryWithOfficeMap == null) setCountryMap();
        return countryWithOfficeMap.get(countryName + '|' + office);
    }*/

    // -----------------
    // Grouping Map
    // -----------------
    private void setGroupingMap() {
        // Key: String value of business
        // Value: Public Group Id of the corresponding Grouping
        groupingMap = new Map<String, Grouping__c>();
        for (Business__c b : [SELECT Id, Name, Grouping__c, Grouping__r.Public_Group_Id__c FROM Business__c]) {
            groupingMap.put(
                b.Name,
                new Grouping__c(Id = b.Grouping__c, Public_Group_Id__c = b.Grouping__r.Public_Group_Id__c)
            );
        }
        for (Country__c c : [
            SELECT Id, Name, Grouping__c, Grouping__r.Public_Group_Id__c
            FROM Country__c
            WHERE Grouping__c != NULL
        ]) {
            groupingMap.put(
                c.Name,
                new Grouping__c(Id = c.Grouping__c, Public_Group_Id__c = c.Grouping__r.Public_Group_Id__c)
            );
        }
        for (Grouping__c g : [SELECT Id, Name, Public_Group_Id__c FROM Grouping__c]) {
            groupingMap.put(g.Name, g);
        }
    }

    public Grouping__c getGrouping(String key) {
        if (groupingMap == null)
            setGroupingMap();
        return groupingMap.get(key);
    }

    // ---------------------------------------
    // Public Group Exception Map
    // ---------------------------------------
    public void setGroupExceptionMap() {
        groupExceptionMap = new Map<Id, Set<String>>();
        for (User_Public_Group_Exception__c upge : [
            SELECT Id, User__c, Public_Group_Name__c
            FROM User_Public_Group_Exception__c
            LIMIT 10000
        ]) {
            if (groupExceptionMap.get(upge.User__c) == null)
                groupExceptionMap.put(upge.User__c, new Set<String>());
            groupExceptionMap.get(upge.User__c).add(upge.Public_Group_Name__c);
        }
    }

    public void setGroupExceptionMap(List<User> userList) {
        groupExceptionMap = new Map<Id, Set<String>>();
        for (User_Public_Group_Exception__c upge : [
            SELECT Id, User__c, Public_Group_Name__c
            FROM User_Public_Group_Exception__c
            WHERE User__c IN :userList
        ]) {
            if (groupExceptionMap.get(upge.User__c) == null)
                groupExceptionMap.put(upge.User__c, new Set<String>());
            groupExceptionMap.get(upge.User__c).add(upge.Public_Group_Name__c);
        }
    }

    public Map<Id, Set<String>> getGroupExceptionMap() {
        if (groupExceptionMap == null)
            setGroupExceptionMap();
        return groupExceptionMap;
    }

    // -----------------
    // EGM Map
    // -----------------
    private void setEGMMap() {
        egmMap = new Map<String, Entitlement_Group_Mapping__c>();
        for (Entitlement_Group_Mapping__c egm : [
            SELECT Id, Name, Parent__c, Public_Group_Name__c, Public_Group_Id__c, Manually_Created__c
            FROM Entitlement_Group_Mapping__c
        ]) {
            egmMap.put(egm.Public_Group_Name__c, egm);
            //System.debug('egmMap Key: ' + egm.Public_Group_Name__c);
        }
    }

    public Entitlement_Group_Mapping__c getEGM(String egmName) {
        if (egmMap == null)
            setEGMMap();
        return egmMap.get(egmName);
    }

    // -----------------
    // Team Map
    // -----------------
    private void setTeamMap() {
        teamMap = new Map<String, Team__c>();
        for (Team__c t : [SELECT Id, Name, Industry_Team_Code__c, Is_PE__c, Team_Name__c FROM Team__c]) {
            teamMap.put(t.Industry_Team_Code__c, t);
            teamMap.put(t.Name, t);
        }
    }

    public Team__c getTeam(String teamKey) {
        // teamKey can be either Name or Industry_Team_Code__c
        if (teamMap == null)
            setTeamMap();
        return teamMap.get(teamKey);
    }

    // -----------------
    // Office Region Map
    // -----------------
    private void setOfficeMap() {
        officeMap = new Map<String, KKR_Office__c>();
        for (KKR_Office__c o : [SELECT Id, Name, Office_Code__c, Office_Region__c FROM KKR_Office__c]) {
            officeMap.put(o.Office_Code__c, o);
            officeMap.put(o.Id, o);
            System.debug('Office Key: ' + o.Office_Code__c + ', ' + o.Id);
        }
    }

    public String getOfficeRegion(String officeKey) {
        // officeKey can be either Id or Office_Code__c
        if (officeMap == null)
            setOfficeMap();
        return (officeMap.get(officeKey) == null) ? '' : officeMap.get(officeKey).Office_Region__c;
    }

    public KKR_Office__c getOffice(String officeKey) {
        // officeKey can be either Id or Office_Code__c
        if (officeMap == null)
            setOfficeMap();
        return officeMap.get(officeKey);
    }

    // -----------------
    // UEM Tree
    // -----------------
    private void setUEMTree() {
        uemTree = new UEM_Wrapper();
        //System.debug('---- UEM Key order: Visibility__c, Title__c, KKR_Entity__c, KKR_Team__c, Is_PE__c, Office_Region__c');
        for (User_Entitlement_Mapping__c uem : [
            SELECT
                Id,
                Name,
                KKR_Entity__c,
                KKR_Team__c,
                Title__c,
                Is_PE__c,
                Visibility__c,
                Superuser__c,
                Office_Region__c,
                Portfolio_Regional_All_Teams__c,
                Portfolio_Global_My_Teams__c,
                Portfolio_Global_All_Teams__c,
                Pipeline_Regional_All_Teams__c,
                Pipeline_Global_My_Teams__c,
                Pipeline_Global_All_Teams__c,
                Pipeline_Regional_My_Teams__c,
                Portfolio_Regional_My_Teams__c,
                Source__c
            FROM User_Entitlement_Mapping__c
            WHERE Superuser__c = FALSE
        ]) {
            List<String> keyList = new List<String>();
            keyList.add(String.isBlank(uem.Visibility__c) ? 'All' : uem.Visibility__c);
            keyList.add(String.isBlank(uem.Title__c) ? 'All' : uem.Title__c);
            keyList.add(String.isBlank(uem.KKR_Entity__c) ? 'All' : uem.KKR_Entity__c);
            keyList.add(String.isBlank(uem.KKR_Team__c) ? 'All' : uem.KKR_Team__c);
            keyList.add(uem.Is_PE__c ? 'true' : 'All');
            keyList.add(String.isBlank(uem.Office_Region__c) ? 'All' : uem.Office_Region__c);

            // visibility > title > entity > team > isPE > office region
            uemTree.setRecord(keyList, uem);
            //System.debug('UEM key: ' + keyList);
        }
    }

    public Set<User_Entitlement_Mapping__c> getUEMSet(List<String> keyList) {
        if (uemTree == null)
            setUEMTree();
        return uemTree.getRecord(keyList);
    }

    // -----------------
    // Wrapper Class
    // -----------------
    public class UEM_Wrapper {
        private Map<String, UEM_Wrapper> children { get; set; }
        private User_Entitlement_Mapping__c value { get; set; }

        public UEM_Wrapper() {
            children = new Map<String, UEM_Wrapper>();
            value = null;
        }

        public void setRecord(List<String> keyList, User_Entitlement_Mapping__c uem) {
            UEM_Wrapper uemNode = this;
            for (String key : keyList) {
                if (uemNode.getChild(key) == null) {
                    uemNode.setChild(key, new UEM_Wrapper());
                }
                uemNode = uemNode.getChild(key);
            }

            uemNode.setValue(uem);
        }

        public Set<User_Entitlement_Mapping__c> getRecord(List<String> keyList) {
            Set<User_Entitlement_Mapping__c> uemSet = new Set<User_Entitlement_Mapping__c>();
            getRecordTail(this, keyList, uemSet, 0);

            return uemSet;
        }

        private void getRecordTail(
            UEM_Wrapper uemNode,
            List<String> keyList,
            Set<User_Entitlement_Mapping__c> uemSet,
            Integer keyIndex
        ) {
            if (uemNode != null) {
                if (keyIndex < keyList.size()) {
                    getRecordTail(uemNode.getChild(keyList[keyIndex]), keyList, uemSet, keyIndex + 1);
                    if (uemNode.getChild('All') != null) {
                        getRecordTail(uemNode.getChild('All'), keyList, uemSet, keyIndex + 1);
                    }
                }
                if (uemNode.getValue() != null) {
                    uemSet.add(uemNode.getValue());
                }
            }
        }

        public void setChild(String key, UEM_Wrapper childWrapper) {
            children.put(key, childWrapper);
        }

        public UEM_Wrapper getChild(String key) {
            return children.get(key);
        }

        public void setValue(User_Entitlement_Mapping__c uem) {
            this.value = uem;
        }

        public User_Entitlement_Mapping__c getValue() {
            return this.value;
        }
    }

    public class EventLogWrapper {
        private Map<String, String> params { get; set; }
        private String description { get; set; }
        private String exceptionDescription { get; set; }

        public EventLogWrapper() {
            params = new Map<String, String>();
            description = '';
            exceptionDescription = '';
        }

        public void addParam(String key, String value) {
            params.put(key, value);
        }

        public void addDescription(String value) {
            description += value;
        }

        public void addDescriptionLine(String value) {
            description += value + '\n';
        }

        public void addException(Exception e) {
            exceptionDescription += '[line ' + e.getLineNumber() + '] : ' + e.getMessage() + '\n';
            exceptionDescription += e.getStackTraceString() + '\n';
            exceptionDescription += e.getTypeName() + '\n';
            exceptionDescription += e.getCause() + '\n';
        }

        public void writeLog() {
            if (description.length() >= 32768)
                description = description.substring(0, 32767);

            CT_PE__System_Event_Log__c eventLog = new CT_PE__System_Event_Log__c(
                CT_PE__Source_Type__c = 'Batch Apex',
                CT_PE__Source_Name__c = 'BatchApex_MeetingRequestChanges',
                CT_PE__Event_Description__c = description,
                CT_PE__Source_Parameters__c = params + ''
            );
            if (String.isNotEmpty(exceptionDescription)) {
                eventLog.CT_PE__Exception_Occured__c = true;
                eventLog.CT_PE__Exception_Description__c = exceptionDescription;
            }
            CT_UI.Common_Database.secureInsert2(eventLog);
        }
    }
}