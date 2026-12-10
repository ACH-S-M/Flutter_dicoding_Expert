import 'package:ditonton/common/constants.dart';
import 'package:ditonton/presentation/widgets/network_poster.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_ui/material_ui.dart';

/// Kerangka halaman detail film dan TV series: poster di belakang, lembar
/// yang bisa ditarik berisi [children], dan tombol kembali di pojok kiri atas.
class DetailSheet extends StatelessWidget {
  final String? posterPath;
  final List<Widget> children;

  const DetailSheet({
    super.key,
    required this.posterPath,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Stack(
      children: [
        NetworkPoster(posterPath, width: screenWidth),
        Container(
          margin: const EdgeInsets.only(top: 48 + 8),
          child: DraggableScrollableSheet(
            minChildSize: 0.25,
            builder: (_, scrollController) => _SheetBody(
              scrollController: scrollController,
              children: children,
            ),
          ),
        ),
        const _BackButton(),
      ],
    );
  }
}

class _SheetBody extends StatelessWidget {
  final ScrollController scrollController;
  final List<Widget> children;

  const _SheetBody({required this.scrollController, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: richBlack,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: const EdgeInsets.only(left: 16, top: 16, right: 16),
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 16),
            child: SingleChildScrollView(
              controller: scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children,
              ),
            ),
          ),
          const _DragHandle(),
        ],
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Container(color: Colors.white, height: 4, width: 48),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CircleAvatar(
        backgroundColor: richBlack,
        foregroundColor: Colors.white,
        child: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }
}

/// Tombol tambah/hapus watchlist di halaman detail.
class WatchlistButton extends StatelessWidget {
  final bool isAddedWatchlist;
  final VoidCallback onPressed;

  const WatchlistButton({
    super.key,
    required this.isAddedWatchlist,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: const Key('watchlist_button'),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isAddedWatchlist ? Icons.check : Icons.add),
          const Text('Watchlist'),
        ],
      ),
    );
  }
}

/// Rating bintang 0-5 (dari skor TMDB 0-10) beserta [label] skornya.
class RatingRow extends StatelessWidget {
  final double voteAverage;
  final String label;

  const RatingRow({super.key, required this.voteAverage, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RatingBarIndicator(
          rating: voteAverage / 2,
          itemCount: 5,
          itemBuilder: (_, _) => const Icon(Icons.star, color: mikadoYellow),
          itemSize: 24,
        ),
        const SizedBox(width: 4),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

/// Satu poster di daftar rekomendasi.
typedef RecommendationItem = ({int id, String? posterPath});

/// Daftar poster rekomendasi yang digulir mendatar. Mengetuk poster membuka
/// halaman detail [routeName] untuk item tersebut, menggantikan halaman ini.
class RecommendationList extends StatelessWidget {
  final List<RecommendationItem> items;
  final String routeName;

  const RecommendationList({
    super.key,
    required this.items,
    required this.routeName,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Padding(
            padding: const EdgeInsets.all(4.0),
            child: InkWell(
              onTap: () => Navigator.pushReplacementNamed(
                context,
                routeName,
                arguments: item.id,
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                child: NetworkPoster(
                  item.posterPath,
                  width: 100,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
