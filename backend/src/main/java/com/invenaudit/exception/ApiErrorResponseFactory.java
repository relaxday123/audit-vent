package com.invenaudit.exception;

import com.invenaudit.dto.response.ApiErrorResponse;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;

import java.time.OffsetDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Map;

public final class ApiErrorResponseFactory {

    private ApiErrorResponseFactory() {
    }

    public static ApiErrorResponse build(HttpStatus status,
                                         String errorCode,
                                         String message,
                                         Map<String, String> fieldErrors,
                                         HttpServletRequest request) {
        return new ApiErrorResponse(
                status.value(),
                errorCode,
                ApiMessageResolver.translate(message),
                fieldErrors == null || fieldErrors.isEmpty() ? null : fieldErrors,
                OffsetDateTime.now().format(DateTimeFormatter.ISO_OFFSET_DATE_TIME),
                request != null ? request.getRequestURI() : null
        );
    }
}
