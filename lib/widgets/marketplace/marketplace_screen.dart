import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../screens/lost_found/report_item_screen.dart'; 
import '../../screens/lost_found/lost_item_report_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});
  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Campus Lost & Found"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: "Lost Items"), Tab(text: "Found Items")],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildItemsList("lost_items"), // Fixed collection path
          _buildItemsList("found_items"),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => _tabController.index == 0 
                ? const LostItemReportScreen() 
                : const ReportItemScreen(),
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildItemsList(String path) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection(path).orderBy('timestamp', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return Center(child: Text("No items found in $path"));

        final items = snapshot.data!.docs;
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final data = items[index].data() as Map<String, dynamic>;
            return Card(
              child: ListTile(
                leading: data['imageUrl'] != null ? Image.network(data['imageUrl'], width: 50) : const Icon(Icons.image_not_supported),
                title: Text(data['name'] ?? 'Unnamed Item'),
                subtitle: Text(data['description'] ?? 'No description'),
              ),
            );
          },
        );
      },
    );
  }
}