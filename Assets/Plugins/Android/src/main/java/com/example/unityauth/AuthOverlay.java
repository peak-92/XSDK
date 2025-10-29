package com.example.unityauth;

import android.app.Activity;
import android.app.Fragment;
import android.app.FragmentManager;

public final class AuthOverlay {
    private static final String FRAGMENT_TAG = "unity_auth_overlay";

    private AuthOverlay() {
    }

    public static void show(final Activity activity, final String socialButtonsJson) {
        if (activity == null) {
            return;
        }
        activity.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                FragmentManager manager = activity.getFragmentManager();
                Fragment existing = manager.findFragmentByTag(FRAGMENT_TAG);
                if (existing instanceof AuthOverlayDialogFragment) {
                    ((AuthOverlayDialogFragment) existing).updateSocialButtons(socialButtonsJson);
                } else {
                    AuthOverlayDialogFragment fragment = AuthOverlayDialogFragment.newInstance(socialButtonsJson);
                    fragment.show(manager, FRAGMENT_TAG);
                }
            }
        });
    }

    public static void updateSocialButtons(final Activity activity, final String socialButtonsJson) {
        if (activity == null) {
            return;
        }
        activity.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                FragmentManager manager = activity.getFragmentManager();
                Fragment existing = manager.findFragmentByTag(FRAGMENT_TAG);
                if (existing instanceof AuthOverlayDialogFragment) {
                    ((AuthOverlayDialogFragment) existing).updateSocialButtons(socialButtonsJson);
                }
            }
        });
    }

    public static void dismiss(final Activity activity) {
        if (activity == null) {
            return;
        }
        activity.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                FragmentManager manager = activity.getFragmentManager();
                Fragment existing = manager.findFragmentByTag(FRAGMENT_TAG);
                if (existing instanceof AuthOverlayDialogFragment) {
                    ((AuthOverlayDialogFragment) existing).dismissAllowingStateLoss();
                }
            }
        });
    }
}
