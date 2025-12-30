import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DetailScreen extends StatelessWidget {
  final Map item;
  const DetailScreen({super.key, required this.item});

  Future<void> _rent(BuildContext context) async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    try {
      // 1. Kurangi Stok Barang
      await supabase.from('items').update({
        'stock': (item['stock'] ?? 1) - 1
      }).eq('id', item['id']);

      // 2. Buat Transaksi Rental
      await supabase.from('rentals').insert({
        'user_id': user!.id,
        'item_id': item['id'],
        'start_date': DateTime.now().toIso8601String(),
        'end_date': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
        'total_price': item['price_per_day'],
        'status': 'active', // Langsung aktif dipinjam
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Berhasil Sewa!")));
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isOutOfStock = (item['stock'] ?? 0) <= 0;

    return Scaffold(
      appBar: AppBar(title: Text(item['name'])),
      body: Column(children: [
        Image.network(item['image_url'], height: 250, width: double.infinity, fit: BoxFit.cover),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item['name'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text("Stok Tersedia: ${item['stock']}", style: TextStyle(color: isOutOfStock ? Colors.red : Colors.green)),
            const SizedBox(height: 10),
            Text("Rp ${item['price_per_day']}/hari", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Text(item['description'] ?? "Deskripsi tidak tersedia."),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity, 
              child: ElevatedButton(
                onPressed: isOutOfStock ? null : () => _rent(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black, foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey, minimumSize: const Size(0, 50)
                ),
                child: Text(isOutOfStock ? "STOK HABIS" : "SEWA SEKARANG"),
              )
            ),
          ]),
        )
      ]),
    );
  }
}