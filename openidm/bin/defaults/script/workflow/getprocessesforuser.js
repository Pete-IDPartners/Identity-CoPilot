/*
 * Copyright 2012-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */

if (request.method !== "read") {
    throw {
        "code" : 403,
        "message" : "Access denied"
    };
}

(function () {
    var
    containsRole = function(object, items) {
        var i;
        for (i = 0; i < items.length; i++) {
            if (items[i] !== null && object !== null && items[i] === object) {
                return true;
            }
        }
        return false;
    },

    isProcessAvailableForUser = function(processAccessPolicies, processDefinition, userRoles) {
        var i,
            props,
            property,
            matches,
            requiresRole;

        for (i = 0; i < processAccessPolicies.length; i++) {
            props =  processAccessPolicies[i].propertiesCheck;
            property = props.property;
            matches = props.matches;
            requiresRole = props.requiresRole;
            // Prepend "internal/role/", if needed, for backwards compatibility
            if (requiresRole.indexOf("/") === -1) {
                requiresRole = "internal/role/" + requiresRole;
            }

            if (processDefinition[property].match(matches)) {
                if (containsRole(requiresRole, userRoles)) {
                    return true;
                }
            }
        }
        return false;
    },

    getProcessesAvailableForUser = function(processDefinitions, userRoles) {
        var processesAvailableToUser = [],
            processAccessPolicies = openidm.read("config/process/access").workflowAccess,
            processDefinition,
            i;

        for (i = 0; i < processDefinitions.length; i++) {
            processDefinition = processDefinitions[i];
            if (isProcessAvailableForUser(processAccessPolicies, processDefinition, userRoles)) {
                processesAvailableToUser.push(processDefinition);
            }
        }
        return { "processes": processesAvailableToUser.sort(function (a,b) {
                return a.name > b.name ? 1 : -1;
            })
        };
    },

    processDefinitions = openidm.query("workflow/processdefinition", {
        "_queryFilter": "true",
        "_sortKeys": "-_id"
    }).result;

    // pick the latest version of each definition where _id format is "id:version:other"
    var latestSet = {},
        latestProcessDefinitions = [];
    for (i = 0; i < processDefinitions.length; i++) {
        var latestDef = processDefinitions[i],
            idParts = latestDef["_id"].split(":"),
            latestID = idParts[0],
            latestVersion = parseInt(idParts[1], 10);
        if (latestSet[latestID]) {
            // ID already filtered, so skip this one
            continue;
        }
        for (k = 0; k < processDefinitions.length; k++) {
            idParts = processDefinitions[k]["_id"].split(":");
            if (idParts[0] === latestID && parseInt(idParts[1], 10) > latestVersion) {
                latestDef = processDefinitions[k];
                latestID = idParts[0];
                latestVersion = parseInt(idParts[1], 10);
            }
        }
        latestProcessDefinitions.push(latestDef);
        latestSet[latestID] = true;
    }

    return getProcessesAvailableForUser(latestProcessDefinitions, context.security.authorization.roles);

} ());
