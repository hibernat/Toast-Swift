Pod::Spec.new do |s|
  s.name         = "Toast-Swift"
  s.version      = "5.0.1"
  s.summary      = "A Swift extension that adds toast notifications to the UIView object class."
  s.homepage     = "https://github.com/xuanyuelin/Toast-Swift"
  s.license      = 'MIT'
  s.author       = { "Charles Scalesse" => "scalessec@gmail.com" }
  s.source       = { :git => "https://github.com/xuanyuelin/Toast-Swift.git", :branch => "master" }
  s.platform     = :ios
  s.source_files = 'Toast'   
  s.framework    = 'QuartzCore'
  s.requires_arc = true
  s.ios.deployment_target = '14.0'
  s.swift_version = '5.9'
  s.dependency 'VisualEffectView', '~> 6.0'
end
