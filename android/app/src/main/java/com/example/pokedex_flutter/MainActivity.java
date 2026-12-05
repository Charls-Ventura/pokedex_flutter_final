package com.example.pokedex_flutter;

import android.content.Intent;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private static final String CHANNEL = "pokedex_flutter/share";

    @Override
    public void configureFlutterEngine(
            FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        new MethodChannel(
                flutterEngine.getDartExecutor().getBinaryMessenger(),
                CHANNEL
        ).setMethodCallHandler((call, result) -> {
            if (!"shareText".equals(call.method)) {
                result.notImplemented();
                return;
            }

            String text = call.argument("text");

            if (text == null || text.trim().isEmpty()) {
                result.error(
                    "INVALID_TEXT",
                    "No hay contenido para compartir.",
                    null
                );
                return;
            }

            try {
                Intent intent = new Intent(Intent.ACTION_SEND);
                intent.setType("text/plain");
                intent.putExtra(Intent.EXTRA_TEXT, text);

                startActivity(
                    Intent.createChooser(
                        intent,
                        "Compartir Pokemon"
                    )
                );

                result.success(null);
            } catch (Exception error) {
                result.error(
                    "SHARE_FAILED",
                    error.getMessage(),
                    null
                );
            }
        });
    }
}
