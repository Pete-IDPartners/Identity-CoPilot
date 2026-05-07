/*
 * Copyright 2011-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */

// Jscript example for the "result" script that deals with the recon stats. See:
// https://pingidentity.atlassian.net/wiki/spaces/openidm/pages/872940645/Reconciliation+reports
// First build the HTML body with the recon statistics
// Then use the external email service to email the report
// 3 objects are passed to the script:
//
// global: contains general information about reconciliation (mapping name,
// recon id, start date, end date)
//
// source: contains detailed information about source system processing
// (system name, start date, end date, duration, situations/entries)
//
// target: contains detailed information about target system processing
// (system name, start date, end date, duration, situations/entries)

/*global global,source,target */

var email = {
        //UPDATE THESE VALUES
        from : "openidm@example.com",
        to : "idmadmin1@example.com",
        cc : "idmadmin2@example.com,idmadmin3@example.com",
        subject : "Recon stats for " + global.mappingName,
        type : "text/html"
    },
    template,
    Handlebars;

// if there is a configuration found, assume that it has been properly configured
if (openidm.read("config/external.email")) {

    source.durationMinutes = Math.floor(source.duration / 60.0) / 1000;
    source.entryListDurationSeconds = Math.floor(source.entryListDuration * 1000.0 / 1000) / 1000;

    target.durationMinutes = Math.floor(target.duration / 60.0) / 1000;
    target.entryListDurationSeconds = Math.floor(target.entryListDuration * 1000.0 / 1000) / 1000.0;

    Handlebars = require("lib/handlebars");

    email.body = new Packages.org.mozilla.javascript.Synchronizer(function() {
            template = Handlebars.compile(readFile(identityServer.getProjectLocation() + "/script/reconStatTemplate.html"));
            return template({
                "global": global,
                "source": source,
                "target": target
            });
        }, Handlebars)();

    openidm.action("external/email", "send", email);

} else {
    console.log("Email service not configured; report not generated. ");
}
