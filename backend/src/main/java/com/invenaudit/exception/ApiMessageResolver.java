package com.invenaudit.exception;

import java.util.LinkedHashMap;
import java.util.Map;

public final class ApiMessageResolver {

    public record ErrorDescriptor(String errorCode, String message, Map<String, String> fieldErrors) {
    }

    private static final Map<String, String> EXACT_MESSAGES = new LinkedHashMap<>();
    private static final Map<String, String> FIELD_LABELS = new LinkedHashMap<>();

    static {
        EXACT_MESSAGES.put("Invalid email or password", "Email hoặc mật khẩu không đúng.");
        EXACT_MESSAGES.put("Account is disabled", "Tài khoản đã bị vô hiệu hóa.");
        EXACT_MESSAGES.put("Access token expired", "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.");
        EXACT_MESSAGES.put("Invalid access token", "Phiên đăng nhập không hợp lệ. Vui lòng đăng nhập lại.");
        EXACT_MESSAGES.put("Invalid refresh token", "Phiên đăng nhập không hợp lệ.");
        EXACT_MESSAGES.put("Refresh token expired", "Phiên đăng nhập đã hết hạn.");
        EXACT_MESSAGES.put("Refresh token revoked", "Phiên đăng nhập đã bị thu hồi. Vui lòng đăng nhập lại.");
        EXACT_MESSAGES.put("User not found", "Không tìm thấy người dùng.");
        EXACT_MESSAGES.put("Tenant not found", "Không tìm thấy doanh nghiệp.");
        EXACT_MESSAGES.put("Product not found", "Không tìm thấy sản phẩm.");
        EXACT_MESSAGES.put("Category not found", "Không tìm thấy danh mục.");
        EXACT_MESSAGES.put("Supplier not found", "Không tìm thấy nhà cung cấp.");
        EXACT_MESSAGES.put("Warehouse not found", "Không tìm thấy kho.");
        EXACT_MESSAGES.put("Destination warehouse not found", "Không tìm thấy kho đích.");
        EXACT_MESSAGES.put("Customer not found", "Không tìm thấy khách hàng.");
        EXACT_MESSAGES.put("Order not found", "Không tìm thấy đơn hàng.");
        EXACT_MESSAGES.put("Transaction not found", "Không tìm thấy phiếu kho.");
        EXACT_MESSAGES.put("Audit session not found", "Không tìm thấy phiên kiểm kê.");
        EXACT_MESSAGES.put("Payroll record not found", "Không tìm thấy bảng lương.");
        EXACT_MESSAGES.put("Parent category not found", "Không tìm thấy danh mục cha.");
        EXACT_MESSAGES.put("No debt record found for customer", "Khách hàng hiện không có công nợ.");
        EXACT_MESSAGES.put("Destination warehouse is required for transfers", "Vui lòng chọn kho đích cho phiếu chuyển kho.");
        EXACT_MESSAGES.put("Source and destination warehouse cannot be the same", "Kho nguồn và kho đích không được trùng nhau.");
        EXACT_MESSAGES.put("Transaction must be PENDING to approve", "Chỉ có thể duyệt phiếu đang chờ xử lý.");
        EXACT_MESSAGES.put("Payroll already confirmed", "Bảng lương này đã được xác nhận.");
        EXACT_MESSAGES.put("Order is already cancelled", "Đơn hàng đã bị hủy trước đó.");
        EXACT_MESSAGES.put("Category cannot be its own parent", "Danh mục không thể tự chọn chính nó làm danh mục cha.");
        EXACT_MESSAGES.put("Only OPEN sessions can be submitted for review", "Chỉ phiên kiểm kê đang mở mới có thể gửi xét duyệt.");
        EXACT_MESSAGES.put("Only IN_REVIEW sessions can be approved", "Chỉ phiên kiểm kê đang chờ duyệt mới có thể được phê duyệt.");
        EXACT_MESSAGES.put("Audit session is not open for counting", "Phiên kiểm kê này không ở trạng thái cho phép đếm.");
        EXACT_MESSAGES.put("Email already registered", "Email này đã được đăng ký.");
        EXACT_MESSAGES.put("Phone number already exists for this tenant", "Số điện thoại này đã tồn tại trong doanh nghiệp.");
        EXACT_MESSAGES.put("Phone number already exists", "Số điện thoại này đã tồn tại.");
        EXACT_MESSAGES.put("No warehouse found for tenant", "Doanh nghiệp chưa có kho nào.");
        EXACT_MESSAGES.put("Invalid transaction type. Must be RECEIPT or PAYMENT.", "Loại giao dịch không hợp lệ. Chỉ chấp nhận phiếu thu hoặc phiếu chi.");

        FIELD_LABELS.put("email", "Email");
        FIELD_LABELS.put("password", "Mật khẩu");
        FIELD_LABELS.put("refreshToken", "Phiên đăng nhập");
        FIELD_LABELS.put("name", "Tên");
        FIELD_LABELS.put("barcode", "Mã vạch");
        FIELD_LABELS.put("sku", "SKU");
        FIELD_LABELS.put("baseUnit", "Đơn vị cơ bản");
        FIELD_LABELS.put("warehouseId", "Kho");
        FIELD_LABELS.put("toWarehouseId", "Kho đích");
        FIELD_LABELS.put("supplierId", "Nhà cung cấp");
        FIELD_LABELS.put("lines", "Danh sách mặt hàng");
        FIELD_LABELS.put("productId", "Sản phẩm");
        FIELD_LABELS.put("quantity", "Số lượng");
        FIELD_LABELS.put("unit", "Đơn vị");
        FIELD_LABELS.put("customerId", "Khách hàng");
        FIELD_LABELS.put("amount", "Số tiền");
        FIELD_LABELS.put("transactionType", "Loại giao dịch");
        FIELD_LABELS.put("periodStart", "Ngày bắt đầu");
        FIELD_LABELS.put("periodEnd", "Ngày kết thúc");
        FIELD_LABELS.put("priceTier", "Bậc giá");
        FIELD_LABELS.put("unitPrice", "Đơn giá");
    }

    private ApiMessageResolver() {
    }

    public static String translate(String rawMessage) {
        if (rawMessage == null || rawMessage.isBlank()) {
            return "Đã xảy ra lỗi. Vui lòng thử lại.";
        }

        if (EXACT_MESSAGES.containsKey(rawMessage)) {
            return EXACT_MESSAGES.get(rawMessage);
        }

        if (rawMessage.startsWith("Product not found with barcode: ")) {
            return "Không tìm thấy sản phẩm có mã vạch: "
                    + rawMessage.substring("Product not found with barcode: ".length());
        }
        if (rawMessage.startsWith("Warehouse code '") && rawMessage.endsWith("' already exists")) {
            return "Mã kho " + extractQuotedValue(rawMessage) + " đã tồn tại.";
        }
        if (rawMessage.startsWith("Invalid role: ")) {
            return "Vai trò không hợp lệ: " + rawMessage.substring("Invalid role: ".length());
        }
        if (rawMessage.startsWith("Invalid price tier: ")) {
            return "Bậc giá không hợp lệ: " + rawMessage.substring("Invalid price tier: ".length());
        }
        if (rawMessage.startsWith("Product not found: ")) {
            return "Không tìm thấy sản phẩm: " + rawMessage.substring("Product not found: ".length());
        }
        if (rawMessage.startsWith("No stock for product ID ")) {
            return "Không có tồn kho cho sản phẩm ID "
                    + rawMessage.substring("No stock for product ID ".length()) + ".";
        }
        if (rawMessage.startsWith("Payment amount exceeds outstanding debt of ")) {
            return "Số tiền thanh toán vượt quá công nợ hiện tại là "
                    + rawMessage.substring("Payment amount exceeds outstanding debt of ".length()) + ".";
        }
        if (rawMessage.startsWith("Order exceeds customer debt limit.")) {
            return rawMessage
                    .replace("Order exceeds customer debt limit.", "Đơn hàng vượt quá hạn mức công nợ của khách hàng.")
                    .replace("Current:", "Công nợ hiện tại:")
                    .replace("Current debt:", "Công nợ hiện tại:")
                    .replace("Limit:", "Hạn mức:")
                    .replace("limit:", "hạn mức:")
                    .replace("this order adds:", "đơn này làm tăng thêm:");
        }
        if (rawMessage.startsWith("Insufficient stock for product ")) {
            return rawMessage
                    .replace("Insufficient stock for product ", "Sản phẩm không đủ tồn kho: ")
                    .replace(". Available: ", ". Tồn hiện có: ")
                    .replace(". available: ", ". Tồn hiện có: ")
                    .replace(", Requested: ", ", số lượng yêu cầu: ")
                    .replace(", requested: ", ", số lượng yêu cầu: ");
        }
        if (rawMessage.startsWith("Value is required")) {
            return "Vui lòng nhập thông tin bắt buộc.";
        }

        return rawMessage;
    }

    public static ErrorDescriptor resolveDataIntegrityViolation(String rawMessage) {
        String lowerCaseMessage = rawMessage == null ? "" : rawMessage.toLowerCase();

        if (lowerCaseMessage.contains("(tenant_id, barcode)")) {
            return new ErrorDescriptor(
                    "PRODUCT_BARCODE_DUPLICATE",
                    "Mã vạch đã tồn tại trong hệ thống.",
                    Map.of("barcode", "Mã vạch đã tồn tại trong hệ thống.")
            );
        }
        if (lowerCaseMessage.contains("(tenant_id, sku)")) {
            return new ErrorDescriptor(
                    "PRODUCT_SKU_DUPLICATE",
                    "SKU đã tồn tại trong hệ thống.",
                    Map.of("sku", "SKU đã tồn tại trong hệ thống.")
            );
        }
        if (lowerCaseMessage.contains("(tenant_id, phone)")) {
            return new ErrorDescriptor(
                    "CUSTOMER_PHONE_DUPLICATE",
                    "Số điện thoại đã tồn tại trong hệ thống.",
                    Map.of("phone", "Số điện thoại đã tồn tại trong hệ thống.")
            );
        }
        if (lowerCaseMessage.contains("(email)")) {
            return new ErrorDescriptor(
                    "USER_EMAIL_DUPLICATE",
                    "Email đã tồn tại trong hệ thống.",
                    Map.of("email", "Email đã tồn tại trong hệ thống.")
            );
        }

        return new ErrorDescriptor("DATA_CONFLICT", "Dữ liệu đã tồn tại trong hệ thống.", null);
    }

    public static String resolveValidationMessage(String field, String rawMessage) {
        if (rawMessage == null || rawMessage.isBlank()) {
            return resolveRequiredMessage(field);
        }

        return switch (rawMessage) {
            case "must not be blank", "must not be empty", "must not be null" -> resolveRequiredMessage(field);
            case "must be greater than 0" -> fieldLabel(field) + " phải lớn hơn 0.";
            case "must be greater than or equal to 0" -> fieldLabel(field) + " phải lớn hơn hoặc bằng 0.";
            case "must be a well-formed email address" -> "Email không đúng định dạng.";
            default -> translate(rawMessage);
        };
    }

    private static String resolveRequiredMessage(String field) {
        return fieldLabel(field) + " là thông tin bắt buộc.";
    }

    private static String fieldLabel(String field) {
        return FIELD_LABELS.getOrDefault(field, field);
    }

    private static String extractQuotedValue(String rawMessage) {
        int firstQuote = rawMessage.indexOf('\'');
        int lastQuote = rawMessage.lastIndexOf('\'');
        if (firstQuote >= 0 && lastQuote > firstQuote) {
            return rawMessage.substring(firstQuote, lastQuote + 1);
        }
        return rawMessage;
    }
}
