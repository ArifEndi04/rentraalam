import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyRentalsScreen extends StatelessWidget {
  const MyRentalsScreen({super.key});

  Future<void> _returnItem(BuildContext context, Map rental) async {
    final supabase = Supabase.instance.client;
    try {
      // 1. Ubah status rental jadi 'returned'
      await supabase.from('rentals').update({'status': 'returned'}).eq('id', rental['id']);

      // 2. Ambil data item dulu untuk tau stok sekarang
      final itemData = await supabase.from('items').select('stock').eq('id', rental['item_id']).single();
      
      // 3. Tambahkan stok barang kembali
      await supabase.from('items').update({
        'stock': (itemData['stock'] ?? 0) + 1
      }).eq('id', rental['item_id']);

      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Barang dikembalikan!")));
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: Supabase.instance.client.from('rentals').stream(primaryKey: ['id']).eq('user_id', user!.id),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final rentals = snap.data!;
        if (rentals.isEmpty) return const Center(child: Text("Belum ada riwayat sewa."));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: rentals.length,
          itemBuilder: (context, i) {
            final r = rentals[i];
            bool isReturned = r['status'] == 'returned';

            return Card(
              color: isReturned ? Colors.grey[200] : Colors.white,
              child: ListTile(
                title: Text("Rental #${r['id'].toString().substring(0, 5)}"),
                subtitle: Text("Status: ${r['status'].toUpperCase()}"),
                trailing: isReturned 
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : ElevatedButton(
                      onPressed: () => _returnItem(context, r),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 8)),
                      child: const Text("Kembalikan", style: TextStyle(fontSize: 10)),
                    ),
              ),
            );
          },
        );
      },
    );
  }
}