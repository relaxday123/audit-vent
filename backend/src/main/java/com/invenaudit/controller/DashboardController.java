package com.invenaudit.controller;

import com.invenaudit.dto.response.DashboardResponse;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.DashboardService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/dashboard")
@RequiredArgsConstructor
public class DashboardController {

 private final DashboardService dashboardService;

 @GetMapping
 public ResponseEntity<DashboardResponse> getDashboard(@AuthenticationPrincipal UserPrincipal up) {
 return ResponseEntity.ok(dashboardService.getSummary(up.getTenantId()));
 }
}
