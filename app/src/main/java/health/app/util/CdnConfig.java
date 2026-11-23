package health.app.util;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;


@Component
public class CdnConfig {

    @Value("${cdn.qrcode-url}")
    private String qrcodeUrl;

    public String urlQrCode(Integer idPatient) {
        return qrcodeUrl.replace("{id}", String.valueOf(idPatient));
    }
}
