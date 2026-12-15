package com.invenaudit.service;

import com.invenaudit.dto.request.ProductRequest;
import com.invenaudit.dto.response.ProductResponse;
import com.invenaudit.entity.Category;
import com.invenaudit.entity.Product;
import com.invenaudit.entity.ProductPrice;
import com.invenaudit.entity.PriceTier;
import com.invenaudit.entity.Tenant;
import com.invenaudit.entity.User;
import com.invenaudit.exception.BadRequestException;
import com.invenaudit.exception.ConflictException;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.CategoryRepository;
import com.invenaudit.repository.InventoryItemRepository;
import com.invenaudit.repository.ProductPriceRepository;
import com.invenaudit.repository.ProductRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ProductService {

    private final ProductRepository productRepository;
    private final ProductPriceRepository productPriceRepository;
    private final CategoryRepository categoryRepository;
    private final InventoryItemRepository inventoryItemRepository;

    @Transactional(readOnly = true)
    public Page<ProductResponse> getProducts(Long tenantId, Pageable pageable) {
        return productRepository.findByTenantIdAndIsDeletedFalse(tenantId, pageable)
                .map(this::toResponseWithStock);
    }

    @Transactional(readOnly = true)
    public ProductResponse getByBarcode(Long tenantId, String barcode) {
        Product product = productRepository.findByTenantIdAndBarcodeAndIsDeletedFalse(tenantId, barcode)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found with barcode: " + barcode));
        return toResponseWithStock(product);
    }

    @Transactional(readOnly = true)
    public ProductResponse getProductById(Long tenantId, UUID externalId) {
        Product product = productRepository.findByExternalId(externalId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));
        if (!product.getTenant().getId().equals(tenantId)) {
            throw new ResourceNotFoundException("Product not found");
        }
        return toResponseWithStock(product);
    }

    @Transactional
    public ProductResponse createProduct(ProductRequest request, Tenant tenant, User createdBy) {
        Category category = null;
        if (request.getCategoryId() != null) {
            category = categoryRepository.findById(request.getCategoryId())
                    .orElseThrow(() -> new BadRequestException("Category not found"));
        }

        String barcode = normalizeValue(request.getBarcode());
        String sku = normalizeValue(request.getSku());
        validateDuplicateFields(tenant.getId(), barcode, sku, null);

        Product product = Product.builder()
                .tenant(tenant)
                .category(category)
                .barcode(barcode)
                .sku(sku)
                .name(request.getName())
                .description(request.getDescription())
                .baseUnit(request.getBaseUnit())
                .costPrice(request.getCostPrice())
                .salePrice(request.getSalePrice())
                .minStockQty(request.getMinStockQty())
                .imageUrl(request.getImageUrl())
                .createdBy(createdBy)
                .build();

        Product saved = productRepository.save(product);
        upsertDefaultPrices(saved, request, createdBy);
        return toResponseWithStock(saved);
    }

    @Transactional
    public ProductResponse updateProduct(UUID externalId, ProductRequest request) {
        Product product = productRepository.findByExternalId(externalId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));

        if (request.getCategoryId() != null) {
            Category category = categoryRepository.findById(request.getCategoryId())
                    .orElseThrow(() -> new BadRequestException("Category not found"));
            product.setCategory(category);
        }

        String barcode = normalizeValue(request.getBarcode());
        String sku = normalizeValue(request.getSku());
        validateDuplicateFields(
                product.getTenant().getId(),
                barcode,
                sku,
                product.getId()
        );

        product.setBarcode(barcode);
        product.setSku(sku);
        product.setName(request.getName());
        product.setDescription(request.getDescription());
        product.setBaseUnit(request.getBaseUnit());
        product.setCostPrice(request.getCostPrice());
        product.setSalePrice(request.getSalePrice());
        product.setMinStockQty(request.getMinStockQty());
        product.setImageUrl(request.getImageUrl());

        Product saved = productRepository.save(product);
        upsertDefaultPrices(saved, request, product.getCreatedBy());
        return toResponseWithStock(saved);
    }

    @Transactional
    public void deleteProduct(UUID externalId) {
        Product product = productRepository.findByExternalId(externalId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));
        product.setIsDeleted(true);
        productRepository.save(product);
    }

    private void upsertDefaultPrices(Product product, ProductRequest request, User updatedBy) {
        if (request.getSalePrice() == null) {
            return;
        }

        for (PriceTier tier : PriceTier.values()) {
            ProductPrice productPrice = productPriceRepository.findByProductIdAndTier(product.getId(), tier)
                    .orElseGet(() -> ProductPrice.builder()
                            .product(product)
                            .tier(tier)
                            .build());
            productPrice.setPrice(request.getSalePrice());
            productPrice.setCostPrice(request.getCostPrice());
            productPrice.setUpdatedBy(updatedBy);
            productPriceRepository.save(productPrice);
        }
    }

    private ProductResponse toResponseWithStock(Product product) {
        BigDecimal stockQuantity = inventoryItemRepository.findByTenantIdAndProductId(
                        product.getTenant().getId(),
                        product.getId()
                ).stream()
                .map(item -> item.getQuantity() != null ? item.getQuantity() : BigDecimal.ZERO)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        return ProductResponse.from(product).withStockQuantity(stockQuantity);
    }

    private void validateDuplicateFields(Long tenantId, String barcode, String sku, Long currentProductId) {
        String normalizedBarcode = normalizeValue(barcode);
        if (normalizedBarcode != null) {
            Optional<Product> existingBarcode =
                    productRepository.findByTenantIdAndBarcodeAndIsDeletedFalse(tenantId, normalizedBarcode);
            if (existingBarcode.isPresent() && !existingBarcode.get().getId().equals(currentProductId)) {
                throw new ConflictException(
                        "PRODUCT_BARCODE_DUPLICATE",
                        "Mã vạch đã tồn tại trong hệ thống.",
                        Map.of("barcode", "Mã vạch đã tồn tại trong hệ thống.")
                );
            }
        }

        String normalizedSku = normalizeValue(sku);
        if (normalizedSku != null) {
            Optional<Product> existingSku =
                    productRepository.findByTenantIdAndSkuAndIsDeletedFalse(tenantId, normalizedSku);
            if (existingSku.isPresent() && !existingSku.get().getId().equals(currentProductId)) {
                throw new ConflictException(
                        "PRODUCT_SKU_DUPLICATE",
                        "SKU đã tồn tại trong hệ thống.",
                        Map.of("sku", "SKU đã tồn tại trong hệ thống.")
                );
            }
        }
    }

    private String normalizeValue(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
