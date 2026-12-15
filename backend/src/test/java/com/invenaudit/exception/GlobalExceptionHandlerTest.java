package com.invenaudit.exception;

import com.invenaudit.dto.request.ProductRequest;
import com.invenaudit.dto.response.ApiErrorResponse;
import jakarta.validation.Valid;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.validation.BeanPropertyBindingResult;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.core.MethodParameter;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.servlet.resource.NoResourceFoundException;
import org.springframework.http.HttpMethod;

import java.lang.reflect.Method;

import static org.junit.jupiter.api.Assertions.*;

class GlobalExceptionHandlerTest {

    private GlobalExceptionHandler handler;
    private MockHttpServletRequest request;

    @BeforeEach
    void setUp() {
        handler = new GlobalExceptionHandler();
        request = new MockHttpServletRequest();
        request.setRequestURI("/api/v1/products");
    }

    @Test
    void handleValidationShouldReturnVietnameseFieldErrors() throws Exception {
        ProductRequest payload = new ProductRequest();
        BeanPropertyBindingResult bindingResult = new BeanPropertyBindingResult(payload, "productRequest");
        bindingResult.addError(new FieldError("productRequest", "name", "must not be blank"));
        Method method = TestController.class.getDeclaredMethod("create", ProductRequest.class);
        MethodArgumentNotValidException exception =
                new MethodArgumentNotValidException(new MethodParameter(method, 0), bindingResult);

        ResponseEntity<ApiErrorResponse> response = handler.handleValidation(exception, request);

        assertEquals(400, response.getStatusCode().value());
        assertEquals("VALIDATION_ERROR", response.getBody().errorCode());
        assertEquals("Dữ liệu gửi lên không hợp lệ.", response.getBody().message());
        assertEquals("Tên là thông tin bắt buộc.", response.getBody().fieldErrors().get("name"));
        assertEquals("/api/v1/products", response.getBody().path());
    }

    @Test
    void handleDataIntegrityViolationShouldReturnConflictResponse() {
        DataIntegrityViolationException exception = new DataIntegrityViolationException(
                "duplicate key",
                new RuntimeException("Detail: Key (tenant_id, barcode)=(1, 123) already exists.")
        );

        ResponseEntity<ApiErrorResponse> response =
                handler.handleDataIntegrityViolation(exception, request);

        assertEquals(409, response.getStatusCode().value());
        assertEquals("PRODUCT_BARCODE_DUPLICATE", response.getBody().errorCode());
        assertEquals("Mã vạch đã tồn tại trong hệ thống.", response.getBody().message());
        assertEquals("Mã vạch đã tồn tại trong hệ thống.", response.getBody().fieldErrors().get("barcode"));
        assertNotNull(response.getBody().timestamp());
    }

    @Test
    void apiMessageResolverShouldTranslateDynamicBusinessMessages() {
        assertEquals(
                "Đơn hàng vượt quá hạn mức công nợ của khách hàng. Công nợ hiện tại: 100, hạn mức: 200, đơn này làm tăng thêm: 150",
                ApiMessageResolver.translate(
                        "Order exceeds customer debt limit. Current: 100, limit: 200, this order adds: 150"
                )
        );
        assertEquals(
                "Sản phẩm không đủ tồn kho: 'Bánh quy'. Tồn hiện có: 3, số lượng yêu cầu: 5",
                ApiMessageResolver.translate(
                        "Insufficient stock for product 'Bánh quy'. Available: 3, Requested: 5"
                )
        );
    }

    @Test
    void handleMessageNotReadableShouldReturn400WithInvalidBodyCode() {
        // Simulates mobile sending warehouseId as a string instead of Long
        HttpMessageNotReadableException ex = new HttpMessageNotReadableException(
                "JSON parse error: Cannot deserialize value of type `Long` from String"
        );
        request.setRequestURI("/api/v1/audit-sessions");

        ResponseEntity<ApiErrorResponse> response = handler.handleMessageNotReadable(ex, request);

        assertEquals(400, response.getStatusCode().value());
        assertEquals("INVALID_REQUEST_BODY", response.getBody().errorCode());
        assertNotNull(response.getBody().message());
        assertNull(response.getBody().fieldErrors());
    }

    @Test
    void handleTypeMismatchShouldReturn400WithFieldError() throws Exception {
        Method method = TestController.class.getDeclaredMethod("create", ProductRequest.class);
        MethodParameter param = new MethodParameter(method, 0);
        MethodArgumentTypeMismatchException ex = new MethodArgumentTypeMismatchException(
                "not-a-uuid", Long.class, "warehouseId", param, null
        );
        request.setRequestURI("/api/v1/audit-sessions");

        ResponseEntity<ApiErrorResponse> response = handler.handleTypeMismatch(ex, request);

        assertEquals(400, response.getStatusCode().value());
        assertEquals("TYPE_MISMATCH", response.getBody().errorCode());
        assertNotNull(response.getBody().fieldErrors());
        assertTrue(response.getBody().fieldErrors().containsKey("warehouseId"));
    }

    @Test
    void handleNoResourceFoundShouldReturn404() {
        NoResourceFoundException ex = new NoResourceFoundException(
                HttpMethod.GET, "/api/v1/nonexistent"
        );
        request.setRequestURI("/api/v1/nonexistent");

        ResponseEntity<ApiErrorResponse> response = handler.handleNoResourceFound(ex, request);

        assertEquals(404, response.getStatusCode().value());
        assertEquals("RESOURCE_NOT_FOUND", response.getBody().errorCode());
        assertNull(response.getBody().fieldErrors());
    }

    private static class TestController {
        @SuppressWarnings("unused")
        public void create(@Valid @RequestBody ProductRequest request) {
        }
    }
}
