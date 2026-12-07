# Podfile for SmartSociety_MVVM_iOS
# Platform: iOS 15.0+ | Swift 5.9+

platform :ios, '15.0'
use_frameworks!

target 'SmartSociety' do
  # Network & Serialization
  pod 'Alamofire', '~> 5.8'
  pod 'CryptoSwift', '~> 1.8'

  # Image & UI Animations
  pod 'Kingfisher', '~> 7.10'
  pod 'lottie-ios', '~> 4.3'
  pod 'SkeletonView', '~> 1.30'

  # Form Controls & Input
  pod 'IQKeyboardManagerSwift', '~> 6.5'
  pod 'DropDown', '~> 2.3'
  pod 'Toast-Swift', '~> 5.0'

  # Calendar & Rating
  pod 'FSCalendar', '~> 2.8'
  pod 'Cosmos', '~> 23.0'

  # Firebase Realtime Services
  pod 'FirebaseCore'
  pod 'FirebaseFirestore'
  pod 'FirebaseFirestoreSwift'
  pod 'FirebaseMessaging'
  pod 'FirebaseCrashlytics'

  # Payment Gateways
  pod 'razorpay-pod', '~> 1.2'

  # Google Maps & Location
  pod 'GoogleMaps', '~> 9.0'
  pod 'GooglePlaces', '~> 9.0'

  post_install do |installer|
    installer.pods_project.targets.each do |target|
      target.build_configurations.each do |config|
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
        config.build_settings['CLANG_CXX_LANGUAGE_STANDARD'] = 'c++17'
        config.build_settings['GCC_WARN_INHIBIT_ALL_WARNINGS'] = 'YES'
        config.build_settings['OTHER_CPLUSPLUSFLAGS'] ||= ['$(inherited)']
        config.build_settings['OTHER_CPLUSPLUSFLAGS'] << '-Wno-error=missing-template-arg-list-after-template-kw'
        config.build_settings['OTHER_CPLUSPLUSFLAGS'] << '-Wno-missing-template-arg-list-after-template-kw'
      end
      if target.respond_to?(:source_build_phase) && target.source_build_phase
        target.source_build_phase.files.each do |file|
          if file.settings && file.settings['COMPILER_FLAGS']
            file.settings['COMPILER_FLAGS'] = file.settings['COMPILER_FLAGS'].gsub('-GCC_WARN_INHIBIT_ALL_WARNINGS', '')
          end
        end
      end
    end
  end
end
