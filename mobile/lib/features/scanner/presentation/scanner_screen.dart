import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/error/error_handler.dart';
import '../../../data/repository/product_repository.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  static const String _barcodeOnlyMode = 'barcode_only';

  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  bool _isProcessing = false;
  String? _lastScanned;

  bool get _isBarcodeOnlyMode {
    final extra = GoRouterState.of(context).extra;
    return extra is Map<String, dynamic> && extra['mode'] == _barcodeOnlyMode;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull?.rawValue;
    if (barcode == null || barcode == _lastScanned) return;

    setState(() {
      _isProcessing = true;
      _lastScanned = barcode;
    });

    try {
      if (_isBarcodeOnlyMode) {
        Navigator.of(context).pop(barcode);
        return;
      }

      final repo = ref.read(productRepositoryProvider);
      final product = await repo.getProductByBarcode(barcode);

      if (!mounted) return;

      if (product != null) {
        // Show product info and quantity input
        _showProductDialog(
            product.name, barcode, product.baseUnit, product.costPrice);
      } else {
        // Product not found — offer to create
        _showCreateProductDialog(barcode);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.handle(e))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  void _showProductDialog(
      String name, String barcode, String unit, double? cost) {
    final qtyCtrl = TextEditingController(text: '1');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mã vạch: $barcode'),
            Text('Đơn vị: $unit'),
            if (cost != null) Text('Giá vốn: ₫${cost.toStringAsFixed(0)}'),
            const SizedBox(height: 12),
            TextField(
              controller: qtyCtrl,
              decoration: const InputDecoration(labelText: 'Số lượng'),
              keyboardType: TextInputType.number,
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop({
                'productName': name,
                'barcode': barcode,
                'quantity': double.tryParse(qtyCtrl.text) ?? 1,
                'unit': unit,
                'unitCost': cost,
              });
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    ).then((result) {
      if (result != null && mounted) {
        Navigator.of(context).pop(result);
      }
    });
  }

  void _showCreateProductDialog(String barcode) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Không tìm thấy sản phẩm'),
        content: Text(
            'Mã vạch "$barcode" không có trong hệ thống. Tạo sản phẩm mới?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _lastScanned = null); // Allow re-scan
            },
            child: const Text('Bỏ qua'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (!mounted) return;
              context.push('/products/new', extra: {
                'barcode': barcode,
                'baseUnit': 'pcs',
              });
              setState(() => _lastScanned = null);
            },
            child: const Text('Tạo mới'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quét mã vạch'),
        actions: [
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (_, state, __) => Icon(
                state.torchState == TorchState.on
                    ? Icons.flash_on
                    : Icons.flash_off,
              ),
            ),
            onPressed: () => _controller.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_ios),
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          // Scan overlay
          Center(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isProcessing ? Colors.orange : Colors.white,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          if (_isProcessing)
            const Positioned(
              bottom: 100,
              left: 0,
              right: 0,
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_lastScanned != null)
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Đã quét: $_lastScanned',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
