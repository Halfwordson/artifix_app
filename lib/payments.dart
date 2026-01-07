import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:artifix_app/config/app_config.dart';
import 'package:artifix_app/utils/web_location.dart';

Future<void> ensureSignedIn() async {
  final auth = FirebaseAuth.instance;
  if (auth.currentUser == null) {
    await auth.signInAnonymously();
  }
}

Future<void> buyTenMinutes() async {
  await ensureSignedIn();

  final user = FirebaseAuth.instance.currentUser!;
  final uid = user.uid;
  final idToken = await user.getIdToken();
  // Sanity logg
  // ignore: avoid_print
  print('BUY uid=$uid price=${AppConfig.stripePrice10m} checkout=${AppConfig.checkoutFunctionUrl}');

  final href = currentLocationHref();
  final body = {
    'priceId': AppConfig.stripePrice10m,
    'quantity': 1,
    'successUrl': AppConfig.successUrl(href),
    'cancelUrl': AppConfig.cancelUrl(href),
    'uid': uid,
  };

  final resp = await http.post(
    Uri.parse(AppConfig.checkoutFunctionUrl),
    headers: AppConfig.authJsonHeaders(idToken),
    body: jsonEncode(body),
  );

  // ignore: avoid_print
  print('Checkout resp: ${resp.statusCode} ${resp.body}');
  if (resp.statusCode != 200) {
    throw Exception('Checkout-fel ${resp.statusCode}: ${resp.body}');
  }

  final url = (jsonDecode(resp.body) as Map)['url'] as String;
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}
