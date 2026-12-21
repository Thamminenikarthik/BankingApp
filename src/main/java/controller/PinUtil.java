
package controller;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

import java.security.SecureRandom;
import java.security.MessageDigest;
import java.util.Base64;

public class PinUtil {

    private static final int ITERATIONS = 210000;
    private static final int KEY_LENGTH = 256;
    private static final int SALT_LENGTH = 16;

    private static final SecureRandom RANDOM = new SecureRandom();

    // HASH PIN
    public static String hashPin(String pin) {

        byte[] salt = new byte[SALT_LENGTH];
        RANDOM.nextBytes(salt);

        byte[] hash = generateHash(pin, salt);

        return ITERATIONS + ":"
                + Base64.getEncoder().encodeToString(salt) + ":"
                + Base64.getEncoder().encodeToString(hash);
    }

    // VERIFY PIN
    public static boolean verifyPin(String enteredPin, String storedHash) {

        if (enteredPin == null || storedHash == null) {
            return false;
        }

        try {
            String[] parts = storedHash.split(":");

            if (parts.length != 3) {
                return false;
            }

            int iterations = Integer.parseInt(parts[0]);

            if (iterations <= 0 || iterations > ITERATIONS) {
                return false;
            }

            byte[] salt = Base64.getDecoder().decode(parts[1]);
            byte[] originalHash = Base64.getDecoder().decode(parts[2]);

            byte[] enteredHash = generateHash(enteredPin, salt, iterations);

            return MessageDigest.isEqual(originalHash, enteredHash);

        } catch (Exception e) {
            return false;
        }
    }

    private static byte[] generateHash(String pin, byte[] salt) {
        return generateHash(pin, salt, ITERATIONS);
    }

    private static byte[] generateHash(
            String pin, byte[] salt, int iterations) {

        PBEKeySpec spec = new PBEKeySpec(
                pin.toCharArray(),
                salt,
                iterations,
                KEY_LENGTH
        );

        try {
            SecretKeyFactory factory =
                    SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256");

            return factory.generateSecret(spec).getEncoded();

        } catch (Exception e) {
            throw new IllegalStateException("PIN hashing failed", e);

        } finally {
            spec.clearPassword();
        }
    }
}
