package com.invenaudit.service;

import com.invenaudit.dto.request.ProductPriceRequest;
import com.invenaudit.dto.response.ProductPriceResponse;
import com.invenaudit.entity.PriceTier;
import com.invenaudit.entity.Product;
import com.invenaudit.entity.ProductPrice;
import com.invenaudit.entity.User;
import com.invenaudit.exception.BadRequestException;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.ProductPriceRepository;
import com.invenaudit.repository.ProductRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ProductPriceService {

 private final ProductPriceRepository priceRepository;
 private final ProductRepository productRepository;

 @Transactional(readOnly = true)
 public List<ProductPriceResponse> getPrices(Long productId) {
 productRepository.findById(productId)
 .orElseThrow(() -> new ResourceNotFoundException("Product not found"));
 return priceRepository.findByProductId(productId).stream()
 .map(ProductPriceResponse::from)
 .collect(Collectors.toList());
 }

 @Transactional
 public ProductPriceResponse setPrice(Long productId, ProductPriceRequest request, User user) {
 Product product = productRepository.findById(productId)
 .orElseThrow(() -> new ResourceNotFoundException("Product not found"));
 PriceTier tier;
 try {
 tier = PriceTier.valueOf(request.getTier().toUpperCase());
 } catch (IllegalArgumentException e) {
 throw new BadRequestException("Invalid price tier: " + request.getTier()
 + ". Must be RETAIL, WHOLESALE, or BULK.");
 }
 ProductPrice pp = priceRepository.findByProductIdAndTier(productId, tier)
 .orElse(ProductPrice.builder()
 .product(product)
 .tier(tier)
 .build());
 pp.setPrice(request.getPrice());
 pp.setCostPrice(request.getCostPrice());
 pp.setUpdatedBy(user);
 return ProductPriceResponse.from(priceRepository.save(pp));
 }
}
