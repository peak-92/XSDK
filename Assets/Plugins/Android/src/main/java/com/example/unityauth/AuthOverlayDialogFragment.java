package com.example.unityauth;

import android.app.Dialog;
import android.app.DialogFragment;
import android.graphics.Color;
import android.graphics.drawable.ColorDrawable;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.TypedValue;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.view.WindowManager;
import android.widget.ImageButton;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

public class AuthOverlayDialogFragment extends DialogFragment {
    private static final String ARG_SOCIAL_JSON = "social_json";
    private final List<SocialButtonSpec> socialButtons = new ArrayList<>();
    private LinearLayout socialContainer;

    public static AuthOverlayDialogFragment newInstance(String socialJson) {
        AuthOverlayDialogFragment fragment = new AuthOverlayDialogFragment();
        Bundle args = new Bundle();
        args.putString(ARG_SOCIAL_JSON, socialJson);
        fragment.setArguments(args);
        fragment.setCancelable(true);
        return fragment;
    }

    @Override
    public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setStyle(DialogFragment.STYLE_NO_FRAME, android.R.style.Theme_Translucent_NoTitleBar);
        String socialJson = null;
        if (getArguments() != null) {
            socialJson = getArguments().getString(ARG_SOCIAL_JSON);
        }
        parseSocialButtons(socialJson);
    }

    @Override
    public Dialog onCreateDialog(Bundle savedInstanceState) {
        Dialog dialog = super.onCreateDialog(savedInstanceState);
        if (dialog.getWindow() != null) {
            dialog.getWindow().requestFeature(Window.FEATURE_NO_TITLE);
            dialog.getWindow().setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));
            dialog.getWindow().clearFlags(WindowManager.LayoutParams.FLAG_DIM_BEHIND);
            dialog.getWindow().setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE);
        }
        return dialog;
    }

    @Override
    public View onCreateView(LayoutInflater inflater, ViewGroup container, Bundle savedInstanceState) {
        View root = inflater.inflate(R.layout.dialog_auth_overlay, container, false);
        View scrim = root.findViewById(R.id.authScrim);
        if (scrim != null) {
            scrim.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    dismissAllowingStateLoss();
                }
            });
        }

        ImageButton closeButton = root.findViewById(R.id.closeButton);
        if (closeButton != null) {
            closeButton.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    dismissAllowingStateLoss();
                }
            });
        }

        socialContainer = root.findViewById(R.id.socialButtonContainer);
        if (socialContainer != null) {
            setupSocialButtons(socialContainer);
        }

        return root;
    }

    @Override
    public void onStart() {
        super.onStart();
        Dialog dialog = getDialog();
        if (dialog != null && dialog.getWindow() != null) {
            dialog.getWindow().setLayout(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT);
        }
    }

    public void updateSocialButtons(String json) {
        parseSocialButtons(json);
        if (socialContainer != null) {
            socialContainer.post(new Runnable() {
                @Override
                public void run() {
                    setupSocialButtons(socialContainer);
                }
            });
        }
    }

    private void setupSocialButtons(LinearLayout container) {
        container.removeAllViews();
        if (socialButtons.isEmpty()) {
            container.setVisibility(View.GONE);
            return;
        }
        container.setVisibility(View.VISIBLE);
        container.setWeightSum(socialButtons.size());
        for (final SocialButtonSpec spec : socialButtons) {
            ImageButton button = new ImageButton(getActivity());
            LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(0, dpToPx(56));
            params.weight = 1f;
            params.leftMargin = dpToPx(8);
            params.rightMargin = dpToPx(8);
            button.setLayoutParams(params);
            button.setBackgroundResource(R.drawable.social_button_background);
            button.setScaleType(ImageView.ScaleType.CENTER_INSIDE);
            button.setAdjustViewBounds(true);
            button.setPadding(dpToPx(12), dpToPx(12), dpToPx(12), dpToPx(12));
            button.setContentDescription(spec.label);

            if (!TextUtils.isEmpty(spec.iconName)) {
                int resId = getResources().getIdentifier(spec.iconName, "drawable", getActivity().getPackageName());
                if (resId != 0) {
                    button.setImageResource(resId);
                }
            }

            if (button.getDrawable() == null) {
                TextView fallback = new TextView(getActivity());
                fallback.setText(spec.label != null ? spec.label : spec.id);
                fallback.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12);
                fallback.setTextColor(Color.DKGRAY);
                fallback.setGravity(android.view.Gravity.CENTER);
                fallback.setBackgroundResource(R.drawable.social_button_background);
                fallback.setLayoutParams(new LinearLayout.LayoutParams(params));
                container.addView(fallback);
                continue;
            }

            container.addView(button);
        }
    }

    private void parseSocialButtons(String json) {
        socialButtons.clear();
        if (json == null || json.trim().isEmpty()) {
            socialButtons.addAll(defaultButtons());
            return;
        }
        try {
            JSONArray array = new JSONArray(json);
            for (int i = 0; i < array.length(); i++) {
                JSONObject object = array.optJSONObject(i);
                if (object == null) {
                    continue;
                }
                String id = object.optString("id");
                if (TextUtils.isEmpty(id)) {
                    continue;
                }
                String label = object.optString("title", id);
                String icon = object.optString("icon", null);
                socialButtons.add(new SocialButtonSpec(id, label, icon));
            }
        } catch (JSONException e) {
            socialButtons.clear();
            socialButtons.addAll(defaultButtons());
        }

        if (socialButtons.isEmpty()) {
            socialButtons.addAll(defaultButtons());
        }
    }

    private List<SocialButtonSpec> defaultButtons() {
        List<SocialButtonSpec> defaults = new ArrayList<>();
        defaults.add(new SocialButtonSpec("apple", "Apple", "ic_auth_apple"));
        defaults.add(new SocialButtonSpec("wechat", "微信", "ic_auth_wechat"));
        defaults.add(new SocialButtonSpec("qq", "QQ", "ic_auth_qq"));
        return defaults;
    }

    private int dpToPx(int dp) {
        float density = getResources().getDisplayMetrics().density;
        return Math.round(dp * density);
    }

    private static class SocialButtonSpec {
        final String id;
        final String label;
        final String iconName;

        SocialButtonSpec(String id, String label, String iconName) {
            this.id = id;
            this.label = label;
            this.iconName = iconName;
        }
    }
}
