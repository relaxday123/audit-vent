package com.invenaudit.exception;

import lombok.Getter;
import org.springframework.http.HttpStatus;

import java.util.Map;

@Getter
public abstract class ApiException extends RuntimeException {

    private final HttpStatus status;
    private final String errorCode;
    private final Map<String, String> fieldErrors;

    protected ApiException(HttpStatus status, String errorCode, String message) {
        this(status, errorCode, message, null);
    }

    protected ApiException(HttpStatus status,
                           String errorCode,
                           String message,
                           Map<String, String> fieldErrors) {
        super(message);
        this.status = status;
        this.errorCode = errorCode;
        this.fieldErrors = fieldErrors == null || fieldErrors.isEmpty()
                ? null
                : Map.copyOf(fieldErrors);
    }
}
