package tg.lacs.mivaplenu.common;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.junit.jupiter.api.Test;

class PhoneNumbersTest {

    @Test
    void acceptsLocalEightDigits() {
        assertThat(PhoneNumbers.normalize("90 12 34 56")).isEqualTo("+22890123456");
    }

    @Test
    void acceptsInternationalPrefix() {
        assertThat(PhoneNumbers.normalize("+228 90-12-34-56")).isEqualTo("+22890123456");
        assertThat(PhoneNumbers.normalize("0022890123456")).isEqualTo("+22890123456");
    }

    @Test
    void rejectsForeignNumbers() {
        assertThatThrownBy(() -> PhoneNumbers.normalize("+33612345678"))
                .isInstanceOf(ApiException.class);
    }
}
