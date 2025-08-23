({
    deltaHelper : function(component) {
        //compare date signed and current date
        var recId = component.get("v.recordId");
        var action = component.get("c.findDateSigned");
        var action2 = component.get("c.findDeltaFlag");
        action.setParams({"get_accountid":recId});
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('Pop Up Visibility == ' + response.getReturnValue());
                if (response.getReturnValue() == 1){
                    console.log('Comparison Result == ' + response.getReturnValue());
                    var urlEvent = $A.get("e.force:navigateToURL");
                    var msg = 'Congratulations on signing the deal! Select OK to navigate to DELTA to complete the transaction. If you\'d like to remain in Polaris, select Cancel.';
                    urlEvent.setParams({
                        "url": 'https://kkr.appiancloud.com/suite/webapi/getDeltaLinks?salesforceId=' + recId + '&action=Get_Transaction_Profile&appId=450'
                    });
                    if (!confirm(msg)){
                        console.log('do nothing!');
                    }
                    else {
                        urlEvent.fire();
                    }
                }
                else if (response.getReturnValue() == 2){
                    console.log('Comparison Result == ' + response.getReturnValue());
                    var urlEvent = $A.get("e.force:navigateToURL");
                    var msg = 'Congratulations on signing the deal! Select OK to navigate to DELTA to complete the signed deal form. If you\'d like to remain in Polaris, select Cancel.';
                    urlEvent.setParams({
                        "url": 'https://kkr.appiancloud.com/suite/webapi/launchDeltaSourcesTaskFromExternal?action=Launch_Sources&salesforceId=' + recId + '&externalAppId=450'
                    });
                    if (!confirm(msg)){
                        console.log('do nothing!');
                    }
                    else {
                        urlEvent.fire();
                    }
                }else {
                    console.log('no pop up!')
                }
            }
        });
        $A.enqueueAction(action);
        
        action2.setParams({"get_dealid":recId});
        action2.setCallback(this,function(response2){
            var state = response2.getState();
            var result = response2.getReturnValue();
            if (state === "SUCCESS"){
                console.log('Banner Visibility == ' + response2.getReturnValue());
                if (response2.getReturnValue() == 1){
                    component.set("v.deltaFlag", 1);
                    component.set("v.deltaLink", 'https://kkr.appiancloud.com/suite/webapi/getDeltaLinks?salesforceId='+recId+'&action=Get_Transaction_Profile&appId=450');
                }
                else if (response2.getReturnValue() == 2){
                    component.set("v.deltaFlag", 2);
                    component.set("v.deltaLink", 'https://kkr.appiancloud.com/suite/webapi/launchDeltaSourcesTaskFromExternal?action=Launch_Sources&salesforceId=' + recId + '&externalAppId=450');
                } else {
                    component.set("v.deltaFlag", 0);
                    console.log('no results for banner!');
                }
            }
        });
        $A.enqueueAction(action2);
    }
})