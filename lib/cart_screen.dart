import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'models.dart';

class CartScreen extends StatefulWidget {
  final List<CartItem> cartItems;
  final Map<String, dynamic> shopInfo;
  final Function(int, int) onUpdateQuantity;
  final Function(int) onRemove;
  final VoidCallback onClear;

  const CartScreen({
    super.key,
    required this.cartItems,
    required this.shopInfo,
    required this.onUpdateQuantity,
    required this.onRemove,
    required this.onClear,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String customerName = '';
  String customerPhone = '';
  String customerEmail = '';
  String deliveryAddress = '';

  @override
  void initState() {
    super.initState();
    _loadCustomerInfo();
  }

  Future<void> _loadCustomerInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      customerName = prefs.getString('customer_name') ?? '';
      customerPhone = prefs.getString('customer_phone') ?? '';
      customerEmail = prefs.getString('customer_email') ?? '';
      deliveryAddress = prefs.getString('delivery_address') ?? '';
    });
  }

  Future<void> _saveCustomerInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('customer_name', customerName);
    await prefs.setString('customer_phone', customerPhone);
    await prefs.setString('customer_email', customerEmail);
    await prefs.setString('delivery_address', deliveryAddress);
  }

  double get totalAmount {
    return widget.cartItems.fold(0, (sum, item) => sum + item!.totalPrice);
  }

  String _generateOrderSummary() {
    String summary = '📢 *طلب جديد من رواد التسويق* ✨\n\n';
    summary += '👤 *بيانات العميل:*\n';
    summary += 'الاسم: $customerName\n';
    summary += 'الهاتف: $customerPhone\n';
    if (customerEmail.isNotEmpty) {
      summary += 'البريد: $customerEmail\n';
    }
    if (deliveryAddress.isNotEmpty) {
      summary += 'العنوان: $deliveryAddress\n';
    }

    summary += '\n📦 *تفاصيل الطلب:*\n';
    for (var item in widget.cartItems) {
      summary += '━━━━━━━━━━━\n';
      summary += '✨ ${item.product.nameAr}\n';
      summary += 'الكمية: ${item.quantity} ${item.product.unit}\n';
      summary += 'السعر: ${item.product.price.toStringAsFixed(2)} د.أ\n';

      if (item.customization != null && item.customization!.isNotEmpty) {
        summary += 'التخصيص: ${item.customization!.entries.map((e) => '${e.key}: ${e.value}').join(', ')}\n';
      }
      if (item.notes != null && item.notes!.isNotEmpty) {
        summary += 'ملاحظات: ${item.notes}\n';
      }
      summary += 'المجموع: ${item.totalPrice.toStringAsFixed(2)} د.أ\n';
    }

    summary += '━━━━━━━━━━━\n';
    summary += '💰 *المجموع الكلي: ${totalAmount.toStringAsFixed(2)} د.أ*\n';
    summary += '\n✨ شكراً لاختياركم رواد التسويق\n';

    return summary;
  }

  Future<void> _sendOrder(String method) async {
    if (customerName.isEmpty || customerPhone.isEmpty) {
      _showCheckoutDialog(method);
      return;
    }

    if (method == 'email' && customerEmail.isEmpty) {
      _showCheckoutDialog(method);
      return;
    }

    final orderSummary = _generateOrderSummary();

    if (method == 'whatsapp') {
      final whatsappNumber = widget.shopInfo['whatsapp'] ?? '+962778236263';
      final whatsappUrl = 'https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(orderSummary)}';

      try {
        final uri = Uri.parse(whatsappUrl);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('سيتم فتح واتساب لإرسال طلبك 💕'),
                backgroundColor: const Color(0xFF25D366),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('حدث خطأ في فتح واتساب')),
          );
        }
      }
    } else {
      final shopEmail = widget.shopInfo['email'] ?? 'rowadbanisaker@gmail.com';
      final emailSubject = 'طلب جديد من $customerName';
      final emailUrl = 'mailto:$shopEmail?subject=${Uri.encodeComponent(emailSubject)}&body=${Uri.encodeComponent(orderSummary)}';

      try {
        final uri = Uri.parse(emailUrl);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('سيتم فتح تطبيق البريد لإرسال طلبك ✨'),
                backgroundColor: const Color(0xFFFF6B9D),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('حدث خطأ في فتح تطبيق البريد')),
          );
        }
      }
    }
  }

  void _showCheckoutDialog(String method) {
    final nameController = TextEditingController(text: customerName);
    final phoneController = TextEditingController(text: customerPhone);
    final emailController = TextEditingController(text: customerEmail);
    final addressController = TextEditingController(text: deliveryAddress);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF6B9D), Color(0xFFFF8FAB)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                method == 'whatsapp' ? Icons.chat : Icons.email,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                method == 'whatsapp' ? 'إتمام الطلب عبر واتساب' : 'إتمام الطلب عبر البريد',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'الاسم الكامل *',
                  prefixIcon: const Icon(Icons.person, color: Color(0xFFFF6B9D)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Color(0xFFFF6B9D)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Color(0xFFFF6B9D), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'رقم الهاتف *',
                  prefixIcon: const Icon(Icons.phone, color: Color(0xFFFF6B9D)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Color(0xFFFF6B9D)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Color(0xFFFF6B9D), width: 2),
                  ),
                ),
              ),
              if (method == 'email') ...[
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'البريد الإلكتروني *',
                    prefixIcon: const Icon(Icons.email, color: Color(0xFFFF6B9D)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFFFF6B9D)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFFFF6B9D), width: 2),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'عنوان التوصيل (اختياري)',
                  prefixIcon: const Icon(Icons.location_on, color: Color(0xFFFF6B9D)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Color(0xFFFF6B9D)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Color(0xFFFF6B9D), width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey,
            ),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty || phoneController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('الرجاء إدخال الاسم ورقم الهاتف'),
                    backgroundColor: const Color(0xFFFF6B9D),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
                return;
              }

              if (method == 'email' && emailController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('الرجاء إدخال البريد الإلكتروني'),
                    backgroundColor: const Color(0xFFFF6B9D),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
                return;
              }

              setState(() {
                customerName = nameController.text.trim();
                customerPhone = phoneController.text.trim();
                customerEmail = emailController.text.trim();
                deliveryAddress = addressController.text.trim();
              });
              _saveCustomerInfo();

              Navigator.pop(context);
              _sendOrder(method);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B9D),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('إرسال الطلب', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF6B9D), Color(0xFFFF8FAB), Color(0xFFFFC1E3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.shopping_bag_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'سلة الطلبات',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'خدماتك التسويقية المختارة',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.cartItems.isNotEmpty)
                    IconButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                            title: const Text('تأكيد'),
                            content: const Text('هل تريدين تفريغ السلة؟'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
                              ),
                              TextButton(
                                onPressed: () {
                                  widget.onClear();
                                  Navigator.pop(context);
                                },
                                child: const Text('تفريغ', style: TextStyle(color: Color(0xFFFF6B9D))),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.delete_outline, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
            // Cart items
            Expanded(
              child: widget.cartItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(50),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B9D).withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.shopping_bag_outlined,
                              size: 100,
                              color: const Color(0xFFFF6B9D).withOpacity(0.5),
                            ),
                          ),
                          const SizedBox(height: 32),
                          const Text(
                            'السلة فارغة',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF2D3748),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'لم تقم بإضافة أي خدمات بعد',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: widget.cartItems.length,
                      itemBuilder: (context, index) {
                        final item = widget.cartItems[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF6B9D).withOpacity(0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.horizontal(
                                      right: Radius.circular(25),
                                    ),
                                    child: Image.network(
                                      item.product.image,
                                      width: 110,
                                      height: 110,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 110,
                                        height: 110,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              const Color(0xFFFF6B9D).withOpacity(0.2),
                                              const Color(0xFFFFC1E3).withOpacity(0.2),
                                            ],
                                          ),
                                        ),
                                        child: const Icon(Icons.image_not_supported),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.product.nameAr,
                                                  style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w800,
                                                    color: Color(0xFF2D3748),
                                                  ),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              IconButton(
                                                icon: const Icon(
                                                  Icons.delete_outline,
                                                  color: Color(0xFFFF6B9D),
                                                ),
                                                onPressed: () => widget.onRemove(index),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${item.product.price.toStringAsFixed(2)} د.أ / ${item.product.unit}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFFF6B9D).withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(15),
                                                ),
                                                child: Row(
                                                  children: [
                                                    IconButton(
                                                      icon: const Icon(Icons.remove_rounded),
                                                      onPressed: () => widget.onUpdateQuantity(index, item.quantity - 1),
                                                      color: const Color(0xFFFF6B9D),
                                                    ),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                                      child: Text(
                                                        '${item.quantity}',
                                                        style: const TextStyle(
                                                          fontSize: 18,
                                                          fontWeight: FontWeight.bold,
                                                          color: Color(0xFFFF6B9D),
                                                        ),
                                                      ),
                                                    ),
                                                    IconButton(
                                                      icon: const Icon(Icons.add_rounded),
                                                      onPressed: () => widget.onUpdateQuantity(index, item.quantity + 1),
                                                      color: const Color(0xFFFF6B9D),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                '${item.totalPrice.toStringAsFixed(2)} د.أ',
                                                style: const TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w900,
                                                  color: Color(0xFFFF6B9D),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (item.customization != null && item.customization!.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF6B9D).withOpacity(0.05),
                                    borderRadius: const BorderRadius.vertical(
                                      bottom: Radius.circular(25),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.tune,
                                        size: 18,
                                        color: Color(0xFFFF6B9D),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          item.customization!.entries.map((e) => '${e.key}: ${e.value}').join(' • '),
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Color(0xFFFF6B9D),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (item.notes != null && item.notes!.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF6B9D).withOpacity(0.05),
                                    borderRadius: const BorderRadius.vertical(
                                      bottom: Radius.circular(25),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.note,
                                        size: 18,
                                        color: Color(0xFFFF6B9D),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          item.notes!,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Color(0xFFFF6B9D),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            // Checkout section
            if (widget.cartItems.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B9D).withOpacity(0.15),
                      blurRadius: 20,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'المجموع الكلي',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF2D3748),
                          ),
                        ),
                        Text(
                          '${totalAmount.toStringAsFixed(2)} د.أ',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFFF6B9D),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _sendOrder('whatsapp'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ).copyWith(
                          backgroundColor: WidgetStateProperty.all(Colors.transparent),
                          shadowColor: WidgetStateProperty.all(Colors.transparent),
                        ),
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF25D366), Color(0xFF128C7E)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Container(
                            alignment: Alignment.center,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.chat, color: Colors.white, size: 24),
                                SizedBox(width: 12),
                                Text(
                                  'إتمام الطلب عبر واتساب',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}