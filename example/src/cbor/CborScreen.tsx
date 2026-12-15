import { CBOR, COSE, SIGNER } from '@pagopa/io-react-native-iso18013';
import { type PublicKey } from '@pagopa/io-react-native-crypto';
import { Alert, Button, ScrollView, Text } from 'react-native';
import {
  MDL_DOCTYPE_BASE64,
  MDL_DOCTYPE_BASE64URL,
} from './mocks/mdlWithDocType';
import { styles } from '../styles';
import {
  MDL_AND_PID_WITH_DOCTYPE_BASE64,
  MDL_AND_PID_WITH_DOCTYPE_BASE64URL,
} from './mocks/mdlAndPidWithDocType';
import {
  MDL_ISSUER_SIGNED_BASE64,
  MDL_ISSUER_SIGNED_BASE64URL,
} from './mocks/mdlIssuerSigned';
import {
  SIGN_TEST_KEYTAG,
  SIGN_PAYLOAD_BASE64,
  SIGN_PAYLOAD_BASE64URL,
} from './mocks/signPayload';
import {
  VERIFY_PAYLOAD_BASE64,
  VERIFY_PAYLOAD_BASE64URL,
} from './mocks/verifyPayload';
import { generateKeyIfNotExists, parseAndPrintError } from '../utils';
import { MDL_WITH_X5C_AND_KID_UNPROTECTED_HEADER } from './mocks/mdlWithX5cAndKidUnprotectedHeader';

const TEST_KEY: PublicKey = {
  kty: 'EC',
  crv: 'P-256',
  y: 'AO4+pA5yIuxHLJqJogiLT90o+gwZnND2qEQjEfMZ+Tta',
  x: 'AP06ubTkmvo+U1HeiZ35xKHaox++EX6ViRkGnKHclVJB',
};

const BROKEN_PAYLOAD = 'broken payload';

const CborScreen = () => {
  const handleDecode = (data: string) => async () => {
    try {
      const decoded = await CBOR.decodeDocuments(data);
      console.log('✅ CBOR Decode Success\n', JSON.stringify(decoded, null, 2));
      Alert.alert('✅ CBOR Decode Success');
    } catch (error) {
      parseAndPrintError(CBOR.ModuleErrorSchema, error, 'handleDecode error: ');
    }
  };

  const handleDecodeIssuerSigned = (data: string) => async () => {
    try {
      const decoded = await CBOR.decodeIssuerSigned(data);
      console.log(
        '✅ CBOR Issuer Signed With Decoded Issuer Auth Decode Success\n',
        JSON.stringify(decoded, null, 2)
      );
      Alert.alert(
        '✅ CBOR Issuer Signed With Decoded Issuer Auth Decode Success'
      );
    } catch (error) {
      parseAndPrintError(
        CBOR.ModuleErrorSchema,
        error,
        'handleDecodeIssuerSigned error: '
      );
    }
  };

  const handleTestSign = async (payload: string) => {
    try {
      const key = await generateKeyIfNotExists(SIGN_TEST_KEYTAG);
      const toBeSigned = await COSE.prepareSign1(payload);
      const signature = await SIGNER.signWithKeyTag(
        toBeSigned,
        SIGN_TEST_KEYTAG
      );
      const result = await COSE.generateSign1(payload, signature);
      console.log('✅ Sign Success\n', result);
      console.log('🔑 Public Key\n', JSON.stringify(key, null, 2));
      if (!(await COSE.verify(result, key))) {
        throw new Error('The generated COSE-Sign1 signature is not valid');
      }
      Alert.alert('✅ Sign Success');
    } catch (error) {
      parseAndPrintError(
        COSE.ModuleErrorSchema,
        error,
        'handleTestSign error: '
      );
    }
  };

  const handleTestVerify = async (payload: string) => {
    try {
      const result = await COSE.verify(payload, TEST_KEY);
      if (result) {
        Alert.alert('✅ Verification Success');
      } else {
        Alert.alert('❌ Verification Failed');
      }
    } catch (error) {
      parseAndPrintError(
        COSE.ModuleErrorSchema,
        error,
        'handleTestVerify error: '
      );
    }
  };

  return (
    <ScrollView contentContainerStyle={styles.container}>
      <Text style={styles.label}>CBOR</Text>
      <Button
        title="Decode MDL issuerSigned (base64)"
        onPress={handleDecodeIssuerSigned(MDL_ISSUER_SIGNED_BASE64)}
      />
      <Button
        title="Decode MDL issuerSigned (base64url)"
        onPress={handleDecodeIssuerSigned(MDL_ISSUER_SIGNED_BASE64URL)}
      />
      <Button
        title="Decode broken MDL issuerSigned"
        onPress={handleDecodeIssuerSigned(
          MDL_ISSUER_SIGNED_BASE64.slice(0, -10)
        )}
      />
      <Button
        title="Decode MDL (base64)"
        onPress={handleDecode(MDL_DOCTYPE_BASE64)}
      />
      <Button
        title="Decode MDL (base64url)"
        onPress={handleDecode(MDL_DOCTYPE_BASE64URL)}
      />
      <Button
        title="Decode MDL+PID (base64)"
        onPress={handleDecode(MDL_AND_PID_WITH_DOCTYPE_BASE64)}
      />
      <Button
        title="Decode MDL+PID (base64url)"
        onPress={handleDecode(MDL_AND_PID_WITH_DOCTYPE_BASE64URL)}
      />
      <Button
        title="Decode MDL with x5c and kid in uprotectedHeader (base64)"
        onPress={handleDecodeIssuerSigned(
          MDL_WITH_X5C_AND_KID_UNPROTECTED_HEADER
        )}
      />
      <Text style={styles.label}>COSE</Text>
      <Button
        title="Test sign (base64)"
        onPress={() => handleTestSign(SIGN_PAYLOAD_BASE64)}
      />
      <Button
        title="Test sign (base64url)"
        onPress={() => handleTestSign(SIGN_PAYLOAD_BASE64URL)}
      />
      <Button
        title="Test sign broken payload"
        onPress={() => handleTestSign(BROKEN_PAYLOAD)}
      />
      <Button
        title="Test verify (base64)"
        onPress={() => handleTestVerify(VERIFY_PAYLOAD_BASE64)}
      />
      <Button
        title="Test verify (base64url)"
        onPress={() => handleTestVerify(VERIFY_PAYLOAD_BASE64URL)}
      />
      <Button
        title="Test verify broken payload"
        onPress={() => handleTestVerify(BROKEN_PAYLOAD)}
      />
    </ScrollView>
  );
};

export default CborScreen;
