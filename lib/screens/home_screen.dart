import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_screen.dart';
import 'detail_screen.dart';
import 'my_rentals_screen.dart';
import 'manage_items_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  final _supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [ _catalog(), const MyRentalsScreen() ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_index == 0 ? "Outdoor Gear" : "My Rentals", style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(onPressed: () async {
            await _supabase.auth.signOut();
            if(mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_)=> const AuthScreen()), (r)=> false);
          }, icon: const Icon(Icons.logout, color: Colors.red)),
        ],
      ),
      drawer: Drawer(
        child: ListView(children: [
          const DrawerHeader(decoration: BoxDecoration(color: Colors.black), child: Text("Admin Panel", style: TextStyle(color: Colors.white))),
          ListTile(
            leading: const Icon(Icons.inventory),
            title: const Text("Manage Items"), 
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageItemsScreen()))
          ),
        ]),
      ),
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        selectedItemColor: Colors.black,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: "Rentals"),
        ],
      ),
    );
  }

  Widget _catalog() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _supabase.from('items').stream(primaryKey: ['id']),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final items = snap.data!;
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, childAspectRatio: 0.7, crossAxisSpacing: 12, mainAxisSpacing: 12
          ),
          itemCount: items.length,
          itemBuilder: (context, i) {
            final item = items[i];
            bool isOutOfStock = (item['stock'] ?? 0) <= 0;

            return GestureDetector(
              onTap: isOutOfStock ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(item: item))),
              child: Opacity(
                opacity: isOutOfStock ? 0.6 : 1.0,
                child: Card(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                      child: Image.network(item['image_url'], fit: BoxFit.cover, width: double.infinity)
                    )),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1),
                        Text("Stok: ${item['stock']}", style: TextStyle(fontSize: 12, color: isOutOfStock ? Colors.red : Colors.blue)),
                        if (isOutOfStock) const Text("OUT OF STOCK", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 10)),
                      ]),
                    ),
                  ]),
                ),
              ),
            );
          },
        );
      },
    );
  }
}