export function setScreenEnableOrDisable(controllerData, loggedInUser, loggedInUserAssignedPermissionSets) {
    if(controllerData != undefined) {
        let isReadOnly = controllerData.IsReadOnly;
        const inputString = controllerData.ReadOnlyProfile;
        const arrayOfValues = controllerData.ReadOnlyProfile != undefined ? inputString.split(";") : [];

        const readOnlyPermissionSetArray = controllerData.ReadOnlyPermissionSet != undefined ?  controllerData.ReadOnlyPermissionSet.split(";") : [];
        let isExistInPermissionSet = false;
        for(let Index = 0; Index < loggedInUserAssignedPermissionSets.length; Index ++) {
            isExistInPermissionSet = readOnlyPermissionSetArray.includes(loggedInUserAssignedPermissionSets[Index]);
             if(isExistInPermissionSet == true) {
                break;
            }
        }

        let isProfileMatched = (controllerData.ReadOnlyProfile != undefined && loggedInUser != undefined  && arrayOfValues.includes(loggedInUser.Profile.Name));
        // let isPermissionSetMatched = (loggedInUserAssignedPermissionSets != undefined && controllerData.ReadOnlyPermissionSet != undefined && loggedInUserAssignedPermissionSets.includes(controllerData.ReadOnlyPermissionSet));
        return isReadOnly && (isProfileMatched || isExistInPermissionSet);
    }
    else {
        return false;
    }
}
export function setBuildQueryForPermisionTypes(dynamicDataTableHeaders, selectedPermissionCategory ) {
    let tableRowHeaders = '';
    if(dynamicDataTableHeaders.get(selectedPermissionCategory) != undefined && dynamicDataTableHeaders.get(selectedPermissionCategory).length > 0 )
    {
        tableRowHeaders = "'" + dynamicDataTableHeaders.get(selectedPermissionCategory).join("','") + "'";
        tableRowHeaders = " CT_PE__Permission_Type__r.Name IN (" + tableRowHeaders + ")";
    }

    return tableRowHeaders;
}

// Introduced By PRIYA for Deep Clone of an Object
export function deepClone(obj) {
    if (obj === null || typeof obj !== 'object') {
        return obj;
    }
    if (Array.isArray(obj)) {
        const clonedArray = [];
        for (let i = 0; i < obj.length; i++) {
            clonedArray[i] = this.deepClone(obj[i]);
        }
        return clonedArray;
    }
    if (typeof obj === 'object') {
        const clonedObj = {};
        for (const key in obj) {
            if (obj.hasOwnProperty(key)) {
            clonedObj[key] = this.deepClone(obj[key]);
            }
        }
        return clonedObj;
    }
}
    // PRIYA ::  SAVE Button Enable Or Disable ....
export function enableOrDisableSaveButton(sourceData,permData) {
    let hasDataChanged = false;

    if (sourceData.length !== permData.length) {
    } else {
   
    }
    console.log('sourceData****'+ JSON.stringify(sourceData))
    console.log('permData****'+ JSON.stringify(permData))
    if(JSON.stringify(sourceData) !== JSON.stringify(permData)){
         hasDataChanged = true;
    }
   /* for (let permissionIndex = 0; permissionIndex < permData.length; permissionIndex++) {

        const changedElement = permData[permissionIndex];
        for (let index = 0; index < sourceData.length; index++) {

            const originalElement = sourceData[index];
            if(changedElement.investor == originalElement.investor) {
                 console.log('changedElement****'+ JSON.stringify(changedElement))
                 console.log('originalElement****'+ JSON.stringify(originalElement))
                 if (JSON.stringify(changedElement) !== JSON.stringify(originalElement)) {
                    hasDataChanged = true;
                    break; // Exit the loop as soon as a difference is found
                }
            }
        }
        if(hasDataChanged) { break; }
    }*/
    return hasDataChanged;
}

export function processCompanyContactRecords() {
    console.log('processCompanyContactRecords...');
    if(this.recordDatas.length > 0){
        this.contactOptions = Array.from(this.recordDatas).map(i => {
                let obj = { selected: true, contact: i }
                return obj;
        })
        this.filterContactOptions = this.contactOptions;
        this.conDatas= [];
        this.conData= [];
        this.filterContactOptions.forEach((i) => {
                this.conData.push({
                    nameStr: i.contact.nameStr,
                    selected: true,
                    id: i.contact.id,
                    uniqueId: i.contact.id + '-'+this.MainTab,
                    Name: i.contact.Name
                })
            })
            this.contactOptions.forEach((i) => {
                this.conDatas.push({
                    nameStr: i.contact.nameStr,
                    selected: true,
                    id: i.contact.id,
                    uniqueId: i.contact.id + '-'+this.MainTab,
                    Name: i.contact.Name
                })
            })
            this.contactOptions.forEach((i) => {
                this.contactString = i.contact.nameStr; 
        });
        this.fltrDataMap.set('Contacts' + '-' + this.RoleName + '-' + this.MainTab, this.conData);
        this.headerResultsMap.set('Contacts' + '-' + this.RoleName + '-' + this.MainTab, this.conDatas);
        console.log('this.headerResultsMap::', this.headerResultsMap.entries());
    }else{
        this.fltrDataMap.set('Contacts' + '-' + this.RoleName + '-' + this.MainTab, []);
        this.headerResultsMap.set('Contacts' + '-' + this.RoleName + '-' + this.MainTab, []);
    }  
}

export function processCompanyRelatedRecords(data) {

    this.isInvestorResult = data.isWhole;
    this.investorOptions = Array.from(data.recordsList).map(i => {
        let obj = { selected: true, investor: i.CT_PE__Account_Vehicle__r }
        this.investorIds.push(i.CT_PE__Account_Vehicle__c);
            if(i.CT_PE__Account__c != null && !this.invAccNames.includes(i.CT_PE__Account__r.Name)) {                
                this.invAccNames = this.invAccNames ? this.invAccNames + '; ' + i.CT_PE__Account__r.Name + ', ' + i.CT_PE__Account_Vehicle__r.IRIS_ID__c : i.CT_PE__Account__r.Name + ', ' + i.CT_PE__Account_Vehicle__r.IRIS_ID__c;
            }
            
        return obj;
    });
    console.log('jjjjjj'+this.investorIds);
    //Added by hyma 1/22/2024
    this.subHdrVal.set('Investor Company', this.invAccNames);

}

export function populateContactRecords(data) {
    let conIds = [];
    for(let i=0;i<data.length;i++){
        if(data != null && !conIds.includes(data[i].CT_PE__Contact__r.Id)){
            conIds.push(data[i].CT_PE__Contact__r.Id);
            this.recordDatas.push({
                nameStr: data[i].CT_PE__Contact__r.Name+','+data[i].CT_PE__Contact__r.Contact_Id__c,
                selected: true,
                id: data[i].CT_PE__Contact__r.Id,
                Name: data[i].CT_PE__Contact__r.Name
            })
        }
    }

}

export function processCompanyInvestorRecords(){

    this.invData = [];
    this.invDatas = [];
    this.filterInvestorOptions = this.filterInvestorOptions.filter((v,i,a)=>a.findIndex(v2=>(v2.investor.Id===v.investor.Id))===i);
    this.investorOptions = this.investorOptions.filter((v,i,a)=>a.findIndex(v2=>(v2.investor.Id===v.investor.Id))===i);

    this.filterInvestorOptions.forEach((i) => {
        this.invData.push({
            nameStr: i.investor.Name+', '+i.investor.IRIS_ID__c,
            selected: i.selected,
            id: i.investor.Id,
            uniqueId: i.investor.Id + '-'+this.MainTab,
            Name: i.investor.Name
        })
    })
    this.investorOptions.forEach((i) => {
        this.invDatas.push({
            nameStr: i.investor.Name+', '+i.investor.IRIS_ID__c,
            selected: true,
            id: i.investor.Id,
            uniqueId: i.investor.Id + '-'+this.MainTab,
            Name: i.investor.Name
        })
    })              
    this.fltrDataMap.set('Investors'+'-'+this.RoleName+'-'+this.MainTab, this.invData);
    this.headerResultsMap.set('Investors'+'-'+this.RoleName+'-'+this.MainTab, this.invDatas);
}


export function getSaveRoleDetails(recordId, permissionTypeId,permissionData,recordOptions,objName,isInvestment,hasMail,invFld ) {
    var permissionDataToSave = [];
    permissionData.forEach(perms => {
        perms.permissionData.forEach(perm =>{
            perm.childPermissions.forEach(config => {
                let skiprecord = false;
                let permObj = {Id:config.docId};                  
                permObj.Alert_on_Mailing__c = hasMail && config.mailValue ? true : false;   
                permObj.CT_PE__Active__c = config.docValue ? true : false;
                
                if(!permObj.Alert_on_Mailing__c && !permObj.CT_PE__Active__c ){
                    permObj.CT_PE__Active__c = false;
                    permObj.Alert_on_Mailing__c = false;
                    permObj.CT_PE__Status__c = 'Inactive';
                    permObj.CT_PE__Alert_Status__c = 'Inactive';
                    permObj.CT_PE__Account_Vehicle__c = perm.investorId;
                    permObj.CT_PE__Permission_Type__c = permissionTypeId[config.permName].Id;
                    if(!permObj.Id || permObj.Id.startsWith('new')){
                        skiprecord = true;
                    }
                } else {
                    permObj.CT_PE__Status__c = 'Active';
                    permObj.CT_PE__Account_Vehicle__c = perm.investorId;
                   if(permissionTypeId[config.permName] != undefined){
                    permObj.Alert_on_Mailing__c = permissionTypeId[config.permName].CT_PE__Default_Alert__c;
                    permObj.CT_PE__Alert_Status__c = permissionTypeId[config.permName].CT_PE__Default_Alert__c ? 'Active' : 'Inactive';
                    permObj.CT_PE__Permission_Type__c = permissionTypeId[config.permName].Id;
                   }
                    
                }
                if(!permObj.Id || permObj.Id.startsWith('new')){
                    delete permObj.Id;
                    
                    permObj.Created_by_TBA__c = false;
                    permObj.CT_PE_Fund_Vehicle__c = perm.fundId;
                    if(objName == 'Contact'){
                        permObj.CT_PE__Account__c = perm.account;
                        permObj.CT_PE__Contact__c = recordId;
                        if(isInvestment){
                            permObj[invFld] = perm.investmentId;
                            permObj.CT_PE_Fund_Vehicle__c = perm.fundId;
                            permObj.CT_PE__Account_Vehicle__c = perm.investorId;
                        } else {
                            permObj[invFld] = perm.investorId;
                        }
                    }
                    else if(objName == 'Investor'){
                        permObj.CT_PE__Account_Vehicle__c = recordId;
                        permObj.CT_PE__Account__c = recordOptions[0].record.CT_PE__Account__c;
                        permObj[invFld] = perm.investorId;
                    }
                    else{
                        permObj.CT_PE__Account_Vehicle__c = perm.investorId;
                        permObj.CT_PE__Contact__c = perms.contact.Id;
                        permObj.CT_PE__Account__c = perm.account;
                    }
                    permObj.CT_PE__Permission_Type__c = permissionTypeId[config.permName].Id;
                }

               if(!skiprecord){
                    if(objName == 'Contact'){
                        permObj.CT_PE__Contact__c = recordId; // #24
                    }
                    else if(objName == 'Investor'){
                        permObj.CT_PE__Account_Vehicle__c = recordId; // #24
                        permObj[invFld] = perm.investorId; //Added by Hyma
                    }
                    else{
                        permObj.CT_PE__Account_Vehicle__c = perm.investorId;
                        permObj.CT_PE__Contact__c = perms.contact.Id;
                        permObj.CT_PE__Account__c = perm.account;
                    }
                    permissionDataToSave.push(permObj);
                }
                
            });
        }); 
    });

    return permissionDataToSave;
}

export function getHtmlData(tableData, totalPermCount) {
    var htmltag = '<div class="itemsTable">';
            htmltag += '<div style="display: flex; flex-wrap: wrap;">';

            for (var k = 0; k < tableData.length; k++) {
            htmltag += '<div style="flex-basis: calc(50% - 10px); margin: 5px;">';
            htmltag += '<table aria-multiselectable="true" class="slds-table slds-table_bordered slds-table_fixed-layout slds-box" style="width:auto;">';
            htmltag += '<thead>';
            htmltag += '<tr class="slds-line-height_reset" style="height:20px;">';
            htmltag += '<th width="70" style="padding-left: 5px;">';
            htmltag += '<div class="slds-truncate" style="color: rgb(5, 166, 229);" title="Select">'+	 tableData[k].Name + '</div>';
            htmltag += '</th>';
            htmltag += '<th class="" scope="col" width="100">';
            htmltag += '<div class="slds-truncate" title="Items"></div>';
            htmltag += '</th>';
            htmltag += '<th class="" scope="col" width="100">';
            htmltag += '<div class="slds-truncate" title="Items"></div>';
            htmltag += '</th>';
            htmltag += '<th class="" scope="col" width="100">';
            htmltag += '<div class="slds-truncate" title="Record Type">';
            if (tableData[k].permissionDoc) {
            htmltag += '<b style="color: rgb(141, 2, 2);">P</b>';
            }
            htmltag += '</div></th>';
            htmltag += '<th class="" scope="col" width="200">';
            htmltag += '<div class="slds-truncate" title="Issuer Entity Name">';
            if (tableData[k].permissionMail) {
            htmltag += '<b style="color: rgb(141, 2, 2);">M</b>';
            }
            htmltag += '</div>';
            htmltag += '</th>';
            htmltag += '</tr>';
            htmltag += '</thead>';
            htmltag += '<tbody>';
            for (var i = 0; i < tableData[k].permHeaders.length; i++) {
            htmltag += '<tr class="slds-hint-parent">';
            htmltag += '<td data-label="Account Name">';
            htmltag += '<div class="slds-truncate" title="Cloudhub"></div>';
            htmltag += '</td>';
            htmltag += '<td data-label="Account Name">';
            htmltag += '<div class="slds-truncate" title="Cloudhub"></div>';
            htmltag += '</td>';
            htmltag += '<td data-label="Close Date">';
            htmltag += '<div class="slds-truncate" title="4/14/2015">' + tableData[k].permHeaders[i].permName + '</div>';
            htmltag += '</td>';
            htmltag += '<td data-label="Prospecting">';
            if (tableData[k].permissionDoc) {
            htmltag += '<div class="slds-truncate" style="color: rgb(141, 2, 2);" title="Prospecting">' + tableData[k].permHeaders[i].docCount + '</div>';
            }
            htmltag += '</td>';
            htmltag += '<td data-label="Prospecting">';
            if (tableData[k].permissionMail) {
            htmltag += '<div class="slds-truncate" style="color: rgb(141, 2, 2);" title="Prospecting">' + tableData[k].permHeaders[i].mailCount + '</div>';
            }
            htmltag += '</td>';
            htmltag += '</tr>';
            }
            htmltag += '</tbody>';
            htmltag += '</table>';
            htmltag += '</div>';
            }
            htmltag += '</div>';
            htmltag += '</div>';
            htmltag += ' <div class="slds-p-top_small">';
            htmltag += '<h class="slds-p-left_x-small"> Number of Permissions to Delete : '+totalPermCount+'</h>';
            htmltag += '</div>';
            return htmltag;
}
    export function toggleIndPermission(event){
        let pdid = event.target.dataset.id;
        let fld = event.target.dataset.fld;
        let samefld = event.target.dataset.samefld;
        let parentIndex = event.target.dataset.index;
        let chilPermIndex = event.target.dataset.childperm;
        var permissions = this.permissionData;
       if(!event.target.selected){
           permissions[parentIndex].permissionSubHeaders[pdid][samefld] = true;
           if(samefld == 'mailval'){
               permissions[parentIndex].permissionSubHeaders[pdid]['docval'] = true;
           }
       }
       else{
           permissions[parentIndex].permissionSubHeaders[pdid][samefld] = false;
           if(samefld == 'docval'){
               permissions[parentIndex].permissionSubHeaders[pdid]['mailval'] = false;
           }
        }

        for(var per=0; per <permissions[parentIndex].permissionData.length;per++){
            if(!event.target.selected){
                    permissions[parentIndex].permissionData[per].childPermissions[pdid][fld] = true;
                    if(fld == 'mailValue'){
                        permissions[parentIndex].permissionData[per].childPermissions[pdid]['docValue'] = true;
                       // permissions[parentIndex]['rowDocState'] = true;
                    }
            }
            else{
                permissions[parentIndex].permissionData[per].childPermissions[pdid][fld] = false;
                if(fld == 'docValue'){
                    permissions[parentIndex].permissionData[per].childPermissions[pdid]['mailValue'] = false;
                  //  permissions[parentIndex]['rowMailState'] = false;
                }
            }
        }  
        this.permissionData = permissions;
       
        this.selections(); 
         this.hasDataChanged = this.enableOrDisableSaveButton(this.sourceData,this.permData);
        this.hasDataChanged = !this.hasDataChanged; 
    }

    export function toggleConRowPermission(event){
        let parentIndex = event.target.dataset.id;
        let fld = event.target.dataset.fld;
        let samefld = event.target.dataset.samefld;
        let allfld = event.target.dataset.flds;
        var permissions = this.permissionData;
        for(var per=0; per <permissions[parentIndex].permissionData.length;per++){
            if(!event.target.selected){
                for(var perch=0; perch <permissions[parentIndex].permissionData[per].childPermissions.length;perch++){
                    permissions[parentIndex].permissionData[per].childPermissions[perch][fld] = true;
                   // permissions[parentIndex][allfld] = true;
                    if(fld == 'mailValue'){
                        permissions[parentIndex].permissionData[per].childPermissions[perch]['docValue'] = true;
                       // permissions[parentIndex]['rowDocState'] = true;
                    }
                }
            }
            else{
                for(var perch=0; perch <permissions[parentIndex].permissionData[per].childPermissions.length;perch++){
                permissions[parentIndex].permissionData[per].childPermissions[perch][fld] = false;
               // permissions[parentIndex][allfld] = false;
                if(fld == 'docValue'){
                    permissions[parentIndex].permissionData[per].childPermissions[perch]['mailValue'] = false;
                   // permissions[parentIndex]['rowMailState'] = false;
                }
                }
            }
        }  

        for(var per=0; per <permissions[parentIndex].permissionSubHeaders.length;per++){
            if(!event.target.selected){
                permissions[parentIndex].permissionSubHeaders[per][samefld] = true;
                if(fld == 'mailval'){
                    permissions[parentIndex].permissionSubHeaders[per]['docval'] = true;
                }
            }
            else{
                permissions[parentIndex].permissionSubHeaders[per][samefld] = false;
                if(fld == 'docval'){
                    permissions[parentIndex].permissionSubHeaders[per]['mailval'] = false;
                }
            }
        }   
        this.permissionData = permissions;
        
        this.selections();   
        this.hasDataChanged = this.enableOrDisableSaveButton(this.sourceData,this.permData);
        this.hasDataChanged = !this.hasDataChanged; 
    }

    export function toggleRowContactPermission(event) {
        let fld = event.target.dataset.fld;
        let allfld = event.target.dataset.flds;
        var permissions = this.permissionData;
        for(var per=0; per <permissions.length;per++){
            for(var chp=0; chp <permissions[per].permissionData.length;chp++){
                for(var ch=0;ch < permissions[per].permissionData[chp].childPermissions.length;ch++){
                    if(!event.target.selected){
                        permissions[per].permissionData[chp].childPermissions[ch][fld] = true;
                        if(fld == 'mailValue'){
                            this.permissionData[per].permissionData[chp].childPermissions[ch]['docValue'] = true;
                            this.contactrowMailState = true;
                            this.contactrowDocState = true;
                        }
                        else if(fld == 'docValue')
                            this.contactrowDocState = true;
                    }
                    else{
                        permissions[per].permissionData[chp].childPermissions[ch][fld] = false;
                        if(fld == 'docValue'){
                            this.permissionData[per].permissionData[chp].childPermissions[ch]['mailValue'] = false;
                            this.contactrowDocState = false;
                            this.contactrowMailState = false;
                        }
                        else if(fld == 'mailValue'){
                            this.contactrowMailState = false;
                        }
                    }
                }
            }
        } 
        for(var k=0;k<this.permissionSubHeaders.length;k++){
            if(!event.target.selected){
                if(fld == 'mailValue'){
                    this.permissionSubHeaders[k].docValue = true
                    this.permissionSubHeaders[k].mailValue = true
                }
                else if(fld == 'docValue')
                    this.permissionSubHeaders[k].docValue = true
            }
            else{
                if(fld == 'mailValue'){
                    this.permissionSubHeaders[k].mailValue = false
                }
                else if(fld == 'docValue'){
                    this.permissionSubHeaders[k].docValue = false
                    this.permissionSubHeaders[k].mailValue = false
                }
            }
        }   
        this.permissionData = permissions;  
        this.onselect = true;
        this.hasDataChanged = this.enableOrDisableSaveButton(this.sourceData,this.permData);
        this.hasDataChanged = !this.hasDataChanged;
    }

    export function selections(){
        var headerAllMap=new Map();
        var headerAllSelMap=new Map();
        var conDocSel = true;
        var conMailSel = true;
       if(this.permissionData.length > 0){

       for(var i=0;i<this.permissionData.length;i++){
           var selCondoc = true;
           var selConMail = true;
           for(var n=0;n<this.permissionData[i].permissionData.length;n++){
               var selectdocRow = true;
                var selectMailRow = true;
                for(var k=0;k<this.permissionData[i].permissionData[n].childPermissions.length;k++){
                    if(headerAllMap.get(this.permissionData[i].contact.Id+'_'+this.permissionData[i].permissionData[n].childPermissions[k]['permName']+'docValue') != false)
                    headerAllMap.set(this.permissionData[i].contact.Id+'_'+this.permissionData[i].permissionData[n].childPermissions[k]['permName']+'docValue',true);
                    if(headerAllMap.get(this.permissionData[i].contact.Id+'_'+this.permissionData[i].permissionData[n].childPermissions[k]['permName']+'mailValue') != false)
                    headerAllMap.set(this.permissionData[i].contact.Id+'_'+this.permissionData[i].permissionData[n].childPermissions[k]['permName']+'mailValue',true);

                    if(headerAllSelMap.get(this.permissionData[i].permissionData[n].childPermissions[k]['permName']+'docValue') != false)
                    headerAllSelMap.set(this.permissionData[i].permissionData[n].childPermissions[k]['permName']+'docValue',true);
                    if(headerAllSelMap.get(this.permissionData[i].permissionData[n].childPermissions[k]['permName']+'mailValue') != false)
                    headerAllSelMap.set(this.permissionData[i].permissionData[n].childPermissions[k]['permName']+'mailValue',true);
                    
                    if(this.permissionData[i].permissionData[n].childPermissions[k]['docValue'] == false){
                        selectdocRow = false;  
                        selCondoc = false;
                        conDocSel = false;
                        
                        headerAllSelMap.set(this.permissionData[i].permissionData[n].childPermissions[k]['permName']+'docValue',false);
                        headerAllMap.set(this.permissionData[i].contact.Id+'_'+this.permissionData[i].permissionData[n].childPermissions[k]['permName']+'docValue',false);
                    }
                    if(this.permissionData[i].permissionData[n].childPermissions[k]['mailValue'] == false){
                        selectMailRow = false;
                        conMailSel = false;
                        selConMail = false;
                        headerAllSelMap.set(this.permissionData[i].permissionData[n].childPermissions[k]['permName']+'mailValue',false);
                        headerAllMap.set(this.permissionData[i].contact.Id+'_'+this.permissionData[i].permissionData[n].childPermissions[k]['permName']+'mailValue',false);
                    }
                }
                
                this.permissionData[i].permissionData[n]['rowDocState'] = selectdocRow;
                this.permissionData[i].permissionData[n]['rowMailState'] = selectMailRow;
                if(this.deleteTab){
                    this.toRunDelete = this.toRunDelete + 1;
                    this.DeletebuildPermissionData();
                }   
            }
           this.permissionData[i].contact['contactrowMailState'] = selConMail;
           this.permissionData[i].contact['contactrowDocState'] = selCondoc;
           for(var l=0;l<this.permissionData[i].permissionSubHeaders.length;l++){
               
              this.permissionData[i].permissionSubHeaders[l].docval = headerAllMap.get( this.permissionData[i].permissionSubHeaders[l].contacId + 'docValue');
                this.permissionData[i].permissionSubHeaders[l].mailval = headerAllMap.get(this.permissionData[i].permissionSubHeaders[l].contacId + 'docValue');
           }
       }
       for(var i=0;i< this.permissionSubHeaders.length;i++){
           this.permissionSubHeaders[i]['docValue'] = headerAllSelMap.get(this.permissionSubHeaders[i].Name + 'docValue')
           this.permissionSubHeaders[i]['mailValue'] = headerAllSelMap.get(this.permissionSubHeaders[i].Name + 'mailValue')
       }  
       }
       else{
           var conDocSel = false;
            var conMailSel = false;
       }
       this.contactrowMailState = conMailSel;
       this.contactrowDocState = conDocSel;
       if(this.deleteTab){
               this.toRunDelete = this.toRunDelete + 1;
               this.DeletebuildPermissionData();
           }
    }

    export function disableEnableButtons(selectedButtonName, result) {
        let stringArray = selectedButtonName.split(" ");
        let newButtonName = selectedButtonName;
        // if (stringArray.length > 1) {
        //     const adobeButton = this.template.querySelector('[data-id=' + stringArray[0] + ']['+ stringArray[1]+']');
        // adobeButton.disabled = result;
        //     /*newButtonName = '';
        //     for (let str of stringArray) {
        //         console.log('strrrrrr'+str);
        //         newButtonName = newButtonName +  '[' + str + ']';
        //     }
        //     console.log('newButtonName'+newButtonName);*/
        // } else {
        const adobeButton = this.template.querySelector('[data-id=' + selectedButtonName +']');
        adobeButton.disabled = result;
        //}
    }

    export function disableEnableButtonsArray(selectedButtonNamesArray) {
        for (let buttonName of selectedButtonNamesArray) {
            const adobeButton = this.template.querySelector('[data-id=' + buttonName +']');
            adobeButton.disabled = false;
        }
    }

    export function clearAll(result) {
        
        if(result){
            var permissions = this.permissionData;
            var permSubHeader = this.permissionSubHeaders;
            for(var per=0; per <permissions.length;per++){
                this.permissionData[per].rowDocState = false;
                this.permissionData[per].rowMailState = false;
                for(var child=0;child<permissions[per].permissionData.length;child++){
                    for(var parentIndex=0; parentIndex < permissions[per].permissionData[child].childPermissions.length;parentIndex++){
                        permissions[per].permissionData[child].childPermissions[parentIndex]['docValue'] = false;
                        permissions[per].permissionData[child].childPermissions[parentIndex]['mailValue'] = false;
                    }
                }
            }
            this.permissionData = permissions;
            this.permissionSubHeaders = permSubHeader;
            this.onselect = true;
            this.selections(); 
            this.hasDataChanged = this.enableOrDisableSaveButton(this.sourceData,this.permData);
            this.hasDataChanged = !this.hasDataChanged;                
        } 
    }