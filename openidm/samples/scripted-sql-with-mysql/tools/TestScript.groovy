/*
 * Copyright 2015-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */
package org.forgerock.openicf.connectors.hrdb

import java.sql.Connection

import groovy.sql.Sql
import org.forgerock.openicf.connectors.groovy.OperationType
import org.forgerock.openicf.connectors.scriptedsql.ScriptedSQLConfiguration
import org.identityconnectors.common.logging.Log

/**
 * Built-in accessible objects
 **/

// OperationType is TEST for this script
def operation = operation as OperationType

// The configuration class created specifically for this connector
def configuration = configuration as ScriptedSQLConfiguration

// Default logging facility
def log = log as Log

/**
 * Script action - Customizable
 *
 * The purpose of Test is to test the connection to the external source to ensure the
 * other actions can succeed.
 *
 * Throw an exception if the test fails
 **/

log.info("Entering {0} Script", operation)

def connection = new Sql(connection as Connection)

// if the database connection isn't properly established this query will result in an error.
// Errors thrown here will prevent the connector from being enabled.
connection.execute("show databases")

