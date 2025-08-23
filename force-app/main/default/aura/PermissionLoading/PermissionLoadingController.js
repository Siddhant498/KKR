({
	handleUploadFinished: function (cmp, event) {
		// Get the list of uploaded files
		var uploadedFiles = event.getParam("files");
		//alert("Files uploaded : " + uploadedFiles.length);

		var fileIds = [];

		// Get the file name
		uploadedFiles.forEach(file => fileIds.push(file.documentId));//console.log(file.documentId));
		console.log(fileIds);

		var params = {
			"uploadedFile": uploadedFiles
		};
		var action = cmp.get("c.saveBulkActionPermission");
		action.setParam("fileIds", fileIds);
		action.setCallback(this, function(response) {
			var state = response.getState();

			if (state === "SUCCESS") {
				var returnValue = response.getReturnValue();

				//response.put('rowCount', JSON.parse(returnValue.rowCount));
				//response.put('missingRowCount', JSON.parse(returnValue.missingRowCount));
				//response.put('bulkActionIds', JSON.parse(returnValue.lstBulkActionIds));

				var uploadText = JSON.parse(returnValue.rowCount) + ' rows were loaded.';
				if (JSON.parse(returnValue.missingRowCount)) {
					uploadText += ' ' + JSON.parse(returnValue.missingRowCount) + ' rows had issues because they were missing mandatory fields';
				}
				uploadText += ': ';

				console.log(returnValue.bulkActionIds);
				var lstBulkActionIds = JSON.parse(returnValue.bulkActionIds);
				var uploadLinks = [];
				lstBulkActionIds.forEach(element =>
					uploadLinks.push(element)
				);

				cmp.set("v.uploadText", uploadText);
				cmp.set("v.uploadLinks", uploadLinks);
				//cmp.set("v.searchResults", JSON.parse(returnValue.searchResults));
				//cmp.set("v.searchResultMsg", returnValue.searchResultMsg);
				//cmp.set("v.searchResultCssClass", returnValue.searchResultCssClass);
			} else {
				console.log(response.getError());
			}
			//cmp.set("v.showSpinner", false);
		});

		$A.enqueueAction(action);
	}
})