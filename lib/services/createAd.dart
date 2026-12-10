import 'dart:convert';

import 'package:http/http.dart' as http;

// Google AdSense API client using HTTP requests.
class GoogleAdsApi {
  // API key for authentication.
  final String _apiKey;

  // Base URL for AdSense API.
  final String _apiUrl = 'https://www.googleapis.com/adsense/v2';

  // Creates a new instance of [GoogleAdsApi] with the given API key.
  GoogleAdsApi(this._apiKey);

  // Creates a new campaign
  // [campaignName] - Name of the campaign.
  // [advertisingChannelType] - Advertising channel type.
  // [status] - Status of the campaign.
  // [deadline] - Deadline in milliseconds.
  // [dailyBudget] - Daily budget in micros.
  Future<void> createCampaign({
    required String campaignName,
    required String advertisingChannelType,
    required String status,
    required int deadline,
    required int dailyBudget,
  }) async {
    final url = '$_apiUrl/campaigns';
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
    };
    final data = {
      'name': campaignName,
      'advertisingChannelType': advertisingChannelType,
      'status': status,
      'endDate': DateTime.now().add(Duration(milliseconds: deadline)).toIso8601String(),
      'dailyBudget': {
        'microAmount': dailyBudget,
      },
    };

    final response = await http.post(Uri.parse(url), headers: headers, body: jsonEncode(data));

    if (response.statusCode != 200) {
      throw Exception('Failed to create campaign');
    }
  }

  // Creates a new ad group.
  //
  // [adGroupName] - Name of the ad group.
  // [campaignId] - ID of the campaign.
  // [status] - Status of the ad group.
  Future<void> createAdGroup({
    required String adGroupName,
    required String campaignId,
    required String status,
  }) async {
    final url = '$_apiUrl/adgroups';
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
    };
    final data = {
      'name': adGroupName,
      'campaignId': campaignId,
      'status': status,
    };

    final response = await http.post(Uri.parse(url), headers: headers, body: jsonEncode(data));

    if (response.statusCode != 200) {
      throw Exception('Failed to create ad group');
    }
  }

  // Creates a new ad.
  //[adGroupId] - ID of the ad group.
  // [status] - Status of the ad.
  // [finalUrl] - Final URL of the ad.
  // [displayUrl] - Display URL of the ad.
  // [description] - Description of the ad.
  // [headline] - Headline of the ad.
  // [imageUrls] - List of image URLs.
  // [price] - Price of the ad.
  // [dynamicLink] - Dynamic link of the ad.
  Future<void> createAd({
    required String adGroupId,
    required String status,
    required String finalUrl,
    required String displayUrl,
    required String description,
    required String headline,
    required List<String> imageUrls,
    required int price,
    required String dynamicLink,
  }) async {
    final url = '$_apiUrl/ads';
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
    };
    final data = {
      'adGroupId': adGroupId,
      'status': status,
      'adContent': {
        'finalUrls': [finalUrl],
        'displayUrl': displayUrl,
        'description': description,
        'headline': headline,
        'images': imageUrls.map((imageUrl) => {'url': imageUrl}).toList(),
        'price': {
          'amount': price,
          'currencyCode': 'USD',
        },
        'dynamicLink': dynamicLink,
      },
    };

    final response = await http.post(Uri.parse(url), headers: headers, body: jsonEncode(data));

    if (response.statusCode != 200) {
      throw Exception('Failed to create ad');
    }
  }
}
/*
 final googleAdsApi = GoogleAdsApi('AIzaSyAcTgmK-hN2tAyW9qXmmDofJddRMxTd32I');

  await googleAdsApi.createCampaign(
    campaignName: 'My Campaign',
    advertisingChannelType: 'DISPLAY',
    status: 'ENABLED',
    deadline: 1643723900000, // February 10, 2023
    dailyBudget: 1000000, // 1 million micros
  );

  await googleAdsApi.createAdGroup(
    adGroupName: 'My Ad Group',
    campaignId: '1234567890',
    status: 'ENABLED',
  );

  await googleAdsApi.createAd(
    adGroupId: '1234567890',
    status: 'ENABLED',
    finalUrl: 'https://example.com',
    displayUrl: 'https://example.com',
    description: 'My ad description',
    headline: 'My ad headline',
    imageUrls: ['https://example.com/image1.jpg', 'https://example.com/image2.jpg'],
    price: 1000000, // 1 million micros
    dynamicLink: 'https://example.com/dynamic-link',
  );
 */