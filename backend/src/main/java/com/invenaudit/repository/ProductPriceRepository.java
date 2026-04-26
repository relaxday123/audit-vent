package com.invenaudit.repository;

import com.invenaudit.entity.ProductPrice;
import com.invenaudit.entity.PriceTier;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface ProductPriceRepository extends JpaRepository<ProductPrice, Long> {
 List<ProductPrice> findByProductId(Long productId);
 Optional<ProductPrice> findByProductIdAndTier(Long productId, PriceTier tier);
 void deleteByProductId(Long productId);
}
