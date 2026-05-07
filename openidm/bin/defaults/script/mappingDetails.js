/*
 * Copyright 2014-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */
(function (mapping) {

    var _ = require('lib/lodash'),
        syncConfig = openidm.read("config/sync"),
        recon,
        mappingRecon;

    if (!syncConfig) {
        syncConfig = { "mappings": [] };
        openidm.create("config", "sync", syncConfig);
    }

    if (syncConfig.mappings) {
        recon = openidm.read("recon");

        if (recon) {
            _.each(syncConfig.mappings, function (m) {
                if (!mapping || mapping === m.name) {
                    //this takes advantage of the fact that the reconciliations map is in reverse chronilogical order
                    //Grab the first full recon for the UI.
                    _.forEachRight(recon.reconciliations, function (r) {
                        if (r.mapping === m.name && !m.recon && _.isUndefined(r.parameters.sourceIds)) {
                            m.recon = r;
                        }
                    });
                }
            });
        }
    }

    return syncConfig;
}(
    request.additionalParameters.mapping
));
