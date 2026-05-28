/// Cấu hình môi trường và endpoint cho V2 Platform.
/// Thay đổi [_env] khi build để chuyển giữa dev / staging / prod.
class AppConfig {
  AppConfig._();

  static const _Env _env = _Env.dev;

  static String get baseUrl {
    switch (_env) {
      case _Env.dev:
        return 'https://dev-api.v2secure.vn/v1';
      case _Env.staging:
        return 'https://staging-api.v2secure.vn/v1';
      case _Env.prod:
        return 'https://api.v2secure.vn/v1';
    }
  }

  static String get wsUrl {
    switch (_env) {
      case _Env.dev:
        return 'wss://dev-api.v2secure.vn';
      case _Env.staging:
        return 'wss://staging-api.v2secure.vn';
      case _Env.prod:
        return 'wss://api.v2secure.vn';
    }
  }

  static bool get isDebug => _env == _Env.dev;
  static bool get isCertPinningEnabled => _env == _Env.prod;
}

enum _Env { dev, staging, prod }
