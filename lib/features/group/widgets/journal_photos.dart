import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../common/models/journal_entry.dart';
import '../../../common/widgets/place_photo.dart';
import '../../../core/services/image_cache.dart';
import '../../../l10n/l10n.dart';
import '../../../common/widgets/app_toast.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../core/constants/sizes.dart';

/// One journal photo, cropped to fill its box.
class JournalImage extends StatelessWidget {
  const JournalImage({super.key, required this.photo, this.fit = BoxFit.cover});

  final JournalPhoto photo;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final fill = Theme.of(context).colorScheme.surfaceContainerHigh;
    return LayoutBuilder(
      builder: (context, box) => CachedNetworkImage(
        imageUrl: photo.url,
        cacheManager: imageCacheManager,
        // Full size when the whole photo is shown (contain), e.g. zoomed.
        memCacheWidth:
            fit == BoxFit.cover ? coverCacheWidth(context, box) : null,
        fit: fit,
        placeholder: (_, __) => ColoredBox(color: fill),
        errorWidget: (_, __, ___) => ColoredBox(
          color: fill,
          child: const Center(child: AppIcon(AppIcons.brokenImage)),
        ),
      ),
    );
  }
}

/// Full-screen photos: swipe between them, pinch to zoom. [caption] puts
/// a line under a photo (who, the note), [actions] buttons above it.
Future<void> showJournalPhotoViewer(
  BuildContext context,
  List<JournalPhoto> photos, {
  int initial = 0,
  String? Function(int index)? caption,
  List<Widget> Function(BuildContext context, int index)? actions,
}) {
  return showDialog<void>(
    context: context,
    useSafeArea: false,
    barrierColor: Colors.black,
    builder: (_) => _PhotoViewer(
      photos: photos,
      initial: initial,
      caption: caption,
      actions: actions,
    ),
  );
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({
    required this.photos,
    required this.initial,
    this.caption,
    this.actions,
  });

  final List<JournalPhoto> photos;
  final int initial;
  final String? Function(int index)? caption;
  final List<Widget> Function(BuildContext context, int index)? actions;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final _controller = PageController(initialPage: widget.initial);
  late int _page = widget.initial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.photos.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => InteractiveViewer(
              maxScale: 4,
              child: Center(
                child: Semantics(
                  image: true,
                  label: l10n.journalPhotoOf(i + 1, widget.photos.length),
                  child: JournalImage(
                      photo: widget.photos[i], fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.space8),
              child: Row(
                children: [
                  if (widget.photos.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(left: AppSizes.space8),
                      child: Text(
                        '${_page + 1} / ${widget.photos.length}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  const Spacer(),
                  ...?widget.actions?.call(context, _page),
                  IconButton(
                    tooltip: l10n.close,
                    color: Colors.white,
                    icon: const AppIcon(AppIcons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
          if (widget.caption?.call(_page) case final text?)
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSizes.space16, 0, AppSizes.space16, AppSizes.space16),
                  child: Text(text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, height: 1.4)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Hands [photos] to the system share sheet, where "Save image(s)" puts
/// them into the phone's photos (iOS and Android alike). Files come from
/// the image cache, so photos already seen are not downloaded again.
Future<void> shareJournalPhotos(
    BuildContext context, List<JournalPhoto> photos) async {
  if (photos.isEmpty) return;
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  if (photos.length > 1) {
    messenger?.toast(l10n.albumPreparing);
  }
  try {
    // shortcut: downloads one after the other and holds all paths; fine
    // for a trip's few hundred photos, batch it if albums get far bigger.
    final files = [
      for (final p in photos)
        XFile((await imageCacheManager.getSingleFile(p.url)).path,
            mimeType: 'image/jpeg'),
    ];
    messenger?.hideCurrentSnackBar();
    await SharePlus.instance
        .share(ShareParams(files: files, sharePositionOrigin: origin));
  } catch (_) {
    messenger?.toast(l10n.errorGeneric, tone: ToastTone.error);
  }
}
