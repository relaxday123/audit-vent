package com.invenaudit.controller;

import com.invenaudit.dto.request.ProductPriceRequest;
import com.invenaudit.dto.response.ProductPriceResponse;
import com.invenaudit.entity.User;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.UserRepository;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.ProductPriceService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/products")
@RequiredArgsConstructor
public class ProductPriceController {

    private final ProductPriceService productPriceService;
    private final UserRepository userRepository;

    @GetMapping("/{productId}/prices")
    public ResponseEntity<List<ProductPriceResponse>> getPrices(@PathVariable Long productId) {
        return ResponseEntity.ok(productPriceService.getPrices(productId));
    }

    @PostMapping("/{productId}/prices")
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT')")
    public ResponseEntity<ProductPriceResponse> setPrice(@PathVariable Long productId,
            @Valid @RequestBody ProductPriceRequest request,
            @AuthenticationPrincipal UserPrincipal up) {
        User user = userRepository.findById(up.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        return ResponseEntity.ok(productPriceService.setPrice(productId, request, user));
    }
}
