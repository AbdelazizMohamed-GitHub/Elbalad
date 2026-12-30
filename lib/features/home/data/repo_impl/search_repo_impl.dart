import 'package:elbalad_app/core/app/model/service_provider_model.dart';
import 'package:elbalad_app/features/home/domin/repo/search_repo.dart';

class SearchRepoImpl implements SearchRepo {
  @override
  List<ServiceProviderModel> searchHerafi({
    required String query,
    required List<ServiceProviderModel> allHerafiList,
    required String selectedCategory,
  }) {
    final words = _normalize(
      query,
    ).split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();

    return allHerafiList.where((elBald) {
      final text = _normalize('${elBald.name} ${elBald.description ?? ''}');
      final matchesQuery = words.isEmpty || words.any(text.contains);

      final matchesCategory =
          selectedCategory == 'الكل' ||
          (elBald.jobTitle?.contains(selectedCategory) ?? false);

      return matchesQuery && matchesCategory;
    }).toList();
  }

  String _normalize(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r'[\u064B-\u0652\u0640]'), '')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');
}
