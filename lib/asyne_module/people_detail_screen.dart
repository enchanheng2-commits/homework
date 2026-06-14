import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'people_detail_model.dart';
import 'people_service.dart';
import 'url_util.dart';

class PeopleDetailScreen extends StatefulWidget {
  final String peopleId;

  const PeopleDetailScreen({super.key, required this.peopleId});

  @override
  State<PeopleDetailScreen> createState() => _PeopleDetailScreenState();
}

class _PeopleDetailScreenState extends State<PeopleDetailScreen> {
  final _service = PeopleService();
  final _urlUtil = UrlUtil();

  late Future<PeopleDetailModel> _futureData = _service.get(widget.peopleId);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("People Detail")),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<PeopleDetailModel>(
          future: _futureData,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _buildErrorMessage(snapshot.error.toString());
            }

            if (snapshot.connectionState != ConnectionState.done) {
              return _buildSkeletonLoading();
            }

            final item = snapshot.data;
            if (item == null) {
              return _buildErrorMessage("No person data found.");
            }

            return _buildContent(item);
          },
        ),
      ),
    );
  }

  Future<void> _reload() async {
    setState(() {
      _futureData = _service.get(widget.peopleId);
    });
    await _futureData;
  }

  Widget _buildContent(PeopleDetailModel item) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.all(8),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildProfileImage(item.profilePath),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.72),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _subtitleText(item),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(item.name),
                  subtitle: Text(_subtitleText(item)),
                ),
              ),
            ),
            Card(
              color: Theme.of(context).colorScheme.inversePrimary,
              child: IconButton(
                onPressed: () {
                  final homepage = (item.homepage ?? "").trim();
                  if (homepage.isNotEmpty) {
                    _urlUtil.open(Uri.parse(homepage));
                  } else if ((item.imdbId ?? "").trim().isNotEmpty) {
                    _urlUtil.open(
                      Uri.parse("https://www.imdb.com/name/${item.imdbId}"),
                    );
                  }
                },
                icon: const Icon(Icons.open_in_new),
              ),
            ),
          ],
        ),
        _buildQuickStats(context, item),
        const SizedBox(height: 8),
        _buildInfoCard(
          context,
          title: "Profile",
          children: [
            _buildInfoTile("Known for", item.knownForDepartment),
            _buildInfoTile("Birthday", _formatDate(item.birthday)),
            _buildInfoTile("Deathday", _formatDate(item.deathday)),
            _buildInfoTile("Place of birth", item.placeOfBirth),
            _buildInfoTile("IMDb ID", item.imdbId),
            _buildInfoTile("Homepage", item.homepage),
          ],
        ),
        const SizedBox(height: 16),
        _buildBiographyCard(context, item.biography),
        if (item.alsoKnownAs.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildAliasesCard(context, item.alsoKnownAs),
        ],
        const SizedBox(height: 16),
        _buildActionRow(context, item),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildQuickStats(BuildContext context, PeopleDetailModel item) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _statCard(
          context,
          "Popularity",
          item.popularity.toStringAsFixed(1),
          Icons.trending_up,
        ),
        _statCard(context, "Gender", _genderText(item.gender), Icons.person),
        _statCard(context, "ID", item.id.toString(), Icons.numbers),
      ],
    );
  }

  Widget _statCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return SizedBox(
      width: 180,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      value.isEmpty ? "-" : value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(String label, String? value) {
    final displayValue = (value == null || value.trim().isEmpty)
        ? "Not available"
        : value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(displayValue)),
        ],
      ),
    );
  }

  Widget _buildBiographyCard(BuildContext context, String biography) {
    final text = biography.trim().isEmpty
        ? "Biography is not available for this person."
        : biography;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Biography", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAliasesCard(BuildContext context, List<String> aliases) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Also known as",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: aliases
                  .map(
                    (alias) => Chip(
                      label: Text(alias),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionRow(BuildContext context, PeopleDetailModel item) {
    final actions = <Widget>[];

    if ((item.homepage ?? "").trim().isNotEmpty) {
      actions.add(
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _urlUtil.open(Uri.parse(item.homepage!)),
            icon: const Icon(Icons.language),
            label: const Text("Open Homepage"),
          ),
        ),
      );
    }

    if ((item.imdbId ?? "").trim().isNotEmpty) {
      actions.add(const SizedBox(width: 12));
      actions.add(
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _urlUtil.open(
              Uri.parse("https://www.imdb.com/name/${item.imdbId}"),
            ),
            icon: const Icon(Icons.open_in_new),
            label: const Text("Open IMDb"),
          ),
        ),
      );
    }

    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(children: actions);
  }

  Widget _buildProfileImage(String? profilePath) {
    final imagePath = profilePath ?? "";

    if (imagePath.isEmpty) {
      return Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Icon(Icons.person, size: 120),
      );
    }

    return CachedNetworkImage(
      imageUrl: "https://image.tmdb.org/t/p/w780$imagePath",
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      errorWidget: (_, __, ___) => Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Icon(Icons.person, size: 120),
      ),
    );
  }

  String _subtitleText(PeopleDetailModel item) {
    final parts = <String>[
      if (item.knownForDepartment.isNotEmpty) item.knownForDepartment,
      if (item.placeOfBirth != null && item.placeOfBirth!.trim().isNotEmpty)
        item.placeOfBirth!,
      if (item.birthday != null) "Born ${_formatDate(item.birthday)}",
    ];

    if (parts.isEmpty) {
      return "Popular people profile";
    }

    return parts.join(" • ");
  }

  String _genderText(int gender) {
    switch (gender) {
      case 1:
        return "Female";
      case 2:
        return "Male";
      default:
        return "Unknown";
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) {
      return "";
    }

    return "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  Widget _buildSkeletonLoading() {
    return Skeletonizer(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.all(8),
        children: [
          Container(
            width: double.infinity,
            height: 520,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: const Text("People Name"),
                    subtitle: const Text("Popular person profile"),
                  ),
                ),
              ),
              Card(
                child: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.open_in_new),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: const [
              _SkeletonStatCard(),
              _SkeletonStatCard(),
              _SkeletonStatCard(),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Profile"),
                  SizedBox(height: 12),
                  Text("Known for"),
                  SizedBox(height: 8),
                  Text("Birthday"),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Biography"),
                  SizedBox(height: 12),
                  Text("Loading biography data..."),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 12),
            Text("Error $error", textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                setState(() {
                  _futureData = _service.get(widget.peopleId);
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text("RETRY"),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonStatCard extends StatelessWidget {
  const _SkeletonStatCard();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(width: 24, height: 24, color: Colors.grey.shade300),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 12,
                      width: 60,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 16,
                      width: 100,
                      color: Colors.grey.shade300,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
