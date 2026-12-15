package com.invenaudit.exception;

import com.invenaudit.dto.response.ApiErrorResponse;
import jakarta.servlet.http.HttpServletRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.servlet.resource.NoResourceFoundException;

import java.util.LinkedHashMap;
import java.util.Map;

@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    @ExceptionHandler(ApiException.class)
    public ResponseEntity<ApiErrorResponse> handleApiException(ApiException ex, HttpServletRequest request) {
        log.warn("API exception on {} {}: {} - {}", request.getMethod(), request.getRequestURI(),
                ex.getErrorCode(), ex.getMessage());
        ApiErrorResponse body = ApiErrorResponseFactory.build(
                ex.getStatus(),
                ex.getErrorCode(),
                ex.getMessage(),
                ex.getFieldErrors(),
                request
        );
        return ResponseEntity.status(ex.getStatus()).body(body);
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<ApiErrorResponse> handleDataIntegrityViolation(DataIntegrityViolationException ex,
                                                                         HttpServletRequest request) {
        log.warn("Data integrity violation on {} {}: {}", request.getMethod(), request.getRequestURI(),
                findMostSpecificMessage(ex));
        ApiMessageResolver.ErrorDescriptor descriptor =
                ApiMessageResolver.resolveDataIntegrityViolation(findMostSpecificMessage(ex));

        ApiErrorResponse body = ApiErrorResponseFactory.build(
                HttpStatus.CONFLICT,
                descriptor.errorCode(),
                descriptor.message(),
                descriptor.fieldErrors(),
                request
        );
        return ResponseEntity.status(HttpStatus.CONFLICT).body(body);
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ApiErrorResponse> handleValidation(MethodArgumentNotValidException ex,
                                                             HttpServletRequest request) {
        Map<String, String> fieldErrors = new LinkedHashMap<>();
        for (FieldError fieldError : ex.getBindingResult().getFieldErrors()) {
            fieldErrors.put(
                    fieldError.getField(),
                    ApiMessageResolver.resolveValidationMessage(fieldError.getField(), fieldError.getDefaultMessage())
            );
        }

        log.warn("Validation error on {} {}: {}", request.getMethod(), request.getRequestURI(), fieldErrors);

        ApiErrorResponse body = ApiErrorResponseFactory.build(
                HttpStatus.BAD_REQUEST,
                "VALIDATION_ERROR",
                "Dữ liệu gửi lên không hợp lệ.",
                fieldErrors,
                request
        );
        return ResponseEntity.badRequest().body(body);
    }

    /**
     * Handles malformed JSON or type-mismatch in request body deserialization.
     * Example: mobile sends warehouseId as a string name instead of a Long ID.
     * Without this handler the generic Exception handler returns HTTP 500.
     */
    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<ApiErrorResponse> handleMessageNotReadable(HttpMessageNotReadableException ex,
                                                                     HttpServletRequest request) {
        log.warn("Unreadable request body on {} {}: {}", request.getMethod(), request.getRequestURI(),
                ex.getMessage());
        ApiErrorResponse body = ApiErrorResponseFactory.build(
                HttpStatus.BAD_REQUEST,
                "INVALID_REQUEST_BODY",
                "Dữ liệu gửi lên không đúng định dạng. Vui lòng kiểm tra lại.",
                null,
                request
        );
        return ResponseEntity.badRequest().body(body);
    }

    /**
     * Handles path/query variable type mismatches (e.g. non-UUID audit session id).
     * Without this handler the generic Exception handler returns HTTP 500.
     */
    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ResponseEntity<ApiErrorResponse> handleTypeMismatch(MethodArgumentTypeMismatchException ex,
                                                               HttpServletRequest request) {
        String paramName = ex.getName();
        String expectedType = ex.getRequiredType() != null ? ex.getRequiredType().getSimpleName() : "unknown";
        log.warn("Type mismatch on {} {}: param '{}' expected {}", request.getMethod(),
                request.getRequestURI(), paramName, expectedType);

        Map<String, String> fieldErrors = new LinkedHashMap<>();
        fieldErrors.put(paramName, "Giá trị không hợp lệ, yêu cầu kiểu " + expectedType + ".");

        ApiErrorResponse body = ApiErrorResponseFactory.build(
                HttpStatus.BAD_REQUEST,
                "TYPE_MISMATCH",
                "Tham số không đúng kiểu dữ liệu.",
                fieldErrors,
                request
        );
        return ResponseEntity.badRequest().body(body);
    }

    /**
     * Handles requests to non-existent routes (Spring Boot 3.x raises NoResourceFoundException
     * instead of the older NoHandlerFoundException for static resource paths).
     */
    @ExceptionHandler(NoResourceFoundException.class)
    public ResponseEntity<ApiErrorResponse> handleNoResourceFound(NoResourceFoundException ex,
                                                                  HttpServletRequest request) {
        log.warn("No resource found: {} {}", request.getMethod(), request.getRequestURI());
        ApiErrorResponse body = ApiErrorResponseFactory.build(
                HttpStatus.NOT_FOUND,
                "RESOURCE_NOT_FOUND",
                "Không tìm thấy tài nguyên yêu cầu.",
                null,
                request
        );
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(body);
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ApiErrorResponse> handleUnexpectedException(Exception ex, HttpServletRequest request) {
        log.error("Unexpected error while processing request {}", request.getRequestURI(), ex);

        ApiErrorResponse body = ApiErrorResponseFactory.build(
                HttpStatus.INTERNAL_SERVER_ERROR,
                "INTERNAL_SERVER_ERROR",
                "Đã xảy ra lỗi hệ thống. Vui lòng thử lại sau.",
                null,
                request
        );
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(body);
    }

    private String findMostSpecificMessage(Throwable throwable) {
        Throwable current = throwable;
        while (current.getCause() != null) {
            current = current.getCause();
        }
        return current.getMessage() != null ? current.getMessage() : throwable.getMessage();
    }
}
