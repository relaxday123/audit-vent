package com.invenaudit.controller;

import com.invenaudit.dto.request.OrderRequest;
import com.invenaudit.dto.response.OrderResponse;
import com.invenaudit.entity.User;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.UserRepository;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.OrderService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/orders")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;
    private final UserRepository userRepository;

    @GetMapping
    public ResponseEntity<Page<OrderResponse>> getOrders(@AuthenticationPrincipal UserPrincipal up,
            @PageableDefault(size = 20, sort = "orderDate", direction = Sort.Direction.DESC) Pageable pageable) {
        boolean isSales = up.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES"));
        return ResponseEntity.ok(orderService.getOrders(up.getTenantId(),
                isSales ? up.getId() : null, isSales, pageable));
    }

    @GetMapping("/{id}")
    public ResponseEntity<OrderResponse> getOrder(@PathVariable UUID id,
            @AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(orderService.getOrder(id, up.getTenantId()));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN','SALES')")
    public ResponseEntity<OrderResponse> createOrder(@Valid @RequestBody OrderRequest request,
            @AuthenticationPrincipal UserPrincipal up) {
        User user = userRepository.findById(up.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        return ResponseEntity.ok(orderService.createOrder(request, user));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<OrderResponse> cancelOrder(@PathVariable UUID id,
            @AuthenticationPrincipal UserPrincipal up) {
        User user = userRepository.findById(up.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        return ResponseEntity.ok(orderService.cancelOrder(id, user));
    }
}
