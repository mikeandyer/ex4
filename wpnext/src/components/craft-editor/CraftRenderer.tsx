"use client";

import React from "react";
import { Editor, Frame } from "@craftjs/core";
import {
  TextComponent,
  ContainerComponent,
  ButtonComponent,
  HeroComponent,
  ImageComponent,
} from "./user-components";

/**
 * Read-only renderer for published CraftJS pages.
 * Uses CraftJS Editor in disabled (non-editable) mode to hydrate
 * the serialized component tree back into React components.
 */
export default function CraftRenderer({ craftState }: { craftState: string }) {
  return (
    <Editor
      enabled={false}
      resolver={{
        TextComponent,
        ContainerComponent,
        ButtonComponent,
        HeroComponent,
        ImageComponent,
      }}
    >
      <Frame data={craftState} />
    </Editor>
  );
}
