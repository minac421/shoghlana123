import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';

class AddressListPage extends StatefulWidget {
  const AddressListPage({super.key});

  @override
  State<AddressListPage> createState() => _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPage> {
  final List<Address> _addresses = [
    Address(
      id: '1',
      title: 'المنزل',
      fullAddress: 'شارع 10، حي النزهة، القاهرة',
      isDefault: true,
    ),
    Address(
      id: '2',
      title: 'العمل',
      fullAddress: 'شارع المعز، وسط البلد، القاهرة',
      isDefault: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('عناويني'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddEditAddressDialog(null);
        },
        child: const Icon(Icons.add),
      ),
      body: _addresses.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _addresses.length,
              itemBuilder: (context, index) {
                final address = _addresses[index];
                return _buildAddressCard(address);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.location_off,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'لم تقم بإضافة أي عناوين بعد',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'أضف عنوانك الأول للحصول على الخدمات في موقعك',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              _showAddEditAddressDialog(null);
            },
            icon: const Icon(Icons.add_location_alt),
            label: const Text('إضافة عنوان جديد'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(Address address) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  address.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                if (address.isDefault)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'العنوان الإفتراضي',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(right: 32),
              child: Text(
                address.fullAddress,
                style: TextStyle(
                  color: Colors.grey.shade700,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!address.isDefault)
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        for (var addr in _addresses) {
                          addr.isDefault = addr.id == address.id;
                        }
                      });
                    },
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('تعيين كإفتراضي'),
                  ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () {
                    _showAddEditAddressDialog(address);
                  },
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('تعديل'),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: !address.isDefault
                      ? () {
                          _showDeleteConfirmationDialog(address);
                        }
                      : null,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('حذف'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddEditAddressDialog(Address? address) {
    final isEditing = address != null;
    final titleController = TextEditingController(text: address?.title ?? '');
    final addressController = TextEditingController(text: address?.fullAddress ?? '');
    final formKey = GlobalKey<FormState>();
    bool isDefault = address?.isDefault ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEditing ? 'تعديل العنوان' : 'إضافة عنوان جديد',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'اسم العنوان',
                        hintText: 'مثال: المنزل، العمل، ...',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'الرجاء إدخال اسم للعنوان';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: addressController,
                      decoration: const InputDecoration(
                        labelText: 'العنوان بالتفصيل',
                        hintText: 'أدخل العنوان بالتفصيل',
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'الرجاء إدخال العنوان بالتفصيل';
                        }
                        return null;
                      },
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    CheckboxListTile(
                      title: const Text('تعيين كعنوان إفتراضي'),
                      value: isDefault,
                      onChanged: (value) {
                        setState(() {
                          isDefault = value!;
                        });
                      },
                      contentPadding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('إلغاء'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                if (isEditing) {
                                  // تعديل العنوان الموجود
                                  setState(() {
                                    address.title = titleController.text;
                                    address.fullAddress = addressController.text;
                                    if (isDefault && !address.isDefault) {
                                      // تحديث العنوان الافتراضي
                                      for (var addr in _addresses) {
                                        addr.isDefault = addr.id == address.id;
                                      }
                                    }
                                    address.isDefault = isDefault;
                                  });
                                } else {
                                  // إضافة عنوان جديد
                                  final newAddress = Address(
                                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                                    title: titleController.text,
                                    fullAddress: addressController.text,
                                    isDefault: isDefault,
                                  );
                                  
                                  if (isDefault) {
                                    // تحديث العنوان الافتراضي
                                    for (var addr in _addresses) {
                                      addr.isDefault = false;
                                    }
                                  }
                                  
                                  _addresses.add(newAddress);
                                  this.setState(() {});
                                }
                                
                                Navigator.pop(context);
                              }
                            },
                            child: Text(isEditing ? 'تعديل' : 'إضافة'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showDeleteConfirmationDialog(Address address) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف العنوان'),
        content: const Text('هل أنت متأكد من رغبتك في حذف هذا العنوان؟'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _addresses.removeWhere((addr) => addr.id == address.id);
              });
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}

class Address {
  final String id;
  String title;
  String fullAddress;
  bool isDefault;

  Address({
    required this.id,
    required this.title,
    required this.fullAddress,
    required this.isDefault,
  });
} 