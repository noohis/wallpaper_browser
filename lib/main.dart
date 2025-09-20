import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final screens = [
    BrowserScreen(),
    StoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.web), label: "Browser"),
          BottomNavigationBarItem(icon: Icon(Icons.wallpaper), label: "Wallpapers"),
        ],
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

class BrowserScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const WebView(
      initialUrl: 'https://google.com',
      javascriptMode: JavascriptMode.unrestricted,
    );
  }
}

class StoreScreen extends StatefulWidget {
  @override
  _StoreScreenState createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final InAppPurchase _iap = InAppPurchase.instance;
  List<ProductDetails> _products = [];
  Set<String> _purchased = {};

  final wallpapers = {
    'wallpaper_1': 'https://picsum.photos/400/800',
    'wallpaper_2': 'https://picsum.photos/401/801',
    'wallpaper_3': 'https://picsum.photos/402/802',
  };

  @override
  void initState() {
    super.initState();
    _initialize();
    _iap.purchaseStream.listen((purchases) {
      for (final purchase in purchases) {
        if (purchase.status == PurchaseStatus.purchased) {
          setState(() {
            _purchased.add(purchase.productID);
          });
        }
      }
    });
  }

  Future<void> _initialize() async {
    final bool available = await _iap.isAvailable();
    if (available) {
      const Set<String> ids = {'wallpaper_1', 'wallpaper_2', 'wallpaper_3'};
      final ProductDetailsResponse response = await _iap.queryProductDetails(ids);
      setState(() {
        _products = response.productDetails;
      });
    }
  }

  void _buyProduct(ProductDetails product) {
    final PurchaseParam purchaseParam = PurchaseParam(productDetails: product);
    _iap.buyConsumable(purchaseParam: purchaseParam);
  }

  @override
  Widget build(BuildContext context) {
    if (_products.isEmpty) {
      return Center(child: CircularProgressIndicator());
    }

    return GridView.builder(
      padding: EdgeInsets.all(10),
      itemCount: _products.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final product = _products[index];
        final wallpaperUrl = wallpapers[product.id] ?? '';
        final isPurchased = _purchased.contains(product.id);

        return Column(
          children: [
            Expanded(child: Image.network(wallpaperUrl, fit: BoxFit.cover)),
            ElevatedButton(
              onPressed: () {
                if (isPurchased) {
                  // Replace with download logic
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Downloading ${product.id}...")),
                  );
                } else {
                  _buyProduct(product);
                }
              },
              child: Text(isPurchased ? "Download" : "Buy ${product.price}"),
            ),
          ],
        );
      },
    );
  }
}
