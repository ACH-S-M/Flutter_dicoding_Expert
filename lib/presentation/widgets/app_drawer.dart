import 'package:ditonton/presentation/pages/about_page.dart';
import 'package:ditonton/presentation/pages/home_movie_page.dart';
import 'package:ditonton/presentation/pages/home_tv_page.dart';
import 'package:ditonton/presentation/pages/watchlist_movies_page.dart';
import 'package:ditonton/presentation/pages/watchlist_tvs_page.dart';
import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  /// Route halaman utama yang sedang aktif ([HomeMoviePage.ROUTE_NAME] atau
  /// [HomeTvPage.ROUTE_NAME]).
  final String currentRoute;

  const AppDrawer({super.key, required this.currentRoute});

  void _openHome(BuildContext context, String route) {
    Navigator.pop(context);
    if (route != currentRoute) {
      Navigator.pushReplacementNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      // ListView (bukan Column) supaya tidak overflow di layar yang pendek.
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            currentAccountPicture: CircleAvatar(
              backgroundImage: AssetImage('assets/circle-g.png'),
              backgroundColor: Colors.grey.shade900,
            ),
            accountName: Text('Ditonton'),
            accountEmail: Text('ditonton@dicoding.com'),
            decoration: BoxDecoration(
              color: Colors.grey.shade900,
            ),
          ),
          ListTile(
            leading: Icon(Icons.movie),
            title: Text('Movies'),
            selected: currentRoute == HomeMoviePage.ROUTE_NAME,
            onTap: () => _openHome(context, HomeMoviePage.ROUTE_NAME),
          ),
          ListTile(
            leading: Icon(Icons.live_tv),
            title: Text('TV Series'),
            selected: currentRoute == HomeTvPage.ROUTE_NAME,
            onTap: () => _openHome(context, HomeTvPage.ROUTE_NAME),
          ),
          ListTile(
            leading: Icon(Icons.save_alt),
            title: Text('Watchlist Movies'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, WatchlistMoviesPage.ROUTE_NAME);
            },
          ),
          ListTile(
            leading: Icon(Icons.video_library_outlined),
            title: Text('Watchlist TV Series'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, WatchlistTvsPage.ROUTE_NAME);
            },
          ),
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('About'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AboutPage.ROUTE_NAME);
            },
          ),
        ],
      ),
    );
  }
}
