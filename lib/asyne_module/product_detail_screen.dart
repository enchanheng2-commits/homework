import 'package:app1/asyne_module/product_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';

import 'url_util.dart';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel item;

  const ProductDetailScreen(this.item, {super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _urlUtil = UrlUtil();

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Scaffold(
      appBar: AppBar(title: Text("Product Detail")),
      body: ListView(
        padding: EdgeInsets.all(8),
        children: [
          _buildSlideShow(),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: ListTile(
                    leading: Icon(Icons.shopping_cart),
                    title: Text(item.title),
                  ),
                ),
              ),
              Card(
                color: Theme.of(context).colorScheme.inversePrimary,
                child: IconButton(
                  onPressed: () async {
                    const phoneNumber = "012345678";
                    await _urlUtil.open(Uri(scheme: 'tel', path: phoneNumber));
                  },
                  icon: Icon(Icons.call),
                ),
              ),
            ],
          ),
          Card(child: ListTile(title: Text(item.description))),
          Card(
            child: ListTile(
              leading: Icon(Icons.category),
              title: Text(item.category.name),
            ),
          ),

          Row(
            children: [
              Expanded(
                child: Card(
                  child: ListTile(
                    leading: FaIcon(FontAwesomeIcons.dollarSign),
                    title: Text(item.price.toDouble().toStringAsFixed(2)),
                  ),
                ),
              ),
              Card(
                color: Theme.of(context).colorScheme.inversePrimary,
                child: TextButton.icon(
                  onPressed: () async {
                    final map = Uri.parse(
                      "https://www.google.com/maps/place/National+Olympic+Stadium/@11.5635687,104.9142516,3908m/data=!3m1!1e3!4m6!3m5!1s0x310951165ff4e519:0xe27c9eb725bf4eb!8m2!3d11.558333!4d104.9121024!16zL20vMDZmNzZt?entry=ttu&g_ep=EgoyMDI2MDUyMC4wIKXMDSoASAFQAw%3D%3D",
                    );
                    await _urlUtil.open(map);
                  },
                  label: Text("Location"),
                  icon: FaIcon(FontAwesomeIcons.map),
                ),
              ),
            ],
          ),
          FilledButton.icon(
            onPressed: () {},
            label: Text("Add To Cart"),
            icon: FaIcon(FontAwesomeIcons.cartPlus),
          ),
        ],
      ),
    );
  }

  Widget _buildSlideShow() {
    final images = widget.item.images;
    return CarouselSlider.builder(
      options: CarouselOptions(enlargeCenterPage: true, aspectRatio: 1.0),
      itemCount: images.length,
      itemBuilder: (context, index, viewIndex) {
        final pic = images[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedNetworkImage(
            imageUrl: pic,
            placeholder: (_, _) => Container(color: Colors.grey),
            errorWidget: (_, _, _) => Container(color: Colors.grey.shade800),
            fit: BoxFit.cover,
            width: double.maxFinite,
          ),
        );
      },
    );
  }
}
