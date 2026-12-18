/*
 * Copyright 2020 Board of Trustees of the University of Illinois.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:rokwire_plugin/service/log.dart';
import 'package:rokwire_plugin/service/service.dart';

class CaBundle extends Service {

  static const String _caBundleAsset = 'assets/ca/housing_ws_ca_bundle.pem';

  // Singletone Factory

  static CaBundle? _instance;

  static CaBundle? get instance => _instance;

  @protected
  static set instance(CaBundle? value) => _instance = value;

  factory CaBundle() => _instance ?? (_instance = CaBundle.internal());

  @protected
  CaBundle.internal();

  // Service

  bool _loaded = false;

  @override
  Future<void> initService() async {
    await _loadCaBundle();
    await super.initService();
  }

  // Implementation

  Future<void> _loadCaBundle() async {
    if (_loaded) {
      return;
    }
    try {
      ByteData certs = await rootBundle.load(_caBundleAsset);
      SecurityContext.defaultContext.setTrustedCertificatesBytes(
          certs.buffer.asUint8List(certs.offsetInBytes, certs.lengthInBytes));
      _loaded = true;
      Log.i('CaBundle: loaded trusted certificates from $_caBundleAsset');
    }
    catch (e) {
      Log.e('CaBundle: failed to load trusted certificates from $_caBundleAsset\n$e');
    }
  }
}
