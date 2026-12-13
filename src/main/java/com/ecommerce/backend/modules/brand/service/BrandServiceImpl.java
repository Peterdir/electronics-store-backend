package com.ecommerce.backend.modules.brand.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.exception.DuplicateResourceException;
import com.ecommerce.backend.common.exception.ResourceNotFoundException;
import com.ecommerce.backend.common.service.FileStorageService;
import com.ecommerce.backend.config.CacheNames;
import com.ecommerce.backend.modules.brand.repository.BrandRepository;
import com.ecommerce.backend.modules.brand.dto.request.BrandRequest;
import com.ecommerce.backend.modules.brand.dto.response.BrandResponse;
import com.ecommerce.backend.modules.brand.entity.Brand;
import com.ecommerce.backend.modules.brand.enums.BrandStatus;
import com.ecommerce.backend.modules.product.enums.ProductStatus;
import com.ecommerce.backend.modules.brand.mapper.BrandMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.cache.annotation.Caching;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class BrandServiceImpl implements BrandService {

    private final BrandRepository brandRepository;
    private final BrandMapper brandMapper;
    private final FileStorageService fileStorageService;

    private static final String BRAND_LOGO_FOLDER = "brands";

    @Override
    @Cacheable(value = CacheNames.BRANDS, key = "'all'", sync = true)
    @Transactional(readOnly = true)
    public List<BrandResponse> getAllBrands() {
        return brandRepository.findAllWithBrands().stream()
                .map(brandMapper::toResponse)
                .toList();
    }

    @Override
    @Cacheable(
            value = CacheNames.BRANDS,
            key = "T(java.util.Arrays).asList('search', #keyword == null ? '' : #keyword.trim().toLowerCase())",
            condition = "#keyword != null && #keyword.trim().length() <= 50",
            sync = true
    )
    @Transactional(readOnly = true)
    public List<BrandResponse> searchBrands(String keyword) {
        return brandRepository.findByNameContaining(keyword).stream()
                .map(brandMapper::toResponse)
                .toList();
    }

    @Override
    @Cacheable(
            value = CacheNames.BRANDS,
            key = "T(java.util.Arrays).asList('cat', #categoryId, #keyword == null ? '' : #keyword.trim().toLowerCase())",
            condition = "#keyword == null || #keyword.trim().length() <= 50",
            sync = true
    )
    @Transactional(readOnly = true)
    public List<BrandResponse> getBrandsByCategory(Long categoryId, String keyword) {
        if (keyword == null || keyword.isBlank()) {
            return brandRepository.findByCategoryIdAndStatuses(
                    categoryId, ProductStatus.ACTIVE, BrandStatus.ACTIVE);
        }

        return brandRepository.findByCategoryIdAndNameContaining(
                categoryId, ProductStatus.ACTIVE, BrandStatus.ACTIVE, keyword.trim());
    }

    @Override
    @CacheEvict(value = CacheNames.BRANDS, allEntries = true)
    public BrandResponse createBrand(BrandRequest request, MultipartFile logoFile) {
        if (brandRepository.existsByName(request.getName())) {
            throw new DuplicateResourceException("This brand name already exists: " + request.getName());
        }

        Brand brand = brandMapper.toEntity(request);

        String logoUrl = fileStorageService.uploadFile(logoFile, BRAND_LOGO_FOLDER);
        brand.setLogo(logoUrl);

        Brand savedBrand = brandRepository.save(brand);

        return brandMapper.toResponse(savedBrand);
    }

    @Override
    @Caching(evict = {
            @CacheEvict(value = CacheNames.BRANDS, allEntries = true),
            @CacheEvict(value = CacheNames.PRODUCTS, allEntries = true),
            @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    })
    public BrandResponse updateBrand(Long id, BrandRequest request, MultipartFile logoFile) {
        Brand brand = brandRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Brand not found with id: " + id));

        if (brandRepository.existsByNameAndIdNot(request.getName(), id)) {
            throw new DuplicateResourceException("This brand name already exists: " + request.getName());
        }

        brand.setName(request.getName());
        brand.setStatus(request.getStatus());

        if (logoFile != null && !logoFile.isEmpty()) {
            String oldLogoUrl = brand.getLogo();

            String newLogoUrl = fileStorageService.uploadFile(logoFile, BRAND_LOGO_FOLDER);
            brand.setLogo(newLogoUrl);

            if (oldLogoUrl != null && !oldLogoUrl.isBlank()) {
                fileStorageService.deleteFile(oldLogoUrl);
            }
        }

        Brand updatedBrand = brandRepository.saveAndFlush(brand);

        return brandMapper.toResponse(updatedBrand);
    }

    @Override
    @CacheEvict(value = CacheNames.BRANDS, allEntries = true)
    public void deleteBrand(Long id) {
        Brand brand = brandRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Brand not found with id: " + id));

        if (brand.getProducts() != null && !brand.getProducts().isEmpty()) {
            throw new BadRequestException("Cannot delete this brand because it contains products");
        }

        if (brand.getLogo() != null && !brand.getLogo().isBlank()) {
            fileStorageService.deleteFile(brand.getLogo());
        }

        brandRepository.delete(brand);
    }
}

