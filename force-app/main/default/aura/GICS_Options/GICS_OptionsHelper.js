({
	variable1: 0,
	  
	setupComponentAttribute: function(component, event, helper) {
		console.log('setupComponentAttribute');
		var action = component.get('c.getSelectOptionsTrees');
		var action2 = component.get('c.getGICSDisplayLabel');

		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var attribute = response.getReturnValue();
				helper.sortGICSList(attribute);
				component.set('v.selectOptions', attribute);
				helper.setupOptions(component, helper);
				var selectedFilter = component.get('v.selectedFilter');
				if (selectedFilter != null && selectedFilter != undefined && selectedFilter != '') {
					var tabId = component.get("v.entityId") + "modal-tab-0";
					var treeId = component.get("v.entityId") + "tree-" + tabId;
					var matchesId = component.get("v.entityId") + "matches-" + tabId;
					var filterVal =jQuery("#"+component.get("v.entityId")+"filter-" + component.get("v.entityId") + "modal-tab-0");
					filterVal.val(selectedFilter);

					this.resetTree(component,treeId, matchesId);
					this.filterTree(component, treeId, matchesId, selectedFilter);
				}
			} else {
				component.set('v.selectOptions', null);
			}
		});
		$A.enqueueAction(action);
	},

	setupOptions: function(component, helper) {
		this.variable1++;
		console.log('Start Options Setup');
		component.set('v.loaded',true);

		let preselectedOptions = component.get("v.selectedOptions");
		let selectOptions = component.get("v.selectOptions");
		console.log(selectOptions);
		helper.clearTabs(component, "options-tabsNavContainer", component.get("v.entityId")+"options-tabsContainer");
		helper.createTabs(component, "options-tabsNavContainer", component.get("v.entityId")+"options-tabsContainer", selectOptions);

		if(preselectedOptions != null){
			helper.updateCheckboxes(component, component.get("v.entityId")+"options-tabsContainer",preselectedOptions);
			console.log('Checkboxes Updated!');
		}
		if (this.variable1 == 2) {
			var xnOptionsEvent = component.getEvent("xnOptionsEvent");

			xnOptionsEvent.setParams({
				"eventType": "GIGSLoaded",
			});
			xnOptionsEvent.fire();
		}

	},

	clearTabs: function(component, navListId, tabContainerId) {
		if(!jQuery){
			console.log('Hello bug1');
			return;
		}
		console.log('clearing tabs');
		console.info(jQuery("#" + tabContainerId));
		var tabsDiv = jQuery("#" + tabContainerId);
		tabsDiv.empty();

		var navListHtml =
			"<ul id=\"" + navListId + "\" class=\"slds-tabs--default__nav\" role=\"tablist\">" +
			"</ul>";

		tabsDiv.append(navListHtml);
	},

	sortGICSList: function(selectOptions) {
		var counterInt = 0;
		// for(let key in selectOptions) {
		// 	var actualList = selectOptions[key];
		// 	for(let key in actualList) {
		// 		if (actualList[key].Level == 1) {
		// 			counterInt = key;
		// 		}
		// 		console.log(counterInt);
		// 		console.log(actualList[key].Level);
		// 	}			
		// }
	},

	createTabs: function(component, navListId, tabContainerId, optionGroups) {
		if(!jQuery){
			console.log('Hello bug2');
			return;
		}

		// console.log('building tabs');

		var modalHelper = this;
		var tabsDiv = jQuery("#" + tabContainerId);
		console.info(jQuery('.bodyWrapper'));
		console.info(tabsDiv);


		jQuery.each(optionGroups, function(index, optionGroup) {
			console.log('building tabs');
			try {
				var shown = "slds-show";

				if (index > 0) {
					shown = "slds-hide";
				}

				var tabId = component.get("v.entityId") + "modal-tab-" + index.toString();
				var tabLabelId = "nav-a-" + tabId;
				var treeId = component.get("v.entityId") + "tree-" + tabId;
				var filterId = component.get("v.entityId") + "filter-" + tabId;
				var matchesId = component.get("v.entityId") + "matches-" + tabId;
				var tabHtml =
					"<div id=\"" + tabId + "\" class=\"slds-tabs--default__content " + shown + "\" role=\"tabpanel\" aria-labelledby=\"" + tabLabelId + "\" >" +
					"<div class=\"helptext\">" +
						"<ul>"+
							"<p><li>GICS is an industry taxonomy used to classify each company at the Sub-Industry level according to its principal business activity. MSCI and S&P Dow Jones Indices use revenues as a key factor in determining a firm’s principal business activity.</li></p>"+
							"<br>"+
                    		"<li><i><b>Note:</b> Please refer to CapIQ or Bloomberg if you're not sure what the GICS Code should be. For more information, please click <a href=\"https://www.spglobal.com/marketintelligence/en/documents/112727-gics-mapbook_2018_v3_letter_digitalspreads.pdf\" target=\"_blank\">here.</a></i></li>"+
							"<br>"+
                    	"</ul>"+
					"</div>" +
					"<div class=\"filterInput\">" +
					"<input type=\"text\" id=\"" + filterId + "\" class=\"slds-input\" placeholder=\"🔍  Find " + optionGroup.Name + "\" />" +
					"</div>" +
					"<div id=\"" + matchesId + "\" class=\"matchesText\">" + "Start typing to filter options..." + "</div>" +
					"<div class=\"treeWrapper\">" +
					"<ul id=\"" + treeId + "\" class=\"slds-tree treeContainer\" role=\"tree\">" +
					"</ul>" +
					"</div>" +
					"</div>";



				tabsDiv.append(tabHtml);
				console.info(tabsDiv.html());
				modalHelper.createTree(component, treeId, optionGroup.Options);

				var typeTimer;
				var filterInput = jQuery("#" + filterId);
				console.info(filterInput);
				filterInput.keyup(function () {
					clearTimeout(typeTimer);
					typeTimer = setTimeout(function () {
						modalHelper.resetTree(component,treeId, matchesId);
						modalHelper.filterTree(component, treeId, matchesId, filterInput.val());
					}, 500);
				});
			} catch(e){
				console.log(e);
			}
		});

	},

	createTree: function(component, treeId, treeRootElements) {
		var modalHelper = this;
		console.log('Building tree');
		var industry = component.get('v.Industry');
		var gicsIndustryList = [];
		var IndustryObject = [
			{name : "Consumer", GICSIndustries: ["Consumer Discretionary", "Consumer Staples"]},
			{name : "Retail", GICSIndustries: ["Consumer Discretionary", "Consumer Staples"]},
			{name : "Energy", GICSIndustries: ["Energy"]},
			{name : "FIG", GICSIndustries: ["Financials"]},
			{name : "Healthcare", GICSIndustries: ["Health Care"]},
			{name : "Industrial", GICSIndustries: ["Industrials", "Materials"]},
			{name : "Infrastructure", GICSIndustries: ["Utilities"]},
			{name : "Real Estate", GICSIndustries: ["Real Estate"]},
			{name : "TMT", GICSIndustries: ["Information Technology", "Communication Services"]}
		  ];

		for (let key in IndustryObject) {
			console.log(IndustryObject[key].name);
			console.log(industry);
			if (IndustryObject[key].name == industry){
				gicsIndustryList = IndustryObject[key].GICSIndustries;
			}
		}
		console.log(gicsIndustryList);
		var rootOne = [];
		var newList = [];
		var sortList = [];
		jQuery.each(treeRootElements, function(index, root) {
			if(root.Level == 1) {
				rootOne.push(root);
			}			
		});
		console.log(rootOne);
		jQuery.each(rootOne, function(index, root) {
			console.log(root.Name);
			if(gicsIndustryList.includes(root.Name)) {
				sortList.push(root);
			} else {
				newList.push(root);
			}			
		});
		console.log(sortList);
		var newSortedList = [];
		for (let key2 in gicsIndustryList) {
			for (let key in sortList) {
				if (sortList[key].Name == gicsIndustryList[key2]) {
					console.log('<><><><><><><>');
					newSortedList.push(sortList[key]);
					console.log('<><><><><><><>');
				}
			}
		}
		console.log(newSortedList);
		console.log(sortList);
		for (let key in newSortedList) {
			newList.splice(key, 0, newSortedList[key]);
		}

		jQuery.each(newList, function(index, root) {
			if(root.Level == 1) {
				modalHelper.addTreeElements(component, treeId, root);
			}
		});
	},

	addTreeElements: function(component, listId, treeNode) {
		var modalHelper = this;
		var nodeId = component.get("v.entityId") + "li-" + treeNode.Code;
		var divId = component.get("v.entityId") + "div-" + treeNode.Code;
		var expId = component.get("v.entityId") + "exp-" + treeNode.Code;
		var displayId = component.get("v.entityId") + "disp-" + treeNode.Code;
		var chkId = component.get("v.entityId") + "chk-" + treeNode.Code;
		// fixme Test treeNode.Label => treeNode.Name
		var nodeHtml =
			"<li id=\"" + nodeId + "\" role=\"treeitem\" aria-expanded=\"false\" aria-level=\"" + treeNode.Level + "\">" +
			"<div id=\"" + divId +"\" class=\"slds-tree__item treeItem\">" +
			"<span id=\"" + expId + "\" class=\"expandCollapse\">●</span>" +
			"<div id=\"" + displayId +"\" class=\"treeNode\">" + treeNode.Label + "</div>";


		if (!treeNode.HasChildren) {
			nodeHtml +=
				"<div class=\"checkbox\">" +
				"<span class=\"slds-checkbox\">" +
				"<input type=\"checkbox\" class=\"chbox\" name=\"options\" id=\"" + chkId + "\" value=\"" + treeNode.Code + "\" />" +
				"<label class=\"slds-checkbox__label\" for=\"" + chkId + "\" >" +
				"<span class=\"slds-checkbox--faux\"></span>" +
				"<span class=\"slds-form-element__label\"></span>" +
				"</label>" +
				"</span>" +
				"</div>";
		}

		nodeHtml +=
			"</div>" +
			"</li>";


		var listGroup = jQuery("#" + listId);
		listGroup.append(nodeHtml);

		var checkbox = jQuery("#" + chkId);
		checkbox.click(function() {
			var selectedUno = chkId.replace('chk-','');
			var selected = selectedUno.replace(component.get("v.entityId"), '');
			if (jQuery(".chbox").is(':checked') == false) {
				var tabId = component.get("v.entityId") + "modal-tab-0";
				var treeId = component.get("v.entityId") + "tree-" + tabId;
				var matchesId = component.get("v.entityId") + "matches-" + tabId;
				var filterVal =jQuery("#"+component.get("v.entityId")+"filter-" + component.get("v.entityId") + "modal-tab-0");
				filterVal.val('');


				modalHelper.resetTree(component,treeId, matchesId);
				modalHelper.filterTree(component, treeId, matchesId, '');
			} else {
				var tabId = component.get("v.entityId") + "modal-tab-0";
				var treeId = component.get("v.entityId") + "tree-" + tabId;
				var matchesId = component.get("v.entityId") + "matches-" + tabId;
				var filterVal =jQuery("#"+component.get("v.entityId")+"filter-" + component.get("v.entityId") + "modal-tab-0");
				var action2 = component.get('c.getGICSDisplayLabel');
				action2.setParams({
					GICSID : selected
				});
				action2.setCallback(this, function(response) {
					var state = response.getState();
					if (state === "SUCCESS") {
						var attribute = response.getReturnValue();
						if (attribute != null && attribute != undefined && attribute != '') {
							var tabId = component.get("v.entityId") + "modal-tab-0";
							var treeId = component.get("v.entityId") + "tree-" + tabId;
							var matchesId = component.get("v.entityId") + "matches-" + tabId;
							var filterVal =jQuery("#"+component.get("v.entityId")+"filter-" + component.get("v.entityId") + "modal-tab-0");
							filterVal.val(attribute);
							modalHelper.resetTree(component,treeId, matchesId);
							modalHelper.filterTree(component, treeId, matchesId, attribute);
						}
					}
				});
				$A.enqueueAction(action2);

			}
			var xnOptionsEvent = component.getEvent("xnOptionsEvent");
			console.log(selected);
			xnOptionsEvent.setParams({
				"selectedElement": String(selected),
				"eventType": "ButtonClick",
				"checked": jQuery(".chbox").is(':checked')
			});
			xnOptionsEvent.fire();
			jQuery(".chbox").not(this).prop('checked', false);
		});

		var displayDiv = jQuery("#" + displayId);
		displayDiv.click(function() {
			var checkbox = jQuery("#" + chkId);
			checkbox.click();
		});
		if (treeNode.HasChildren) {

			var childListId = component.get("v.entityId") + "ul-" + treeNode.Code;
			var childrenHtmlWrapper =
				"<ul id=\"" + childListId + "\" class=\"slds-is-collapsed\" role=\"group\">" +
				"</ul>";

			var nodeElement = jQuery("#" + nodeId);
			nodeElement.append(childrenHtmlWrapper);

			var expandCollapse = jQuery("#" + expId);
			expandCollapse.text("►");
			expandCollapse.click(function() {
				modalHelper.toggleChildren(component, expId, nodeId, childListId);
			});

			jQuery.each(treeNode.Children, function(index, value) {
				modalHelper.addTreeElements(component, childListId, value);
			});
		}
	},

	toggleChildren: function(component, expandCollapseId, nodeId, childListId) {
		var node = jQuery("#" + nodeId);
		node.attr("aria-expanded", function(index, attr) {
			return attr === "true" ? "false" : "true";
		});

		var childList = jQuery("#" + childListId);
		childList.toggleClass("slds-is-collapsed slds-is-expanded");

		var expandCollapse = jQuery("#" + expandCollapseId);
		if (expandCollapse.text().includes("►")) {
			expandCollapse.text("▼");
		} else if (expandCollapse.text().includes("▼")) {
			expandCollapse.text("►");
		} else {
			expandCollapse.text("●");
		}
	},

	resetTree: function(component, treeId, matchesId) {
		console.log('Reset Tree Called');
		var tree = jQuery("#" + treeId);

		var allChildren = tree.find("div.treeNode");
		jQuery.each(allChildren, function(index, child) {
			var child = jQuery(child);
			var cleanText = jQuery(child).text();
			var highlightStart = "<mark>";
			var highlightEnd = "</mark>";

			cleanText = cleanText.replace(highlightStart, "");
			cleanText = cleanText.replace(highlightEnd, "");
			child.html(cleanText);

			var childTreeItem = child.parent();
			childTreeItem.removeClass("hidden");
			childTreeItem.removeClass("shown");
		});

		var childLists = tree.find("ul");
		jQuery.each(childLists, function(index, childList) {
			var list = jQuery(childList);
			if (list.hasClass("slds-is-expanded")) {
				var treeItem = list.prev("div.slds-tree__item");
				var expCollapse = jQuery(treeItem).find("span.expandCollapse");
				jQuery(expCollapse).click();
			}
		});

		var treeWrapper = tree.parent("div.treeWrapper");
		treeWrapper.animate({ scrollTop: 0 }, 200);

		var matchesDiv = jQuery("#" + matchesId);
		matchesDiv.text("Start typing to filter options...");
	},

	filterTree: function(component, treeId, matchesId, searchText) {
		if (searchText.length > 0) {
			var tree = jQuery("#" + treeId);
			var allChildren = tree.find("div.treeNode");
			console.log(searchText.value);
			if (searchText.value != '') {
				searchText = searchText.replace('(', '\\(').replace(')', '\\)');
			}
			console.log('searchText: ' + searchText);
			var regex = new RegExp(searchText, "gim");

			var matchCount = 0;
			jQuery.each(allChildren, function(index, child) {
				var child = jQuery(child);
				var childText = child.text();
				var childTreeItem = child.parent();
				if (regex.test(childText)) {
					var newHtml = childText.replace(regex, function(matched) {
						return "<mark>" + matched + "</mark>";
					});

					matchCount++;
					child.html(newHtml);

					childTreeItem.removeClass("hidden");
					childTreeItem.addClass("shown");

					var parentLists = child.parentsUntil("#" + treeId, "ul");
					jQuery.each(parentLists, function(index, parentList) {
						var list = jQuery(parentList);
						var treeItem = list.prev("div.slds-tree__item");

						if (list.hasClass("slds-is-collapsed")) {
							var expCollapse = jQuery(treeItem).find("span.expandCollapse");
							jQuery(expCollapse).click();
						}
					});

				} else {
					childTreeItem.addClass("hidden");
				}
			});

			var matchesDiv = jQuery("#" + matchesId);
			matchesDiv.text("Found " + matchCount + " options matching \"" + searchText + "\"");
		}
	},

	updateCheckboxes: function(component, tabContainerId, selected) {
		var modalHelper = this;
		var selectedSet = new Set();
		jQuery.each(selected, function(index, value) {
			if (!selectedSet.has(value)) {
				selectedSet.add(value);
			}
		});

		jQuery("#" + tabContainerId + " input.slds-input[type=text]").val("");

		var childTrees = jQuery("#" + tabContainerId + " ul.treeContainer");
		jQuery.each(childTrees,  function(index, childTree) {
			var treeContainer = jQuery(childTree);
			var treeContainerId = treeContainer.prop("id");

			var treeWrapper = treeContainer.parent("div.treeWrapper");
			var matchesDiv = treeWrapper.prev("div.matchesText");
			var matchesDivId = matchesDiv.prop("id");
			modalHelper.resetTree(component, treeContainerId, matchesDivId);

		});
		jQuery("#" + tabContainerId + " input[type='checkbox']").each(function(index, checkbox) {
			if (selectedSet.has(checkbox.value)) {

				var cb = jQuery(checkbox);
				cb.prop("checked", true);
				var parents = cb.parentsUntil("ul.treeContainer", "ul");
				jQuery.each(parents, function(index, parentList) {
					var list = jQuery(parentList);
					if (list.hasClass("slds-is-collapsed")) {
						var treeItem = list.siblings("div.slds-tree__item");
						var expCollapse = jQuery(treeItem).find("span.expandCollapse");
						jQuery(expCollapse).click();
					}
				});
			} else {
				jQuery(checkbox).prop("checked", false);
			}
		});
	}
})