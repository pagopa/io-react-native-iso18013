//
//  LibIso18013DAOTests.swift
//  libIso18013
//
//  Created by Antonio on 10/10/24.
//

import XCTest
import CryptoKit
internal import SwiftCBOR
@testable import IoReactNativeIso18013

final class LibIso18013DAOTests: XCTestCase {
    
    func testCreateDocumentMemory() {
        doTestCreateDocument(dao: LibIso18013DAOMemory())
    }
    
    func testStoreDocumentMemory() {
        doTestStoreDocument(dao: LibIso18013DAOMemory())
    }
    
    func doTestCreateDocument(dao: LibIso18013DAOProtocol) {
        let documentName = "Patente"
        
        do {
        
            let unsigned = try dao.createDocument(
                docType: DocType.mDL.rawValue,
                documentName: documentName)
            
            XCTAssert(unsigned.documentData == nil)
            XCTAssert(unsigned.docType == DocType.mDL.rawValue)
            XCTAssert(unsigned.name == documentName)
        }
        catch  {
            XCTFail(error.localizedDescription)
        }
    }
    
    func testGenerateEmptyDeviceResponse() {
        
        guard let documentData: [UInt8] = Data(base64Encoded: DocumentTestData.issuerSignedDocument1)?.bytes else {
            XCTFail("document data must be valid")
            return
        }
        
        guard let document = ProximityDocument(docType: DocType.euPid.rawValue, issuerSigned: documentData) else {
            XCTFail("document must be valid")
            return
        }
        
        let documents: [ProximityDocument] = [
            document
        ]
        
        
        let items: [String: [String: [String: Bool]]] = [
            "eu.europa.ec.eudi.pid.1": [
                :
            ]
        ]
        
       let sessionTranscript = Proximity.shared.generateOID4VPSessionTranscriptCBOR(clientId: "clientId", responseUri: "responseUri", authorizationRequestNonce: "authorizationRequestNonce", jwkThumbprint: nil)
        
        guard let deviceResponseRaw = try? externallySignedDeviceResponse(items: items, documents: documents, sessionTranscript: sessionTranscript) else {
            XCTFail("deviceResponse must be valid")
            return
        }
        
        print(Data(deviceResponseRaw).base64EncodedString())
        
        guard let deviceResponse = try? DeviceResponse(data: deviceResponseRaw) else {
            XCTFail("deviceResponse must be valid")
            return
        }
        
        let deviceResponseItems = deviceResponse.documents?.map({
            doc in
            return doc.issuerSigned.issuerNameSpaces?.nameSpaces.map({
                key, value in
                return value.map({$0.elementIdentifier})
            })
        }).reduce([], {
            return $0 + ($1 ?? [])
        }).reduce([], {
            return $0 + $1
        }) ?? []
        
        let deviceResponseErrorItems = deviceResponse.documents?.map({
            doc in
            return doc.errors?.errors.map({
                key, value in
                return value.map({$0.key})
            })
        }).reduce([], {
            return $0 + ($1 ?? [])
        }).reduce([], {
            return $0 + $1
        }) ?? []
        
        //ensure each requested item is contained in deviceResponse valid items or error items
        items.reduce([], { $0 + $1.value.reduce([], { $0 + $1.value.map({$0.key}) })})
            .forEach({
                item in
                XCTAssert(deviceResponseItems.contains(item) || deviceResponseErrorItems.contains(item))
        })
    }
    
    func testGenerateDeviceResponse() {
        
        guard let documentData: [UInt8] = Data(base64Encoded: DocumentTestData.issuerSignedDocument1)?.bytes else {
            XCTFail("document data must be valid")
            return
        }
        
        guard let document = ProximityDocument(docType: DocType.euPid.rawValue, issuerSigned: documentData) else {
            XCTFail("document must be valid")
            return
        }
        
        let documents: [ProximityDocument] = [
            document
        ]
        
        
        let items = [
            "eu.europa.ec.eudi.pid.1": [
                "eu.europa.ec.eudi.pid.1" :
                    [
                        "birth_country": true,
                        "given_name_birth": true,
                        "birth_state": true,
                        "family_name": true,
                        "resident_postal_code": true,
                        "birth_date": true,
                        "resident_city": true,
                        "issuing_authority": true,
                        "nationality": true,
                        "document_number": true,
                        "resident_street": true,
                        "issuing_jurisdiction": true,
                        "given_name": true,
                        "age_in_years": true,
                        "family_name_birth": true,
                        "issuing_country": true,
                        "portrait": true,
                        "expiry_date": true,
                        "administrative_number": true,
                        "issuance_date": true,
                        "resident_state": true,
                        "gender": true,
                        "age_birth_year": true,
                        "portrait_capture_date": true,
                        "resident_house_number": true,
                        "birth_place": true,
                        "resident_address": true,
                        "resident_country": true,
                        "birth_city": true
                    ]
            ]
        ]
        
       let sessionTranscript = Proximity.shared.generateOID4VPSessionTranscriptCBOR(clientId: "clientId", responseUri: "responseUri", authorizationRequestNonce: "authorizationRequestNonce", jwkThumbprint: nil)
        
        
        
        guard let deviceResponseRaw = try? externallySignedDeviceResponse(items: items, documents: documents, sessionTranscript: sessionTranscript) else {
            XCTFail("deviceResponse must be valid")
            return
        }
        
        guard let deviceResponse = try? DeviceResponse(data: deviceResponseRaw) else {
            XCTFail("deviceResponse must be valid")
            return
        }
        
        let deviceResponseItems = deviceResponse.documents?.map({
            doc in
            return doc.issuerSigned.issuerNameSpaces?.nameSpaces.map({
                key, value in
                return value.map({$0.elementIdentifier})
            })
        }).reduce([], {
            return $0 + ($1 ?? [])
        }).reduce([], {
            return $0 + $1
        }) ?? []
        
        let deviceResponseErrorItems = deviceResponse.documents?.map({
            doc in
            return doc.errors?.errors.map({
                key, value in
                return value.map({$0.key})
            })
        }).reduce([], {
            return $0 + ($1 ?? [])
        }).reduce([], {
            return $0 + $1
        }) ?? []
        
        //ensure each requested item is contained in deviceResponse valid items or error items
        items.reduce([], { $0 + $1.value.reduce([], { $0 + $1.value.map({$0.key}) })})
            .forEach({
                item in
                XCTAssert(deviceResponseItems.contains(item) || deviceResponseErrorItems.contains(item))
        })
    }
    
    func doTestStoreDocument(dao: LibIso18013DAOProtocol) {
        let documentName = "Patente"
        guard let documentData = Data(base64Encoded: DocumentTestData.issuerSignedDocument1) else {
            XCTFail("document data must be valid")
            return
        }
        
        do {
            
            guard let deviceKey = CoseKeyPrivate(base64: DocumentTestData.devicePrivateKey) else {
                XCTFail("device key must be valid")
                return
            }
            
            let unsigned = try dao.createDocument(docType: DocType.mDL.rawValue, documentName: documentName, deviceKeyData: deviceKey.encode(options: CBOROptions()))
            
            let issuedIdentifier = try dao.storeDocument(identifier: unsigned.identifier, documentData: documentData)
            
            let issued = try dao.getDocumentByIdentifier(identifier: issuedIdentifier)
            
            
            XCTAssert(unsigned.documentData == nil)
            XCTAssert(unsigned.docType == issued.docType)
            XCTAssert(unsigned.name == issued.name)
            XCTAssert(issued.documentData != nil)
            
        }
        catch  {
            XCTFail(error.localizedDescription)
        }
    }
    
    private let externalSignerItems: [String: [String: [String: Bool]]] = [
        "eu.europa.ec.eudi.pid.1": [
            "eu.europa.ec.eudi.pid.1": ["family_name": true, "given_name": true, "birth_date": true]
        ]
    ]
    
    private let externalSignerTranscript = Proximity.shared.generateOID4VPSessionTranscriptCBOR(clientId: "clientId", responseUri: "responseUri", authorizationRequestNonce: "authorizationRequestNonce", jwkThumbprint: nil)
    
    private func externalSignerDocuments() throws -> [ProximityDocument] {
        let documentData = try XCTUnwrap(Data(base64Encoded: DocumentTestData.issuerSignedDocument1)?.bytes)
        return [try XCTUnwrap(ProximityDocument(docType: DocType.euPid.rawValue, issuerSigned: documentData))]
    }
    
    private func externalSignerKey() throws -> P256.Signing.PrivateKey {
        let deviceKey = try XCTUnwrap(CoseKeyPrivate(base64: DocumentTestData.devicePrivateKey))
        return try P256.Signing.PrivateKey(rawRepresentation: Data(deviceKey.d))
    }
    
    private func deviceSignature(_ deviceResponseRaw: [UInt8]) throws -> P256.Signing.ECDSASignature {
        let deviceResponse = try XCTUnwrap(try DeviceResponse(data: deviceResponseRaw))
        let document = try XCTUnwrap(deviceResponse.documents?.first)
        let cose = try XCTUnwrap(document.deviceSigned?.deviceAuth.coseMacOrSignature)
        XCTAssertEqual(cose.type, .sign1)
        XCTAssertEqual(cose.verifyAlgorithm, .es256)
        return try P256.Signing.ECDSASignature(rawRepresentation: cose.signature)
    }
    
    private func externallySignedDeviceResponse(items: [String: [String: [String: Bool]]], documents: [ProximityDocument], sessionTranscript: [UInt8]) throws -> [UInt8] {
        let signingKey = try externalSignerKey()
        let toBeSigned = try Proximity.shared.generateDeviceAuthenticationToBeSigned(items: items, documents: documents, sessionTranscript: sessionTranscript)
        let signatures = try toBeSigned.mapValues { [UInt8](try signingKey.signature(for: Data($0)).rawRepresentation) }
        return try Proximity.shared.generateDeviceResponse(items: items, documents: documents, signatures: signatures)
    }
    
    func testExternalSignerToBeSignedIsCoseSigStructure() throws {
        let toBeSigned = try Proximity.shared.generateDeviceAuthenticationToBeSigned(items: externalSignerItems, documents: try externalSignerDocuments(), sessionTranscript: externalSignerTranscript)
        let data = try XCTUnwrap(toBeSigned[DocType.euPid.rawValue])
        
        guard case let .array(sigStructure) = try XCTUnwrap(try CBOR.decode(data)), sigStructure.count == 4 else {
            return XCTFail("ToBeSigned must be a COSE Sig_structure")
        }
        XCTAssertEqual(sigStructure[0], .utf8String("Signature1"))
        XCTAssertEqual(sigStructure[2], .byteString([]))
        guard case let .byteString(protectedHeader) = sigStructure[1] else {
            return XCTFail("The protected header must be a byte string")
        }
        XCTAssertEqual(try CBOR.decode(protectedHeader), .map([.unsignedInt(1): .negativeInt(6)]))
        
        // The payload is the DeviceAuthenticationBytes bound to the session transcript
        guard case let .byteString(payload) = sigStructure[3],
              case let .tagged(tag, .byteString(deviceAuthenticationRaw)) = try XCTUnwrap(try CBOR.decode(payload)),
              case let .array(deviceAuthentication) = try XCTUnwrap(try CBOR.decode(deviceAuthenticationRaw)) else {
            return XCTFail("The payload must be a tagged DeviceAuthentication")
        }
        XCTAssertEqual(tag, .encodedCBORDataItem)
        XCTAssertEqual(deviceAuthentication[0], .utf8String("DeviceAuthentication"))
        XCTAssertEqual(deviceAuthentication[1], try CBOR.decode(externalSignerTranscript))
    }
    
    func testExternalSignerDeviceResponse() throws {
        let documents = try externalSignerDocuments()
        let signingKey = try externalSignerKey()
        let toBeSigned = try Proximity.shared.generateDeviceAuthenticationToBeSigned(items: externalSignerItems, documents: documents, sessionTranscript: externalSignerTranscript)
        XCTAssertEqual(Set(toBeSigned.keys), [DocType.euPid.rawValue])
        
        for derEncoded in [false, true] {
            let signatures = try toBeSigned.mapValues {
                let signature = try signingKey.signature(for: Data($0))
                return [UInt8](derEncoded ? signature.derRepresentation : signature.rawRepresentation)
            }
            
            let deviceResponseRaw = try Proximity.shared.generateDeviceResponse(items: externalSignerItems, documents: documents, signatures: signatures)
            
            let data = Data(try XCTUnwrap(toBeSigned[DocType.euPid.rawValue]))
            XCTAssertTrue(signingKey.publicKey.isValidSignature(try deviceSignature(deviceResponseRaw), for: data))
            
            let deviceResponse = try XCTUnwrap(try DeviceResponse(data: deviceResponseRaw))
            let presented = deviceResponse.documents?.first?.issuerSigned.issuerNameSpaces?.nameSpaces["eu.europa.ec.eudi.pid.1"]?.map({ $0.elementIdentifier })
            XCTAssertEqual(Set(presented ?? []), ["family_name", "given_name", "birth_date"])
        }
    }
    
    func testExternalSignerMissingSignatureThrows() throws {
        XCTAssertThrowsError(try Proximity.shared.generateDeviceResponse(items: externalSignerItems, documents: try externalSignerDocuments(), signatures: [:])) {
            guard case ProximityError.missingSignature(let docType) = $0 else {
                return XCTFail("Unexpected error \($0)")
            }
            XCTAssertEqual(docType, DocType.euPid.rawValue)
        }
    }
    
    func testExternalSignerInvalidSignatureThrows() throws {
        let signatures = [DocType.euPid.rawValue: [UInt8](repeating: 1, count: 10)]
        XCTAssertThrowsError(try Proximity.shared.generateDeviceResponse(items: externalSignerItems, documents: try externalSignerDocuments(), signatures: signatures)) {
            guard case ProximityError.invalidSignature(let docType) = $0 else {
                return XCTFail("Unexpected error \($0)")
            }
            XCTAssertEqual(docType, DocType.euPid.rawValue)
        }
    }
}
