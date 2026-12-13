package com.sunchaser.crm;

import android.app.KeyguardManager;
import android.graphics.Color;
import android.os.Build;
import android.os.Bundle;
import android.os.SystemClock;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;

import androidx.annotation.NonNull;
import androidx.biometric.BiometricManager;
import androidx.biometric.BiometricPrompt;
import androidx.core.content.ContextCompat;

import com.getcapacitor.BridgeActivity;

/**
 * Fingerprint / face / screen-lock unlock. Same rules as iOS (AppDelegate.swift):
 * lock at launch and after 5 minutes in the background, only when the phone has a screen lock.
 */
public class MainActivity extends BridgeActivity {
    private static final long RELOCK_AFTER_MS = 5 * 60 * 1000L;
    private static final int AUTHENTICATORS =
        BiometricManager.Authenticators.BIOMETRIC_WEAK | BiometricManager.Authenticators.DEVICE_CREDENTIAL;

    private boolean lockRequired = true;
    private boolean authenticating = false;
    private boolean autoPrompted = false;
    private long backgroundedAt = 0L;
    private View lockView;

    @Override
    public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            // Hide customer data in the recent-apps screen.
            setRecentsScreenshotEnabled(false);
        }
    }

    @Override
    public void onStart() {
        super.onStart();
        if (backgroundedAt != 0L && SystemClock.elapsedRealtime() - backgroundedAt >= RELOCK_AFTER_MS) {
            lockRequired = true;
            autoPrompted = false;
        }
        backgroundedAt = 0L;
    }

    @Override
    public void onResume() {
        super.onResume();
        if (authenticating) return;
        if (lockRequired && deviceIsSecured()) {
            showLockView();
            if (!autoPrompted) {
                autoPrompted = true;
                unlock();
            }
        } else {
            lockRequired = false;
            hideLockView();
        }
    }

    @Override
    public void onStop() {
        super.onStop();
        if (!authenticating) backgroundedAt = SystemClock.elapsedRealtime();
    }

    private boolean deviceIsSecured() {
        KeyguardManager keyguard = (KeyguardManager) getSystemService(KEYGUARD_SERVICE);
        if (keyguard == null || !keyguard.isDeviceSecure()) return false;
        return BiometricManager.from(this).canAuthenticate(AUTHENTICATORS) == BiometricManager.BIOMETRIC_SUCCESS;
    }

    private void unlock() {
        if (authenticating) return;
        authenticating = true;
        BiometricPrompt prompt = new BiometricPrompt(this, ContextCompat.getMainExecutor(this),
            new BiometricPrompt.AuthenticationCallback() {
                @Override
                public void onAuthenticationSucceeded(@NonNull BiometricPrompt.AuthenticationResult result) {
                    authenticating = false;
                    lockRequired = false;
                    hideLockView();
                }

                @Override
                public void onAuthenticationError(int errorCode, @NonNull CharSequence errString) {
                    authenticating = false;
                }
            });
        BiometricPrompt.PromptInfo info = new BiometricPrompt.PromptInfo.Builder()
            .setTitle("Unlock Sunchaser CRM")
            .setAllowedAuthenticators(AUTHENTICATORS)
            .build();
        prompt.authenticate(info);
    }

    private void showLockView() {
        if (lockView == null) {
            LinearLayout column = new LinearLayout(this);
            column.setOrientation(LinearLayout.VERTICAL);
            column.setGravity(Gravity.CENTER);
            column.setBackgroundColor(Color.WHITE);
            column.setClickable(true);

            ImageView logo = new ImageView(this);
            logo.setImageResource(R.drawable.sunchaser_logo);
            logo.setAdjustViewBounds(true);
            column.addView(logo, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT));

            Button button = new Button(this);
            button.setText("Unlock");
            button.setAllCaps(false);
            button.setTextSize(18);
            button.setTextColor(Color.rgb(20, 32, 51));
            button.setBackgroundColor(Color.rgb(243, 189, 81));
            button.setOnClickListener(v -> unlock());
            float dp = getResources().getDisplayMetrics().density;
            LinearLayout.LayoutParams buttonParams =
                new LinearLayout.LayoutParams((int) (200 * dp), (int) (52 * dp));
            buttonParams.topMargin = (int) (32 * dp);
            column.addView(button, buttonParams);

            lockView = column;
            addContentView(lockView, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT));
        }
        lockView.setVisibility(View.VISIBLE);
        lockView.bringToFront();
    }

    private void hideLockView() {
        if (lockView != null) lockView.setVisibility(View.GONE);
    }
}
