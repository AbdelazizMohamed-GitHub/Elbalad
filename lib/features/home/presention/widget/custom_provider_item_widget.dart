import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elbalad_app/core/app/model/service_provider_model.dart';
import 'package:elbalad_app/core/app/theme/app_colors.dart';
import 'package:elbalad_app/core/app/utils/app_functions.dart';
import 'package:elbalad_app/core/router/app_routes.dart';
import 'package:elbalad_app/core/app/theme/app_style.dart';
import 'package:elbalad_app/core/loading/custom_image_loading.dart';
import 'package:elbalad_app/core/widget/custom_provider_jobtitle_widget.dart';
import 'package:intl/intl.dart';

class CustomProviderItemWidget extends StatelessWidget {
  const CustomProviderItemWidget({super.key, required this.provider});
  final ServiceProviderModel provider;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(AppRoutes.profile, extra: provider);
      },
      child: AspectRatio(
        aspectRatio: 10 / 3,

        child: Card(
          margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                AspectRatio(
                  aspectRatio: 4 / 5,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(width: 0.8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CustomImageLoading(
                        imageUrl: provider.imageUrl,
                        width: 120,
                        height: double.infinity,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (provider.reviewsCount > 10 &&
                              provider.rating >= 4)
                            Icon(
                              Icons.verified,
                              color: AppColors.secondaryColor,
                              size: 20,
                            ),
                          SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              provider.name,
                              style: AppStyles.text16Bold,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryColor.withValues(
                                alpha: 0.3,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  NumberFormat.decimalPattern(
                                    Localizations.localeOf(context).toString(),
                                  ).format(provider.rating),
                                  style: AppStyles.text12Bold,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      CustomProviderJobtitleWidget(
                        jobTitle: provider.jobTitle ?? [],
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                provider.latitude != null &&
                                        provider.longitude != null
                                    ? Icons.location_on
                                    : Icons.location_off,
                              ),
                              SizedBox(
                                width: 130,
                                child: Text(
                                  provider.location?.trim().isNotEmpty == true
                                      ? provider.location!
                                      : provider.latitude != null &&
                                            provider.longitude != null
                                      ? 'موقع على الخريطة'
                                      : 'لا يوجد عنوان',
                                  style: AppStyles.text12Bold,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            width: 60,
                            height: 30,

                            decoration: BoxDecoration(
                              color: AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              onPressed: () =>
                                  AppFunctions.openUrlFromExternalApplication(
                                    context: context,
                                    url: provider.phoneNumber,
                                    type: ExternalApplicationUrlType.phone,
                                  ),
                              icon: Icon(Icons.phone, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
