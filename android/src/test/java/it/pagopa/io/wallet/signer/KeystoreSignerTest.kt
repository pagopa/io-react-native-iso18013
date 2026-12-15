package it.pagopa.io.wallet.signer

import com.android.identity.crypto.EcSignature
import com.android.identity.crypto.toDer
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test
import java.security.KeyPair
import java.security.KeyPairGenerator
import java.security.Signature
import java.security.spec.ECGenParameterSpec

class KeystoreSignerTest {

    private fun generateKeyPair(curve: String = "secp256r1"): KeyPair =
        KeyPairGenerator.getInstance("EC").apply {
            initialize(ECGenParameterSpec(curve))
        }.generateKeyPair()

    @Test
    fun `sign returns a verifiable raw signature`() {
        val data = "test data".toByteArray()
        val keyPair = generateKeyPair()
        val signature = KeystoreSigner.sign(data, keyPair.private)
        assertEquals(64, signature.size)
        val derSignature = EcSignature.fromCoseEncoded(signature).toDer()
        val verified = Signature.getInstance("SHA256withECDSA").run {
            initVerify(keyPair.public)
            update(data)
            verify(derSignature)
        }
        assertTrue(verified)
    }

    @Test
    fun `sign rejects a non P-256 key`() {
        assertThrows(KeystoreSigner.SignerException.KeyNotSupported::class.java) {
            KeystoreSigner.sign("test data".toByteArray(), generateKeyPair("secp384r1").private)
        }
    }

    @Test
    fun `software key is not hardware-backed`() {
        assertThrows(KeystoreSigner.SignerException.KeyNotHardwareBacked::class.java) {
            KeystoreSigner.ensureHardwareBacked(generateKeyPair().private, "keyTag")
        }
    }
}
