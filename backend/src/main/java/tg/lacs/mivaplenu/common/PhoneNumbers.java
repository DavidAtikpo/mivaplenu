package tg.lacs.mivaplenu.common;

public final class PhoneNumbers {

    private PhoneNumbers() {
    }

    public static String normalize(String raw) {
        if (raw == null || raw.isBlank()) {
            throw new ApiException(400, "VALIDATION", "Le numéro de téléphone est obligatoire.");
        }
        String compact = raw.replaceAll("[\\s.-]", "");
        if (compact.startsWith("+")) {
            compact = compact.substring(1);
        }
        if (compact.startsWith("00228")) {
            compact = compact.substring(2);
        }
        if (compact.length() == 8) {
            compact = "228" + compact;
        }
        if (!compact.matches("228\\d{8}")) {
            throw new ApiException(400, "VALIDATION", "Indiquez un numéro togolais à 8 chiffres.");
        }
        return "+" + compact;
    }
}
