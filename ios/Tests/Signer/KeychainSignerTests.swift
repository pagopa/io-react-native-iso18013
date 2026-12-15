import CryptoKit
import XCTest

@testable import IoReactNativeIso18013

final class KeychainSignerTests: XCTestCase {
  
  private let keyTag = "KeychainSignerTestsMissingKey"
  
  // Keys can't be stored in the keychain as the test bundle has no host app with keychain entitlements
  private func createKey(bits: Int = 256) throws -> SecKey {
    var error: Unmanaged<CFError>?
    let attributes: [CFString: Any] = [
      kSecAttrKeyType: kSecAttrKeyTypeECSECPrimeRandom,
      kSecAttrKeySizeInBits: bits,
      kSecPrivateKeyAttrs: [kSecAttrIsPermanent: false],
    ]
    guard let key = SecKeyCreateRandomKey(attributes as CFDictionary, &error) else {
      throw error!.takeRetainedValue() as Error
    }
    return key
  }
  
  private func publicKey(of privateKey: SecKey) throws -> P256.Signing.PublicKey {
    let publicKey = try XCTUnwrap(SecKeyCopyPublicKey(privateKey))
    let publicKeyData = try XCTUnwrap(SecKeyCopyExternalRepresentation(publicKey, nil) as Data?)
    return try P256.Signing.PublicKey(x963Representation: publicKeyData)
  }
  
  func testSignBinaryData() throws {
    let privateKey = try createKey()
    // Not a valid UTF-8 sequence, it must be signed as it is
    let data = Data([0xff, 0x00, 0xfe, 0x80, 0x01])
    
    let signature = try KeychainSigner.sign(data: data, privateKey: privateKey)
    
    XCTAssertEqual(signature.count, 64)
    XCTAssertTrue(try publicKey(of: privateKey).isValidSignature(
      try P256.Signing.ECDSASignature(rawRepresentation: signature), for: data))
  }
  
  func testSignedDataIsAcceptedByCose() throws {
    let privateKey = try createKey()
    let payload = Data("this is test data".utf8)
    
    let signature = try KeychainSigner.sign(data: CborCose.sign1ToBeSigned(payload: payload), privateKey: privateKey)
    let signed = try CborCose.sign1(payload: payload, signature: signature)
    
    let publicKey = IOWalletCBORCoseKey(crv: .p256, x963Representation: try publicKey(of: privateKey).x963Representation)
    XCTAssertTrue(CborCose.verify(data: signed, publicKey: publicKey))
  }
  
  func testMissingKeyThrows() {
    XCTAssertThrowsError(try KeychainSigner.sign(data: Data([0x01]), keyTag: keyTag)) {
      guard case KeychainSigner.SignerError.keyNotFound = $0 else {
        return XCTFail("Unexpected error \($0)")
      }
    }
  }
  
  func testSoftwareKeyIsNotHardwareBacked() throws {
    let privateKey = try createKey()
    XCTAssertThrowsError(try KeychainSigner.ensureHardwareBacked(privateKey: privateKey, keyTag: keyTag)) {
      guard case KeychainSigner.SignerError.keyNotHardwareBacked = $0 else {
        return XCTFail("Unexpected error \($0)")
      }
    }
  }
  
  func testNotP256KeyThrows() throws {
    let privateKey = try createKey(bits: 384)
    XCTAssertThrowsError(try KeychainSigner.sign(data: Data([0x01]), privateKey: privateKey)) {
      guard case KeychainSigner.SignerError.keyNotSupported = $0 else {
        return XCTFail("Unexpected error \($0)")
      }
    }
  }
}
