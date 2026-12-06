import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:what_the_banana/common/logger.dart';
import 'package:what_the_banana/contents/counter/dual_counter_provider.dart';
import 'package:what_the_banana/gen/assets.gen.dart';
import 'package:what_the_banana/gen/fonts.gen.dart';
import 'package:what_the_banana/routes.dart';
import 'package:what_the_banana/ui/back_button.dart';
import 'package:what_the_banana/ui/single_rotating_image_painter.dart';

enum CounterMode { dual, youngPeaceSingle, youngPeaceDual }

class CounterScreen extends ConsumerStatefulWidget {
  const CounterScreen({this.mode = CounterMode.dual, super.key});

  final CounterMode mode;

  @override
  ConsumerState<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends ConsumerState<CounterScreen> {
  static const _welcomeMessage = '평화교회 청년부(4부) 예배에 오신 것을 환영합니다';
  static const _logoAreaHeight = 72.0;

  bool get _isYoungPeace => widget.mode != CounterMode.dual;
  bool get _isSingle => widget.mode == CounterMode.youngPeaceSingle;

  Offset dragStartOffset = Offset.zero;
  final leftTextController = TextEditingController();
  final rightTextController = TextEditingController();

  @override
  void dispose() {
    leftTextController.dispose();
    rightTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;

    final maxLines = _isYoungPeace ? 2 : 1;
    if (widget.mode == CounterMode.youngPeaceDual) {
      leftTextController.text = '아바드\n(27-)';
      rightTextController.text = '파카드\n(20-26)';
    }

    if (isPortrait) {
      return VerticalView(context, maxLines);
    } else {
      return HorizontalView(context, maxLines);
    }
  }

  Widget HorizontalView(BuildContext context, int maxLines) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: _isSingle
              ? _welcomeText(context, Colors.white)
              : Text(
                  _isYoungPeace ? _welcomeMessage : 'DUAL COUNTER',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: _isYoungPeace ? 40 : 60,
                  ),
                ),
          backgroundColor: Colors.black,
          leading: BackImage(context, color: Colors.white),
        ),
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Row(
              children: [
                FirstCounter(context, maxLines),
                if (!_isSingle) SecondCounter(context, maxLines),
              ],
            ),
            if (_isYoungPeace)
              Align(
                alignment: Alignment.topCenter,
                child: _youngPeaceLogo(
                  height: _isSingle ? _logoAreaHeight : null,
                ),
              ),
            SpecialView(context),
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: BackImage(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget VerticalView(BuildContext context, int maxLines) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: _isSingle
            ? _welcomeText(context, Colors.black)
            : const Text('DUAL COUNTER'),
        leading: BackImage(context),
        bottom: _isSingle
            ? PreferredSize(
                preferredSize: const Size.fromHeight(_logoAreaHeight),
                child: Center(child: _youngPeaceLogo(height: _logoAreaHeight)),
              )
            : null,
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(
              children: [
                FirstVerticalCounter(context, maxLines),
                GestureDetector(
                  onTap: () {
                    ref.read(dualCounterProvider.notifier).resetCount1();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Text('Clear', style: TextStyle(fontSize: 24.sp)),
                    ),
                  ),
                ),
              ],
            ),
            if (_isSingle)
              FittedBox(fit: BoxFit.scaleDown, child: _guideButton(context))
            else
              Column(
                children: [
                  SecondVerticalCounter(context, maxLines),
                  GestureDetector(
                    onTap: () {
                      ref.read(dualCounterProvider.notifier).resetCount2();
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: Text('Clear', style: TextStyle(fontSize: 24.sp)),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Padding SecondVerticalCounter(BuildContext context, int maxLines) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          ref.read(dualCounterProvider.notifier).incrementCount2();
        },
        onHorizontalDragDown: (details) {
          Log.i('onHorizontalDragDown');
          dragStartOffset = details.localPosition;
        },
        onHorizontalDragEnd: (details) {
          final changedOffset = details.localPosition;
          final dy = changedOffset.dy - dragStartOffset.dy;
          if (dy > 150) {
            ref.read(dualCounterProvider.notifier).decrementCount2();
          }
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(width: 2),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Container(
                width: MediaQuery.of(context).size.width,
                padding: const EdgeInsets.only(left: 24, right: 24, top: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: rightTextController,
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                      maxLines: maxLines,
                      cursorColor: Colors.black,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: context.tr('tap_description'),
                        hintStyle: const TextStyle(
                          fontSize: 24,
                          color: Colors.black,
                          height: 1,
                        ),
                        focusColor: Colors.white,
                        border: InputBorder.none,
                      ),
                    ),
                    const Divider(
                      color: Colors.black,
                      thickness: 2,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 48, bottom: 48),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      ref.watch(dualCounterProvider).right.toString(),
                      style: const TextStyle(
                        fontSize: 40,
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                    ),
                    const Icon(
                      Icons.touch_app,
                      color: Colors.black,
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

  Padding FirstVerticalCounter(BuildContext context, int maxLines) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          ref.read(dualCounterProvider.notifier).incrementCount1();
        },
        onHorizontalDragDown: (details) {
          Log.i('onHorizontalDragDown');
          dragStartOffset = details.localPosition;
        },
        onHorizontalDragEnd: (details) {
          final changedOffset = details.localPosition;
          final dy = changedOffset.dy - dragStartOffset.dy;
          if (dy > 150) {
            ref.read(dualCounterProvider.notifier).decrementCount1();
          }
        },
        child: Container(
          width: _isSingle ? double.infinity : null,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(width: 2),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              if (!_isSingle)
                Container(
                  width: MediaQuery.of(context).size.width,
                  padding: const EdgeInsets.only(left: 24, right: 24, top: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: leftTextController,
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          height: 1,
                        ),
                        maxLines: maxLines,
                        cursorColor: Colors.black,
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          hintText: context.tr('tap_description'),
                          hintStyle: const TextStyle(
                            fontSize: 24,
                            color: Colors.black,
                            height: 1,
                          ),
                          focusColor: Colors.white,
                          border: InputBorder.none,
                        ),
                      ),
                      const Divider(
                        color: Colors.black,
                        thickness: 2,
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 48, bottom: 48),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      ref.watch(dualCounterProvider).left.toString(),
                      style: const TextStyle(
                        fontSize: 40,
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                    ),
                    const Icon(
                      Icons.touch_app,
                      color: Colors.black,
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

  Widget SecondCounter(BuildContext context, int maxLines) {
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        width: MediaQuery.of(context).size.width / 2,
        padding: const EdgeInsets.only(left: 24, right: 24, top: 40),
        color: Colors.black,
        child: Column(
          children: [
            TextField(
              controller: rightTextController,
              style: const TextStyle(
                fontSize: 90,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                height: 1,
              ),
              enabled: !_isYoungPeace,
              maxLines: maxLines,
              cursorColor: Colors.white,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: context.tr('tap_description'),
                hintStyle: const TextStyle(fontSize: 24, color: Colors.white),
                focusColor: Colors.white,
                border: InputBorder.none,
              ),
            ),
            8.verticalSpace,
            const Divider(
              color: Colors.white,
              thickness: 2,
            ),
            GestureDetector(
              onPanDown: (_) {
                FocusScope.of(context).unfocus();
                ref.read(dualCounterProvider.notifier).incrementCount2();
                setState(() {
                  rightColor = Colors.white.withAlpha(70);
                });
              },
              onPanCancel: () {
                Log.i('뗄 때');
                setState(() {
                  rightColor = Colors.black;
                });
              },
              onHorizontalDragDown: (details) {
                Log.i('onHorizontalDragDown');
                dragStartOffset = details.localPosition;
              },
              onHorizontalDragEnd: (details) {
                final changedOffset = details.localPosition;
                final dy = changedOffset.dy - dragStartOffset.dy;
                if (dy > 150) {
                  ref.read(dualCounterProvider.notifier).decrementCount2();
                }
              },
              onHorizontalDragCancel: () {
                setState(() {
                  rightColor = Colors.black;
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: rightColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(100),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          ref.watch(dualCounterProvider).right.toString(),
                          style: const TextStyle(
                            fontSize: 140,
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            GestureDetector(
              onPanDown: (_) {
                FocusScope.of(context).unfocus();
                ref.read(dualCounterProvider.notifier).decrementCount2();
              },
              child: const Icon(
                Icons.remove_circle_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color leftColor = Colors.black;
  Color rightColor = Colors.black;

  Widget FirstCounter(BuildContext context, int maxLines) {
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        width: MediaQuery.sizeOf(context).width / (_isSingle ? 1 : 2),
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: _isSingle ? _logoAreaHeight : 40,
        ),
        color: Colors.black,
        child: Column(
          children: [
            if (!_isSingle)
              TextField(
                controller: leftTextController,
                style: const TextStyle(
                  fontSize: 90,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  height: 1,
                ),
                maxLines: maxLines,
                cursorColor: Colors.white,
                textAlign: TextAlign.center,
                enabled: !_isYoungPeace,
                decoration: InputDecoration(
                  hintText: context.tr('tap_description'),
                  hintStyle: const TextStyle(fontSize: 24, color: Colors.white),
                  focusColor: Colors.white,
                  border: InputBorder.none,
                ),
              ),
            8.verticalSpace,
            const Divider(
              color: Colors.white,
              thickness: 2,
            ),
            GestureDetector(
              onPanDown: (_) {
                FocusScope.of(context).unfocus();
                ref.read(dualCounterProvider.notifier).incrementCount1();
                setState(() {
                  leftColor = Colors.white.withAlpha(70);
                });
              },
              onPanCancel: () {
                Log.i('뗄 때');
                setState(() {
                  leftColor = Colors.black;
                });
              },
              onHorizontalDragDown: (details) {
                dragStartOffset = details.localPosition;
              },
              onHorizontalDragEnd: (details) {
                final changedOffset = details.localPosition;
                final dy = changedOffset.dy - dragStartOffset.dy;
                if (dy > 150) {
                  ref.read(dualCounterProvider.notifier).decrementCount1();
                }
              },
              onHorizontalDragCancel: () {
                setState(() {
                  leftColor = Colors.black;
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: leftColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(100),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          ref.watch(dualCounterProvider).left.toString(),
                          style: const TextStyle(
                            fontSize: 140,
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            GestureDetector(
              onPanDown: (_) {
                FocusScope.of(context).unfocus();
                ref.read(dualCounterProvider.notifier).decrementCount1();
              },
              child: const Icon(
                Icons.remove_circle_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Visibility SpecialView(BuildContext context) {
    return Visibility(
      visible: _isYoungPeace,
      child: SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: _guideButton(context),
        ),
      ),
    );
  }

  Widget _youngPeaceLogo({double? height}) {
    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.only(top: 30),
        child: RotatingImageWidget(
          imagePath: Assets.images.youngPeaceWhite.path,
          width: 400,
          height: 236,
        ),
      ),
    );
  }

  Widget _welcomeText(BuildContext context, Color color) {
    return GestureDetector(
      onLongPress: () => unawaited(_openLegacyCounter(context)),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          _welcomeMessage,
          style: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(
            color: color,
            fontSize: 40,
          ),
        ),
      ),
    );
  }

  Future<void> _openLegacyCounter(BuildContext context) async {
    await context.push<void>(
      Routes.counter,
      extra: CounterMode.youngPeaceDual.name,
    );
  }

  Widget _guideButton(BuildContext context) {
    return GestureDetector(
      onTap: () => unawaited(showGuideDialog(context)),
      onLongPress: () {},
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white, width: 4),
          borderRadius: BorderRadius.circular(16),
          color: Colors.black,
        ),
        child: const Text(
          '처음 왔어요',
          style: TextStyle(color: Colors.white, fontSize: 48, height: 1),
        ),
      ),
    );
  }

  Future<void> showGuideDialog(BuildContext context) async {
    final openLegacyCounter = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        const title = Text(
          '$_welcomeMessage!',
          style: TextStyle(fontFamily: FontFamily.inter, fontSize: 30),
        );
        return AlertDialog(
          title: _isSingle
              ? GestureDetector(
                  onLongPress: () => Navigator.of(dialogContext).pop(true),
                  child: title,
                )
              : title,
          backgroundColor: Colors.white,
          content: const Text(
            '교회 등록과 모임 참여에 관심이 있으시면\n'
            '앞쪽의 안내위원에게 말씀해 주세요!',
            style: TextStyle(
              color: Colors.black,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
    if ((openLegacyCounter ?? false) && context.mounted) {
      await _openLegacyCounter(context);
    }
  }
}
