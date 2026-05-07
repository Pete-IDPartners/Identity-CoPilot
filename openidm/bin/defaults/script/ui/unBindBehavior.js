/*
 * Copyright 2016-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */

 var _ = require('lib/lodash'),
     idpsPath = "managed/user/" + object._id + "/idps",
     userIdps = openidm.query(idpsPath, { '_queryFilter' : 'true' }),
     idp = false;

     if  (userIdps.result.length) {
         idp = _.find(userIdps.result, function(idp){ return idp._ref.indexOf("managed/" + request.additionalParameters.provider) === 0; });
     }

if (idp) {
    var user = openidm.read(resourcePath),
        enabledCount = 0,
        disableProvider = function() {
            //delete the data from provider
            openidm.delete(idp._ref,null);
        };

    if (!user.password) {
        if (userIdps.result.length > 1) {
            disableProvider();
        } else {
            throw {
                "code" : 400,
                "message" : "config.messages.socialProviders.cannotUnbind"
            };
        }
    } else {
        disableProvider();
    }
}
