"use client";

import { useNode, useEditor, UserComponent } from "@craftjs/core";
import React, { useState } from "react";

/* ------------------------------------------------------------------ */
/*  Shared settings wrapper                                           */
/* ------------------------------------------------------------------ */
function SettingsSection({ children }: { children: React.ReactNode }) {
  return <div className="flex flex-col gap-2 p-3 text-sm">{children}</div>;
}

function FieldLabel({ children }: { children: React.ReactNode }) {
  return <label className="text-xs font-medium text-gray-600">{children}</label>;
}

/* ------------------------------------------------------------------ */
/*  TextComponent                                                     */
/* ------------------------------------------------------------------ */
interface TextProps {
  text: string;
  fontSize: number;
  color: string;
  textAlign: "left" | "center" | "right";
  fontWeight: "normal" | "bold" | "600";
}

export const TextComponent: UserComponent<TextProps> = ({
  text,
  fontSize,
  color,
  textAlign,
  fontWeight,
}) => {
  const {
    connectors: { connect, drag },
    selected,
  } = useNode((state) => ({ selected: state.events.selected }));
  const { enabled } = useEditor((state) => ({ enabled: state.options.enabled }));

  return (
    <div
      ref={(ref) => {
        if (ref) connect(drag(ref));
      }}
      style={{
        fontSize,
        color,
        textAlign,
        fontWeight,
        padding: "8px",
        outline: enabled && selected ? "2px solid #2271b1" : "none",
        outlineOffset: "-2px",
        cursor: enabled ? "move" : "default",
      }}
    >
      {text}
    </div>
  );
};

function TextSettings() {
  const {
    actions: { setProp },
    text,
    fontSize,
    color,
    textAlign,
    fontWeight,
  } = useNode((node) => ({
    text: node.data.props.text,
    fontSize: node.data.props.fontSize,
    color: node.data.props.color,
    textAlign: node.data.props.textAlign,
    fontWeight: node.data.props.fontWeight,
  }));

  return (
    <SettingsSection>
      <FieldLabel>Text</FieldLabel>
      <textarea
        className="border rounded px-2 py-1 text-sm"
        value={text}
        onChange={(e) => setProp((props: TextProps) => (props.text = e.target.value))}
      />
      <FieldLabel>Font Size</FieldLabel>
      <input
        type="range"
        min="12"
        max="72"
        value={fontSize}
        onChange={(e) =>
          setProp((props: TextProps) => (props.fontSize = Number(e.target.value)))
        }
      />
      <span className="text-xs text-gray-500">{fontSize}px</span>
      <FieldLabel>Color</FieldLabel>
      <input
        type="color"
        value={color}
        onChange={(e) => setProp((props: TextProps) => (props.color = e.target.value))}
      />
      <FieldLabel>Align</FieldLabel>
      <select
        className="border rounded px-2 py-1 text-sm"
        value={textAlign}
        onChange={(e) =>
          setProp(
            (props: TextProps) =>
              (props.textAlign = e.target.value as TextProps["textAlign"])
          )
        }
      >
        <option value="left">Left</option>
        <option value="center">Center</option>
        <option value="right">Right</option>
      </select>
      <FieldLabel>Font Weight</FieldLabel>
      <select
        className="border rounded px-2 py-1 text-sm"
        value={fontWeight}
        onChange={(e) =>
          setProp(
            (props: TextProps) =>
              (props.fontWeight = e.target.value as TextProps["fontWeight"])
          )
        }
      >
        <option value="normal">Normal</option>
        <option value="600">Semi-Bold</option>
        <option value="bold">Bold</option>
      </select>
    </SettingsSection>
  );
}

TextComponent.craft = {
  props: {
    text: "Edit me",
    fontSize: 16,
    color: "#333333",
    textAlign: "left" as const,
    fontWeight: "normal" as const,
  },
  related: { settings: TextSettings },
  displayName: "Text",
};

/* ------------------------------------------------------------------ */
/*  ContainerComponent                                                */
/* ------------------------------------------------------------------ */
interface ContainerProps {
  background: string;
  padding: number;
  borderRadius: number;
  children?: React.ReactNode;
}

export const ContainerComponent: UserComponent<ContainerProps> = ({
  background,
  padding,
  borderRadius,
  children,
}) => {
  const {
    connectors: { connect, drag },
    selected,
  } = useNode((state) => ({ selected: state.events.selected }));
  const { enabled } = useEditor((state) => ({ enabled: state.options.enabled }));

  return (
    <div
      ref={(ref) => {
        if (ref) connect(drag(ref));
      }}
      style={{
        background,
        padding,
        borderRadius,
        minHeight: enabled ? "60px" : undefined,
        outline: enabled
          ? selected
            ? "2px solid #2271b1"
            : "1px dashed #ccc"
          : "none",
        outlineOffset: "-1px",
        cursor: enabled ? "move" : "default",
      }}
    >
      {children}
    </div>
  );
};

function ContainerSettings() {
  const {
    actions: { setProp },
    background,
    padding,
    borderRadius,
  } = useNode((node) => ({
    background: node.data.props.background,
    padding: node.data.props.padding,
    borderRadius: node.data.props.borderRadius,
  }));

  return (
    <SettingsSection>
      <FieldLabel>Background</FieldLabel>
      <input
        type="color"
        value={background}
        onChange={(e) =>
          setProp((props: ContainerProps) => (props.background = e.target.value))
        }
      />
      <FieldLabel>Padding</FieldLabel>
      <input
        type="range"
        min="0"
        max="60"
        value={padding}
        onChange={(e) =>
          setProp((props: ContainerProps) => (props.padding = Number(e.target.value)))
        }
      />
      <span className="text-xs text-gray-500">{padding}px</span>
      <FieldLabel>Border Radius</FieldLabel>
      <input
        type="range"
        min="0"
        max="30"
        value={borderRadius}
        onChange={(e) =>
          setProp(
            (props: ContainerProps) => (props.borderRadius = Number(e.target.value))
          )
        }
      />
      <span className="text-xs text-gray-500">{borderRadius}px</span>
    </SettingsSection>
  );
}

ContainerComponent.craft = {
  props: {
    background: "#ffffff",
    padding: 20,
    borderRadius: 8,
  },
  related: { settings: ContainerSettings },
  rules: { canDrag: () => true },
  displayName: "Container",
};

/* ------------------------------------------------------------------ */
/*  ButtonComponent                                                   */
/* ------------------------------------------------------------------ */
interface ButtonProps {
  label: string;
  background: string;
  color: string;
  size: "small" | "medium" | "large";
  borderRadius: number;
}

export const ButtonComponent: UserComponent<ButtonProps> = ({
  label,
  background,
  color,
  size,
  borderRadius,
}) => {
  const {
    connectors: { connect, drag },
    selected,
  } = useNode((state) => ({ selected: state.events.selected }));
  const { enabled } = useEditor((state) => ({ enabled: state.options.enabled }));

  const paddingMap = { small: "6px 14px", medium: "10px 24px", large: "14px 32px" };
  const fontSizeMap = { small: "13px", medium: "15px", large: "17px" };

  return (
    <button
      ref={(ref) => {
        if (ref) connect(drag(ref));
      }}
      style={{
        background,
        color,
        padding: paddingMap[size],
        fontSize: fontSizeMap[size],
        borderRadius,
        border: "none",
        cursor: enabled ? "move" : "pointer",
        fontWeight: 600,
        outline: enabled && selected ? "2px solid #2271b1" : "none",
        outlineOffset: "2px",
      }}
    >
      {label}
    </button>
  );
};

function ButtonSettings() {
  const {
    actions: { setProp },
    label,
    background,
    color,
    size,
    borderRadius,
  } = useNode((node) => ({
    label: node.data.props.label,
    background: node.data.props.background,
    color: node.data.props.color,
    size: node.data.props.size,
    borderRadius: node.data.props.borderRadius,
  }));

  return (
    <SettingsSection>
      <FieldLabel>Label</FieldLabel>
      <input
        className="border rounded px-2 py-1 text-sm"
        value={label}
        onChange={(e) =>
          setProp((props: ButtonProps) => (props.label = e.target.value))
        }
      />
      <FieldLabel>Background</FieldLabel>
      <input
        type="color"
        value={background}
        onChange={(e) =>
          setProp((props: ButtonProps) => (props.background = e.target.value))
        }
      />
      <FieldLabel>Text Color</FieldLabel>
      <input
        type="color"
        value={color}
        onChange={(e) =>
          setProp((props: ButtonProps) => (props.color = e.target.value))
        }
      />
      <FieldLabel>Size</FieldLabel>
      <select
        className="border rounded px-2 py-1 text-sm"
        value={size}
        onChange={(e) =>
          setProp(
            (props: ButtonProps) => (props.size = e.target.value as ButtonProps["size"])
          )
        }
      >
        <option value="small">Small</option>
        <option value="medium">Medium</option>
        <option value="large">Large</option>
      </select>
      <FieldLabel>Border Radius</FieldLabel>
      <input
        type="range"
        min="0"
        max="30"
        value={borderRadius}
        onChange={(e) =>
          setProp(
            (props: ButtonProps) => (props.borderRadius = Number(e.target.value))
          )
        }
      />
      <span className="text-xs text-gray-500">{borderRadius}px</span>
    </SettingsSection>
  );
}

ButtonComponent.craft = {
  props: {
    label: "Click me",
    background: "#2271b1",
    color: "#ffffff",
    size: "medium" as const,
    borderRadius: 6,
  },
  related: { settings: ButtonSettings },
  displayName: "Button",
};

/* ------------------------------------------------------------------ */
/*  HeroComponent                                                     */
/* ------------------------------------------------------------------ */
interface HeroProps {
  title: string;
  subtitle: string;
  background: string;
  color: string;
}

export const HeroComponent: UserComponent<HeroProps> = ({
  title,
  subtitle,
  background,
  color,
}) => {
  const {
    connectors: { connect, drag },
    selected,
  } = useNode((state) => ({ selected: state.events.selected }));
  const { enabled } = useEditor((state) => ({ enabled: state.options.enabled }));

  return (
    <div
      ref={(ref) => {
        if (ref) connect(drag(ref));
      }}
      style={{
        background,
        color,
        padding: "60px 20px",
        textAlign: "center",
        borderRadius: 8,
        cursor: enabled ? "move" : "default",
        outline: enabled && selected ? "2px solid #2271b1" : "none",
        outlineOffset: "-2px",
      }}
    >
      <h1 style={{ fontSize: "2.5rem", margin: "0 0 10px", fontWeight: 700 }}>
        {title}
      </h1>
      <p style={{ fontSize: "1.1rem", margin: 0, opacity: 0.9 }}>{subtitle}</p>
    </div>
  );
};

function HeroSettings() {
  const {
    actions: { setProp },
    title,
    subtitle,
    background,
    color,
  } = useNode((node) => ({
    title: node.data.props.title,
    subtitle: node.data.props.subtitle,
    background: node.data.props.background,
    color: node.data.props.color,
  }));

  return (
    <SettingsSection>
      <FieldLabel>Title</FieldLabel>
      <input
        className="border rounded px-2 py-1 text-sm"
        value={title}
        onChange={(e) =>
          setProp((props: HeroProps) => (props.title = e.target.value))
        }
      />
      <FieldLabel>Subtitle</FieldLabel>
      <input
        className="border rounded px-2 py-1 text-sm"
        value={subtitle}
        onChange={(e) =>
          setProp((props: HeroProps) => (props.subtitle = e.target.value))
        }
      />
      <FieldLabel>Background</FieldLabel>
      <input
        type="color"
        value={background}
        onChange={(e) =>
          setProp((props: HeroProps) => (props.background = e.target.value))
        }
      />
      <FieldLabel>Text Color</FieldLabel>
      <input
        type="color"
        value={color}
        onChange={(e) =>
          setProp((props: HeroProps) => (props.color = e.target.value))
        }
      />
    </SettingsSection>
  );
}

HeroComponent.craft = {
  props: {
    title: "Welcome to My Site",
    subtitle: "Build beautiful pages with drag and drop",
    background: "#2271b1",
    color: "#ffffff",
  },
  related: { settings: HeroSettings },
  displayName: "Hero",
};

/* ------------------------------------------------------------------ */
/*  ImageComponent                                                    */
/* ------------------------------------------------------------------ */
interface ImageProps {
  src: string;
  alt: string;
  width: string;
  borderRadius: number;
}

export const ImageComponent: UserComponent<ImageProps> = ({
  src,
  alt,
  width,
  borderRadius,
}) => {
  const {
    connectors: { connect, drag },
    selected,
  } = useNode((state) => ({ selected: state.events.selected }));
  const { enabled } = useEditor((state) => ({ enabled: state.options.enabled }));

  const [error, setError] = useState(false);

  return (
    <div
      ref={(ref) => {
        if (ref) connect(drag(ref));
      }}
      style={{
        cursor: enabled ? "move" : "default",
        outline: enabled && selected ? "2px solid #2271b1" : "none",
        outlineOffset: "2px",
        display: "inline-block",
      }}
    >
      {error ? (
        <div
          style={{
            width,
            height: "200px",
            background: "#f0f0f0",
            borderRadius,
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
            color: "#999",
            fontSize: "14px",
          }}
        >
          Image placeholder
        </div>
      ) : (
        // eslint-disable-next-line @next/next/no-img-element
        <img
          src={src}
          alt={alt}
          style={{ width, borderRadius, display: "block" }}
          onError={() => setError(true)}
        />
      )}
    </div>
  );
};

function ImageSettings() {
  const {
    actions: { setProp },
    src,
    alt,
    width,
    borderRadius,
  } = useNode((node) => ({
    src: node.data.props.src,
    alt: node.data.props.alt,
    width: node.data.props.width,
    borderRadius: node.data.props.borderRadius,
  }));

  return (
    <SettingsSection>
      <FieldLabel>Image URL</FieldLabel>
      <input
        className="border rounded px-2 py-1 text-sm"
        value={src}
        onChange={(e) =>
          setProp((props: ImageProps) => (props.src = e.target.value))
        }
      />
      <FieldLabel>Alt Text</FieldLabel>
      <input
        className="border rounded px-2 py-1 text-sm"
        value={alt}
        onChange={(e) =>
          setProp((props: ImageProps) => (props.alt = e.target.value))
        }
      />
      <FieldLabel>Width</FieldLabel>
      <input
        className="border rounded px-2 py-1 text-sm"
        value={width}
        onChange={(e) =>
          setProp((props: ImageProps) => (props.width = e.target.value))
        }
      />
      <FieldLabel>Border Radius</FieldLabel>
      <input
        type="range"
        min="0"
        max="30"
        value={borderRadius}
        onChange={(e) =>
          setProp(
            (props: ImageProps) => (props.borderRadius = Number(e.target.value))
          )
        }
      />
      <span className="text-xs text-gray-500">{borderRadius}px</span>
    </SettingsSection>
  );
}

ImageComponent.craft = {
  props: {
    src: "https://placehold.co/600x400/e2e8f0/64748b?text=Image",
    alt: "Placeholder image",
    width: "100%",
    borderRadius: 8,
  },
  related: { settings: ImageSettings },
  displayName: "Image",
};
