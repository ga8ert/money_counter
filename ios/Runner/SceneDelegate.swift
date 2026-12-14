import CloudKit
import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  /// Launched by tapping a shared-wallet link while the app was closed.
  override func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    if let metadata = connectionOptions.cloudKitShareMetadata {
      SharedWalletsPlugin.accept(metadata)
    }
  }

  /// Tapped a shared-wallet link while the app was running.
  override func windowScene(
    _ windowScene: UIWindowScene,
    userDidAcceptCloudKitShareWith cloudKitShareMetadata: CKShare.Metadata
  ) {
    // No super call: FlutterSceneDelegate only declares this method (through
    // UIWindowSceneDelegate) and does not implement it.
    SharedWalletsPlugin.accept(cloudKitShareMetadata)
  }
}
