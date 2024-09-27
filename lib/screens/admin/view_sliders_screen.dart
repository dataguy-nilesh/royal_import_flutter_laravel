import 'package:app/constants/size_config.dart';
import 'package:app/constants/strings.dart';
import 'package:app/cubit/banner/banner-cubit.dart';
import 'package:app/cubit/banner/banner-state.dart';
import 'package:app/models/banner-list.dart';
import 'package:app/widgets/generic_action_card.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import 'add_sliders_screen.dart';

class ViewSliderPage extends StatefulWidget {
  const ViewSliderPage({super.key});

  @override
  State<ViewSliderPage> createState() => _ViewSliderPageState();
}

class _ViewSliderPageState extends State<ViewSliderPage> {
  List<ListData> list = [];

  @override
  void initState() {
    context.read<BannerCubit>().list();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('View Sliders'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddSliderPage(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<BannerCubit, BannerState>(listener: (context, state) {
        if (state is BannerLoaded) {
          if (state.bannerListModel.success!) {
            list = state.bannerListModel.data!;
          } else {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Something went wrong. Please try again!')));
          }
        } else if (state is BannersError) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Something went wrong. Please try again!')));
        } else if (state is DeleteBannerLoading) {
          showLoadingWidget(context);
        } else if (state is DeleteBannerLoaded) {
          Navigator.pop(context);
          if (state.deleteBannerModel.success!) {
            context.read<BannerCubit>().updateList();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.deleteBannerModel.message.toString())));
          }
        } else if (state is DeleteBannersError) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Something went wrong. Please try again!')));
        }
      }, builder: (context, state) {
        if (state is BannerLoading) {
          return const LoadingWidget();
        }
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (context, index) {
            print('${APIConst.bannerImage}${list[index].images}');
            return GenericActionCard(
                child: Row(children: [
                  CircleAvatar(child: Text("${index + 1}")),
                  const Gap(10),
                  // Expanded(
                  //     child: Text('${APIConst.bannerImage}${list[index].images}'))
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        '${APIConst.bannerImage}${list[index].images?.replaceAll('"', "").toString()}',
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox(
                          height: 80,
                          width: 80,
                          child: Icon(Icons.image_not_supported_outlined),
                        ),
                        width: SizeConfig.screenWidth * 0.8,
                        height: SizeConfig.screenWidth * 0.4,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ]),
                onDeleteConfirm: () =>
                    _deleteSliderImage(list[index].id.toString()));
          },
        );
      }),
    );
  }

  Future<void> _deleteSliderImage(String id) async {
    context.read<BannerCubit>().delete(id);
  }
}
