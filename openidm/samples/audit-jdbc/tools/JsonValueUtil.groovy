/*
 * Copyright 2015-2025 Ping Identity Corporation. All Rights Reserved
 *
 * This code is to be used exclusively in connection with Ping Identity
 * Corporation software or services. Ping Identity Corporation only offers
 * such software or services to legal entities who have entered into a
 * binding license agreement with Ping Identity Corporation.
 */


import static org.forgerock.json.JsonValue.json
import static org.forgerock.json.JsonValue.object

import org.forgerock.http.util.Json
import org.forgerock.json.JsonValue

public class JsonValueUtil {
    public static JsonValue fromEntries(Map.Entry<String,Object>[] entries) {
        JsonValue json = json(object());

        for (Map.Entry<String,Object> entry : entries) {
            if (entry.getKey() != null && entry.getValue() != null) {
                json.add(entry.getKey(), entry.getValue());
            }
        }

        return json;
    }

    public static JsonValue fromJsonString(String string) {
        return string != null && string.length() > 0 ? json(Json.readJson(string)) : null;
    }

    public static Boolean booleanFromString(String string) {
        try {
            return Boolean.valueOf(string);
        } catch (Exception e) {
            return Boolean.FALSE;
        }
    }
}
