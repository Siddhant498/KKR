public class DealLinksController {

    public DealLinksController getDealLinksController() {
        return this;
    }

    public String id { get; set; }
    public String docsURL { get; set; }
    public boolean isRenderLink { get; set; }
    public boolean isRenderOwnershipLink { get; set; }
    public boolean isRenderdeltaLink { get; set; }
    public boolean isRenderdeltaDealSize { get; set; }
    public boolean isRenderdeltaSources { get; set; }
    public String ownershipURL { get; set; }
    public String finsAndValsURL { get; set; }
    public String deltaLink { get; set; }
    public String deltaDealSize { get; set; }
    public String deltaSources { get; set; }
    public Id profileid { get; set; }
    public String profileName { get; set; }
    public boolean isRenderImpactHelp { get; set; }
    public boolean isRenderESGLink { get; set; }
    public boolean isRenderSASBLink { get; set; }
    public boolean isRenderRepRiskLink { get; set; }
    public boolean runninginSandbox { get; set; }
    public String esgLink { get; set; }
    public String esgLink2 { get; set; }
    public String esgLink3 { get; set; }

    // NEW PROPERTIES
    public Boolean isRenderEsmaPAB { get; set; }
    public Boolean isRenderEsmaCTB { get; set; }
    public String esmaPabLink { get; set; }
    public String esmaCtbLink { get; set; }

    public DealLinksController() {
        profileid = UserInfo.getProfileId();
        profileName = [SELECT Id, Name FROM Profile WHERE Id = :profileId].Name;
        id = ApexPages.currentPage().getParameters().get('id');

        Decimal deltaFlag = null;
        runninginSandbox = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;

        String deltaDomain = runninginSandbox ? 'kkrstage.appiancloud.com' : 'kkr.appiancloud.com';

        CT_PE__Project__c deal = [
            SELECT DocumentsURL__c, BU__c, CT_PE__Status__c, BU_Reporting__c, RecordType.Name
            FROM CT_PE__Project__c
            WHERE Id = :id
        ];

        try {
            Deal_Aux__c dealaux = [SELECT Delta_Link_Flag__c FROM Deal_Aux__c WHERE Deal__c = :id];
            deltaFlag = dealaux.Delta_Link_Flag__c;
        } catch (System.QueryException e) {
            deltaFlag = 0;
        }

        docsURL = deal.DocumentsURL__c + '?target=documents';
        ownershipURL = deal.DocumentsURL__c + '?target=ownership';
        finsAndValsURL = deal.DocumentsURL__c + '?target=financial-filings';

        deltaLink = 'https://' + deltaDomain + '/suite/webapi/getDeltaLinks?salesforceId=' + id + '&action=Get_Transaction_Profile&appId=450';
        deltaDealSize = 'https://' + deltaDomain + '/suite/webapi/getDeltaLinks?salesforceId=' + id + '&action=Get_Deal_Size_Link&appId=450';
        deltaSources = 'https://' + deltaDomain + '/suite/webapi/getDeltaLinks?salesforceId=' + id + '&action=Get_Sources_Link&appId=450';

        esgLink = 'https://kkr.sharepoint.com/sites/kkr-central/Sustainable%20Investing/Forms/AllItems.aspx?id=%2Fsites%2Fkkr%2Dcentral%2FSustainable%20Investing%2FESG%2Dand%2DReputational%2DGating%2DIssues%2Epdf&parent=%2Fsites%2Fkkr%2Dcentral%2FSustainable%20Investing';
        esgLink2 = 'https://kkr.sharepoint.com/sites/kkr-central/Sustainable%20Investing/Forms/AllItems.aspx?id=%2Fsites%2Fkkr%2Dcentral%2FSustainable%20Investing%2FSASB%20Engagement%20Guide%5FFull%2Epdf&parent=%2Fsites%2Fkkr%2Dcentral%2FSustainable%20Investing&p=true&ga=1&isSPOFile=1';
        esgLink3 = 'https://kkr.sharepoint.com/sites/kkr-central/Sustainable Investing/Forms/AllItems.aspx?id=%2fsites%2fkkr-central%2fSustainable+Investing%2fRepRisk-Bot-Instructions.pdf&parent=%2fsites%2fkkr-central%2fSustainable+Investing&p=true&ga=1&OR=Teams-HL&CT=1688577558260';

        String businessReporting = deal.BU_Reporting__c;
        isRenderImpactHelp = businessReporting != null && businessReporting.contains('IMPACT');
        isRenderESGLink = profileName.contains('V2') || profileName.contains('Infra') || isRenderImpactHelp;
        isRenderSASBLink = profileName.contains('Infra') || isRenderImpactHelp;
        isRenderRepRiskLink = profileName.contains('Infra') || isRenderImpactHelp;
        isRenderLink = deal.BU_Reporting__c != 'NGT';
        isRenderOwnershipLink = (deal.CT_PE__Status__c == 'Portfolio' || deal.CT_PE__Status__c == 'Ex-Portfolio' || deal.CT_PE__Status__c == 'Completed') && isRenderLink;

        if (deltaFlag == 1 || deltaFlag == 2 || deltaFlag == 3 || deltaFlag == 4) {
            isRenderdeltaLink = true;
        }

        // NEW: ESMA logic
        String rtName = deal.RecordType.Name;
        esmaPabLink = 'https://kkr.box.com/s/iuq603grsuwzyrd2opkzq26ldsn6rfij';
        esmaCtbLink = 'https://kkr.box.com/s/pu667qx6stu2r4x40fado76dy0yxekoq';
        isRenderEsmaPAB = rtName == 'Global Impact';
        isRenderEsmaCTB = rtName == 'Infrastructure';
    }
}