/*
 * Copyright 2014-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */

/*
 * This script removes an attribute value from the existing target attribute and returns the new target attribute value
 *
 * The following variables are supplied:
 *   targetObject, sourceObject, existingTargetObject, attributeName, attributeValue
 */

var result = {
        "value" : null
    };

function removeValues(target, name, value) {
    if (target[name] != null) {
        var targetValue = target[name];
        if (targetValue instanceof Array) {
            for (var x = 0; x < value.length; x++) {
                var index = require("roles/util").genericIndexOf(targetValue, value[x]);
                if (index > -1) {
                    targetValue.splice(index, 1);
                }
            }
        } else if (targetValue instanceof Object) {
            if (targetValue.hasOwnProperty(name)) {
                delete targetValue[name];
            }
        } else {
            target[name] = null;
        }
    }
}

if (existingTargetObject !== null && existingTargetObject !== undefined) {
    removeValues(existingTargetObject, attributeName, attributeValue);
    result.value = existingTargetObject[attributeName];
}

result;
