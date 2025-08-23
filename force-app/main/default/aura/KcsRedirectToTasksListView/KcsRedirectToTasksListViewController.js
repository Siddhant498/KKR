/*({
   invoke : function(component, event, helper) {
        
       return new Promise(function(resolve, reject) {        
            
            var url = '/lightning/o/Task/list';
            
            window.open( url,  '_self' );
            resolve();
               
        });
    }
})*/

({
   invoke : function(component, event, helper) {
        
       return new Promise(function(resolve, reject) {        
            var recordId = component.get("v.recordId");
            var url;
            
            // Check the recordId format to determine the type (Task or Opportunity)
            if (recordId.startsWith('006')) { // Assuming '006' is the prefix for Opportunity records
                url = '/lightning/o/Opportunity/list';
            } else if (recordId.startsWith('00T')) { // Assuming '00T' is the prefix for Task records
                url = '/lightning/o/Task/list';
            } else {
                reject(new Error("Invalid recordId"));
                return;
            }
            
            window.open(url, '_self');
            resolve();
        });
    }
})