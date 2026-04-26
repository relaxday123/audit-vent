package com.invenaudit.dto.response;

import java.util.Map;

public record ApiErrorResponse(
        int status,
        String errorCode,
        String message,
        Map<String, String> fieldErrors,
        String timestamp,
        String path
) {
}
