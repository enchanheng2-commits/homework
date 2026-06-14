
import 'package:app1/asyne_module/dark_logic.dart';
import 'package:app1/asyne_module/gridstyle_logic.dart';
import 'package:provider/provider.dart';

import 'product_detail_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'product_model.dart';
import 'product_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _scroller = ScrollController();

  bool _showIcon = false;

  bool _isGridStyle = true;

  bool _dark =false;

  @override
  void initState() {
    super.initState();
    _scroller.addListener((){
      if(_scroller.position.pixels>500){
        setState(() {
          _showIcon = true;
        });
      }
      else{
        setState(() {
          _showIcon=false;
        });
      }
    });
  }

  final _searchCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {

     _dark = context.watch<DarkLogic>().dark;
    _isGridStyle = context.watch<GridstyleLogic>().isGridStyle;

    return Scaffold(
      appBar: AppBar(
        title:TextField(
          controller: _searchCtrl,
          decoration: InputDecoration(
           prefixIcon: Icon(Icons.search),
           hintText: "Search",
          ),
          onSubmitted: (text){
            setState(() {
              _futureData = _service.search(_searchCtrl.text.trim());
            });
          },
        ),
      ),
      body: _builBody(),
      floatingActionButton: _showIcon ? _buildFloating() : null,
    );
  }

  Widget _buildFloating(){
    return FloatingActionButton(
      shape: CircleBorder(),
      onPressed: () {
      _scroller.animateTo(
        0.0, 
        duration: Duration(milliseconds: 1000), 
        curve: Curves.easeInOut,
        );
      },
      child: Icon(Icons.arrow_upward),
    );
  }

  final _service = ProductService();

  late Future<List<ProductModel>> _futureData = _service.search(
    _searchCtrl.text.trim(),
  );

  Widget _builBody(){
    return Center(
      child: RefreshIndicator( 
        onRefresh: () async{
          setState(() {
            _futureData = _service.search(_searchCtrl.text.trim() );
          });

        },
        
      child: FutureBuilder<List<ProductModel>>( 
        future: _futureData, 
        builder: (context,snapshot){
         
          if(snapshot.hasError){
            return _buildErrorMessage(snapshot.error.toString());
          }

          
           if(snapshot.connectionState == ConnectionState.done){
            return _buildGridView(snapshot.data);
          }
          else{
            return _buildLoading();
          }
        }
      ),
    ),
  );
} 

Widget _buildLoading(){
 

  bool islandscape = MediaQuery.of(context).orientation == Orientation.landscape; 

  double screenWidth = MediaQuery.of(context).size.width;

  return Skeletonizer(
    child: GridView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth> 1200 ? ((screenWidth -1200) / 2) :8,
      ),
      controller: _scroller,
      physics: BouncingScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _isGridStyle ? (islandscape ? 4: 2):1,
        childAspectRatio: _isGridStyle ? 2 / 3 : 5 / 4,
      ), 
      itemCount: 20,
      itemBuilder: (context,index){
        return Card(
          child: Column(
            children: [
              Expanded(
                child: Container(color: Colors.grey.shade200,)
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  "title title title title title title ", 
                maxLines: 1, 
                overflow: TextOverflow.ellipsis,
                ),
            
              ),
            
              Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  "price price", 
                maxLines: 1, 
                overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      }
    ),
  );
}


Widget _buildGridView(List<ProductModel>? items){
  if (items == null ){
    return Center(child: Icon(Icons.list));
  }

  bool islandscape = MediaQuery.of(context).orientation == Orientation.landscape; 

  double screenWidth = MediaQuery.of(context).size.width;

  return GridView.builder(
    padding: EdgeInsets.symmetric(
      horizontal: screenWidth> 1200 ? ((screenWidth -1200) / 2) :8,
    ),
    controller: _scroller,
    physics: BouncingScrollPhysics(),
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: _isGridStyle ? (islandscape ? 4: 2):1,
      childAspectRatio: _isGridStyle ? 2 / 3 : 5 / 4,
    ), 
    itemCount: items.length,
    itemBuilder: (context,index){
      final item = items[index];
      return InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder:(context) => ProductDetailScreen(item)),
          );
        },
        child: Card(
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                  imageUrl: item.images[0],
                  placeholder: (_,_)=> Container(color: Colors.grey),
                  errorWidget: (_,_,_) => Container(color: Colors.grey.shade800),
                  fit: BoxFit.cover,
                  width: double.maxFinite,
                ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis,),

              ),

              Padding(
                padding: EdgeInsets.all(8),
                child: Text("USD ${item.price}", maxLines: 1, overflow: TextOverflow.ellipsis,),
              ),
            ],
          ),
        ),
      );
    }
  );
}


Widget _buildErrorMessage(String error){
  return Padding(
    padding: const EdgeInsets.all(8),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Error $error"),
        FilledButton.icon(
          onPressed:(){
            setState(() {
              _futureData = _service.search(_searchCtrl.text.trim());
            });
          } ,
           label: Text("RETRY")),
      ],
    ),
  );
}
}
