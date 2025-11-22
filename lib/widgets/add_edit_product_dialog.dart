import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class AddEditProductDialog extends StatefulWidget {
  final Product? product;
  const AddEditProductDialog({super.key, this.product});

  @override
  State<AddEditProductDialog> createState() =>
      _AddEditProductDialogState();
}

class _AddEditProductDialogState
    extends State<AddEditProductDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameC;
  late TextEditingController codeC;
  late TextEditingController imgC;
  late TextEditingController qtyC;
  late TextEditingController unitPriceC;

  bool saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;

    nameC = TextEditingController(text: p?.productName ?? '');
    codeC = TextEditingController(text: p?.productCode.toString() ?? '');
    imgC = TextEditingController(text: p?.img ?? '');
    qtyC = TextEditingController(text: p?.qty.toString() ?? '');
    unitPriceC =
        TextEditingController(text: p?.unitPrice.toString() ?? '');
  }

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => saving = true);

    final product = Product(
      id: widget.product?.id,
      productName: nameC.text,
      productCode: int.parse(codeC.text),
      img: imgC.text,
      qty: int.parse(qtyC.text),
      unitPrice: double.parse(unitPriceC.text),
      totalPrice:
      int.parse(qtyC.text) * double.parse(unitPriceC.text),
    );

    try {
      if (widget.product == null) {
        await ApiService.createProduct(product);
      } else {
        await ApiService.updateProduct(product.id!, product);
      }

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$e')));
    }

    setState(() => saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;

    return AlertDialog(
      title: Text(isEdit ? "Edit Product" : "Add Product"),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(
              controller: nameC,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) => v!.isEmpty ? "Required" : null,
            ),
            TextFormField(
              controller: codeC,
              decoration:
              const InputDecoration(labelText: 'Product Code'),
              keyboardType: TextInputType.number,
            ),
            TextFormField(
              controller: imgC,
              decoration: const InputDecoration(labelText: 'Image URL'),
            ),
            TextFormField(
              controller: qtyC,
              decoration:
              const InputDecoration(labelText: 'Quantity'),
              keyboardType: TextInputType.number,
            ),
            TextFormField(
              controller: unitPriceC,
              decoration:
              const InputDecoration(labelText: 'Unit Price'),
              keyboardType: TextInputType.number,
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel")),
        ElevatedButton(
          onPressed: saving ? null : save,
          child: Text(isEdit ? "Update" : "Create"),
        )
      ],
    );
  }
}
