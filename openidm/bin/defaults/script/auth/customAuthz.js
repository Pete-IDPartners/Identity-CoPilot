/*
 * Copyright 2016-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */

(function () {
    var _ = require("lib/lodash");

    exports.setProtectedAttributes = function (security) {
        var modifiedMap = {};
        Object.keys(security.authorization).forEach(function (k) {
            modifiedMap[k] = security.authorization[k];
        });

        // find all of the attributes in the managed object schema associated
        // with the current component which have been declared as isProtected: true
        modifiedMap.protectedAttributeList =
            _.chain(
                openidm.read("schema/" + modifiedMap.component).properties
            )
            .pairs()
            .map(function (property) {
                var propertyName = property[0],
                    propertySchema = property[1];
                if (propertySchema.isProtected) {
                    return propertyName;
                } else {
                    return undefined;
                }
            })
            .filter()
            .value();

        security.authorization = modifiedMap;
        return security;
    };

}());
