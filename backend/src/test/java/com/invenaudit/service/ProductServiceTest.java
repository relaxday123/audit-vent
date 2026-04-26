package com.invenaudit.service;

import com.invenaudit.dto.request.ProductRequest;
import com.invenaudit.entity.Product;
import com.invenaudit.entity.Tenant;
import com.invenaudit.entity.User;
import com.invenaudit.exception.ConflictException;
import com.invenaudit.repository.CategoryRepository;
import com.invenaudit.repository.ProductRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ProductServiceTest {

    @Mock
    private ProductRepository productRepository;

    @Mock
    private CategoryRepository categoryRepository;

    private ProductService productService;

    @BeforeEach
    void setUp() {
        productService = new ProductService(productRepository, categoryRepository);
    }

    @Test
    void createProductShouldRejectDuplicateBarcode() {
        ProductRequest request = baseRequest();
        request.setBarcode("123");

        when(productRepository.findByTenantIdAndBarcodeAndIsDeletedFalse(1L, "123"))
                .thenReturn(Optional.of(Product.builder().id(10L).build()));

        ConflictException exception = assertThrows(
                ConflictException.class,
                () -> productService.createProduct(request, tenant(), user())
        );

        assertEquals("PRODUCT_BARCODE_DUPLICATE", exception.getErrorCode());
        assertEquals("Mã vạch đã tồn tại trong hệ thống.", exception.getMessage());
        assertEquals("Mã vạch đã tồn tại trong hệ thống.", exception.getFieldErrors().get("barcode"));
        verifyNoInteractions(categoryRepository);
    }

    @Test
    void createProductShouldRejectDuplicateSku() {
        ProductRequest request = baseRequest();
        request.setSku("SKU-001");

        when(productRepository.findByTenantIdAndSkuAndIsDeletedFalse(1L, "SKU-001"))
                .thenReturn(Optional.of(Product.builder().id(11L).build()));

        ConflictException exception = assertThrows(
                ConflictException.class,
                () -> productService.createProduct(request, tenant(), user())
        );

        assertEquals("PRODUCT_SKU_DUPLICATE", exception.getErrorCode());
        assertEquals("SKU đã tồn tại trong hệ thống.", exception.getMessage());
        assertEquals("SKU đã tồn tại trong hệ thống.", exception.getFieldErrors().get("sku"));
    }

    @Test
    void updateProductShouldRejectDuplicateBarcodeFromAnotherProduct() {
        UUID externalId = UUID.randomUUID();
        Product existing = Product.builder()
                .id(20L)
                .externalId(externalId)
                .tenant(tenant())
                .name("Sản phẩm A")
                .baseUnit("pcs")
                .build();
        Product duplicate = Product.builder().id(99L).build();

        ProductRequest request = baseRequest();
        request.setBarcode("999");

        when(productRepository.findByExternalId(externalId)).thenReturn(Optional.of(existing));
        when(productRepository.findByTenantIdAndBarcodeAndIsDeletedFalse(1L, "999"))
                .thenReturn(Optional.of(duplicate));

        ConflictException exception = assertThrows(
                ConflictException.class,
                () -> productService.updateProduct(externalId, request)
        );

        assertEquals("PRODUCT_BARCODE_DUPLICATE", exception.getErrorCode());
        verify(productRepository).findByExternalId(externalId);
        verify(productRepository).findByTenantIdAndBarcodeAndIsDeletedFalse(1L, "999");
    }

    private ProductRequest baseRequest() {
        ProductRequest request = new ProductRequest();
        request.setName("Sản phẩm");
        request.setBaseUnit("pcs");
        return request;
    }

    private Tenant tenant() {
        return Tenant.builder().id(1L).name("Tenant").build();
    }

    private User user() {
        return User.builder()
                .id(1L)
                .tenant(tenant())
                .email("admin@invenaudit.com")
                .passwordHash("secret")
                .fullName("Admin")
                .build();
    }
}
