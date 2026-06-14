import 'package:app1/asyne_module/gridstyle_logic.dart';
import 'movie_detail_screen.dart';
import 'movie_service.dart';
import 'the_movie_model.dart';
import 'package:provider/provider.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class MovieScreen extends StatefulWidget {
  const MovieScreen({super.key});

  @override
  State<MovieScreen> createState() => _MovieScreenState();
}

class _MovieScreenState extends State<MovieScreen> {
  final _scroller = ScrollController();

  bool _showIcon = false;

  bool _isGridStyle = true;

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
  @override
  Widget build(BuildContext context) {

    _isGridStyle = context.watch<GridstyleLogic>().isGridStyle;

    return Scaffold(
      appBar: AppBar(
        title: Text("Movie Screen"),
        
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

  final _service = MovieService();

  late Future<TheMovieModel> _futureData = _service.read();

  Widget _builBody(){
    return Center(
      child: RefreshIndicator( 
        onRefresh: () async{
          setState(() {
            _futureData = _service.read();
          });

        },
        
      child: FutureBuilder<TheMovieModel>( 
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


Widget _buildGridView(TheMovieModel? data){
  if (data == null ){
    return Center(child: Icon(Icons.list));
  }

  final items = data.results;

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
            MaterialPageRoute(builder:(context) => MovieDetailScreen(movieId: item.id.toString())),
          );
        },
        child: Card(
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                  imageUrl: "https://image.tmdb.org/t/p/w500/${item.posterPath}",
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
                child: Text("Rating ${item.voteAverage.toStringAsFixed(1)}", maxLines: 1, overflow: TextOverflow.ellipsis,),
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
              _futureData = _service.read();
            });
          } ,
           label: Text("RETRY")),
      ],
    ),
  );
}
}
