import 'package:flutter/material.dart';

void main() {
  runApp(FoodSaverApp());
}

// ─── EXACT COLORS FROM FIGMA PROTOTYPE ────────────────────────────────────
const Color kGreen = Color(0xFF4CAF50);      // Green header (Login, Dashboard)
const Color kCyan = Color(0xFF00BCD4);       // Cyan header (Add Item, Inventory, Profile)
const Color kRed = Color(0xFFF44336);        // Red Delete button
const Color kGrayCard = Color(0xFFFFFFFF);   // white item cards
const Color kBg = Color(0xFFF1FAF2);
const Color kText = Color(0xFF212121);
const Color kTextLight = Color(0xFF757575);

// ─── DATA MODEL ───────────────────────────────────────────────────────────
class FoodItem {
  String name;
  DateTime expiryDate;
  String quantity;

  FoodItem({required this.name, required this.expiryDate, required this.quantity});

  int get daysLeft => expiryDate.difference(DateTime.now()).inDays;
  bool get isExpired => daysLeft < 0;
  bool get isExpiringSoon => daysLeft >= 0 && daysLeft <= 3;
}

// ─── GLOBAL DATA ──────────────────────────────────────────────────────────
List<FoodItem> foodItems = [
  FoodItem(name: 'Milk', expiryDate: DateTime.now().add(Duration(days: 2)), quantity: '1'),
  FoodItem(name: 'Tomato', expiryDate: DateTime.now().add(Duration(days: 3)), quantity: '0.5 kg'),
  FoodItem(name: 'Banana', expiryDate: DateTime.now().add(Duration(days: 7)), quantity: '1 kg'),
  FoodItem(name: 'Cheese', expiryDate: DateTime.now().add(Duration(days: 10)), quantity: '200g'),
];

// ─── APP ──────────────────────────────────────────────────────────────────
class FoodSaverApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FoodSaver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Roboto', scaffoldBackgroundColor: kBg),
      home: LoginScreen(),
    );
  }
}

// ─── LOGIN SCREEN ─────────────────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: kGreen,
            padding: EdgeInsets.fromLTRB(16, 52, 16, 16),
            child: Text('FoodSaver', style: TextStyle(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold,
            )),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _grayField(emailCtrl, 'Email', false),
                  SizedBox(height: 16),
                  _grayField(passCtrl, 'Password', true),
                  SizedBox(height: 24),
                  SizedBox(
                    width: 120,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pushReplacement(
                        context, MaterialPageRoute(builder: (_) => MainScreen())),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFBDBDBD),
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text('Login', style: TextStyle(fontSize: 15)),
                    ),
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account? ", style: TextStyle(color: kTextLight, fontSize: 13)),
                      Text('Signup', style: TextStyle(color: Colors.blue, fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _grayField(TextEditingController ctrl, String hint, bool obscure) {
    return Container(
      decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(4)),
      child: TextField(
        controller: ctrl,
        obscureText: obscure,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: kTextLight),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

// ─── MAIN SCREEN ──────────────────────────────────────────────────────────
class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onTabChange: (i) => setState(() => _index = i)),
      InventoryScreen(),
      AddItemScreen(onSaved: () => setState(() => _index = 1)),
      ProfileScreen(),
    ];

    return Scaffold(
      body: screens[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: kGreen,
        unselectedItemColor: kTextLight,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: ''),
        ],
      ),
    );
  }
}

// ─── DASHBOARD SCREEN ─────────────────────────────────────────────────────
class DashboardScreen extends StatefulWidget {
  final Function(int) onTabChange;
  DashboardScreen({required this.onTabChange});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final expiringSoon = foodItems.where((e) => e.isExpiringSoon && !e.isExpired).toList();
    final totalExpiring = foodItems.where((e) => e.isExpiringSoon).length;

    return Scaffold(
      body: Column(
        children: [
          Container(
            color: kGreen,
            padding: EdgeInsets.fromLTRB(16, 52, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(Icons.menu, color: Colors.white, size: 26),
                Text('FoodSaver', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Icon(Icons.notifications_outlined, color: Colors.white, size: 26),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 8),
                  Row(
                    children: [
                      _iconCard(Icons.kitchen, 'My inventory', () => widget.onTabChange(1)),
                      SizedBox(width: 10),
                      _iconCard(Icons.warning_amber, 'Expiring soon', null),
                      SizedBox(width: 10),
                      _iconCard(Icons.delete_outline, 'Waste Report', null),
                    ],
                  ),
                  SizedBox(height: 20),
                  Text('Inventory Overview', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      _countCard('Items: ${foodItems.length}'),
                      SizedBox(width: 10),
                      _countCard('Expiring soon: $totalExpiring'),
                    ],
                  ),
                  SizedBox(height: 20),
                  Text('Expiring Soon', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  SizedBox(height: 10),
                  if (expiringSoon.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(6)),
                      child: Text('No items expiring soon', style: TextStyle(color: kTextLight)),
                    )
                  else
                    ...expiringSoon.map((item) => _expiringCard(item.name, '${item.daysLeft} days left')),
                  SizedBox(height: 20),
                  Text('Waste Tracker', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(14),
                    decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(6)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _wasteRow('This month:', '3 lbs'),
                        SizedBox(height: 6),
                        _wasteRow('This week:', '5 lbs'),
                        SizedBox(height: 6),
                        _wasteRow('Total wasted:', '8 lbs'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconCard(IconData icon, String label, VoidCallback? onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(6)),
          child: Column(
            children: [
              Icon(icon, size: 32, color: kText),
              SizedBox(height: 6),
              Text(label, style: TextStyle(fontSize: 11, color: kText), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countCard(String text) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(6)),
        child: Text(text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ),
    );
  }

  Widget _expiringCard(String name, String status) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: TextStyle(fontSize: 14)),
          Text(status, style: TextStyle(fontSize: 13, color: kTextLight)),
        ],
      ),
    );
  }

  Widget _wasteRow(String label, String value) {
    return Row(
      children: [
        SizedBox(width: 110, child: Text(label, style: TextStyle(fontSize: 13))),
        Text(value, style: TextStyle(fontSize: 13)),
      ],
    );
  }
}

// ─── ADD ITEM SCREEN ──────────────────────────────────────────────────────
class AddItemScreen extends StatefulWidget {
  final VoidCallback onSaved;
  AddItemScreen({required this.onSaved});

  @override
  _AddItemScreenState createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final nameCtrl = TextEditingController();
  final qtyCtrl = TextEditingController();
  DateTime? selectedDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            color: kCyan,
            padding: EdgeInsets.fromLTRB(16, 52, 16, 12),
            child: Row(
              children: [
                GestureDetector(onTap: widget.onSaved, child: Icon(Icons.arrow_back, color: Colors.white)),
                SizedBox(width: 16),
                Text('Add Item', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  SizedBox(height: 16),
                  _grayField(nameCtrl, 'Item name'),
                  SizedBox(height: 16),
                  GestureDetector(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(Duration(days: 7)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(Duration(days: 730)),
                        builder: (ctx, child) => Theme(
                          data: ThemeData.light().copyWith(colorScheme: ColorScheme.light(primary: kCyan)),
                          child: child!,
                        ),
                      );
                      if (date != null) setState(() => selectedDate = date);
                    },
                    child: Container(
                      decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(4)),
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            selectedDate == null
                              ? 'Expiry date'
                              : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                            style: TextStyle(color: selectedDate == null ? kTextLight : kText, fontSize: 15),
                          ),
                          Icon(Icons.calendar_month, color: kTextLight),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(4)),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: qtyCtrl,
                            decoration: InputDecoration(
                              hintText: 'Quantity',
                              hintStyle: TextStyle(color: kTextLight),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(right: 12),
                          child: Icon(Icons.check_circle_outline, color: kTextLight),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 32),
                  SizedBox(
                    width: 120,
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        padding: EdgeInsets.symmetric(vertical: 13),
                      ),
                      child: Text('Save', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _grayField(TextEditingController ctrl, String hint) {
    return Container(
      decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(4)),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: kTextLight),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  void _save() {
    if (nameCtrl.text.isEmpty || qtyCtrl.text.isEmpty || selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all fields'), backgroundColor: Colors.orange),
      );
      return;
    }
    foodItems.add(FoodItem(name: nameCtrl.text, expiryDate: selectedDate!, quantity: qtyCtrl.text));
    nameCtrl.clear();
    qtyCtrl.clear();
    setState(() => selectedDate = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Item saved!'), backgroundColor: kGreen),
    );
    widget.onSaved();
  }
}

// ─── INVENTORY SCREEN ─────────────────────────────────────────────────────
class InventoryScreen extends StatefulWidget {
  @override
  _InventoryScreenState createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            color: kCyan,
            padding: EdgeInsets.fromLTRB(16, 52, 16, 12),
            child: Row(
              children: [
                Icon(Icons.arrow_back, color: Colors.white),
                SizedBox(width: 16),
                Text('My inventory', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: foodItems.isEmpty
              ? Center(child: Text('No items in inventory', style: TextStyle(color: kTextLight)))
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: foodItems.length,
                  itemBuilder: (ctx, i) => _inventoryCard(foodItems[i]),
                ),
          ),
        ],
      ),
    );
  }

  Widget _inventoryCard(FoodItem item) {
    return Container(
      margin: EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(6)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Item name: ${item.name}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          SizedBox(height: 4),
          Text(
            'Expiry date : ${item.isExpired ? "Expired" : "${item.daysLeft} days left"}',
            style: TextStyle(fontSize: 13, color: item.isExpired ? kRed : kTextLight),
          ),
          SizedBox(height: 4),
          Text('Quantity: ${item.quantity}', style: TextStyle(fontSize: 13, color: kTextLight)),
          SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton(
                onPressed: () => _editItem(item),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kCyan, foregroundColor: Colors.white,
                  elevation: 0, minimumSize: Size(80, 36),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                child: Text('Edit', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              SizedBox(width: 12),
              ElevatedButton(
                onPressed: () => setState(() => foodItems.remove(item)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kRed, foregroundColor: Colors.white,
                  elevation: 0, minimumSize: Size(80, 36),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                child: Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _editItem(FoodItem item) {
    final nameCtrl = TextEditingController(text: item.name);
    final qtyCtrl = TextEditingController(text: item.quantity);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit Item', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(4)),
                child: TextField(controller: nameCtrl, decoration: InputDecoration(
                  hintText: 'Item name', border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                )),
              ),
              SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(4)),
                child: TextField(controller: qtyCtrl, decoration: InputDecoration(
                  hintText: 'Quantity', border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                )),
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() { item.name = nameCtrl.text; item.quantity = qtyCtrl.text; });
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kCyan, foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                  child: Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── PROFILE SCREEN ───────────────────────────────────────────────────────
class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            color: kCyan,
            padding: EdgeInsets.fromLTRB(16, 52, 16, 12),
            child: Row(
              children: [
                Icon(Icons.arrow_back, color: Colors.white),
                SizedBox(width: 16),
                Text('Profile', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  SizedBox(height: 16),
                  _profileRow(Icons.person_outline, 'Username'),
                  SizedBox(height: 14),
                  _profileRow(Icons.email_outlined, 'Email'),
                  SizedBox(height: 14),
                  _profileRow(Icons.edit_outlined, 'Edit Profile'),
                  SizedBox(height: 40),
                  GestureDetector(
                    onTap: () => Navigator.pushAndRemoveUntil(
                      context, MaterialPageRoute(builder: (_) => LoginScreen()), (_) => false),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(6)),
                      child: Text('Logout', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileRow(IconData icon, String label) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: kGrayCard, borderRadius: BorderRadius.circular(6)),
      child: Row(
        children: [
          Icon(icon, size: 22, color: kText),
          SizedBox(width: 14),
          Text(label, style: TextStyle(fontSize: 15, color: kText)),
        ],
      ),
    );
  }
}
