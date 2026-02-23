"use client";

import React, { useCallback, useEffect, useState } from "react";
import { Editor, Frame, Element, useEditor } from "@craftjs/core";
import {
  TextComponent,
  ContainerComponent,
  ButtonComponent,
  HeroComponent,
  ImageComponent,
} from "./user-components";

/* ------------------------------------------------------------------ */
/*  Toolbox — drag components into the canvas                         */
/* ------------------------------------------------------------------ */
function Toolbox() {
  const { connectors } = useEditor();

  const items: { label: string; icon: string; element: React.ReactElement }[] = [
    {
      label: "Text",
      icon: "T",
      element: <TextComponent text="Edit me" fontSize={16} color="#333" textAlign="left" fontWeight="normal" />,
    },
    {
      label: "Container",
      icon: "[ ]",
      element: <Element is={ContainerComponent} canvas background="#ffffff" padding={20} borderRadius={8} />,
    },
    {
      label: "Button",
      icon: "Btn",
      element: <ButtonComponent label="Click me" background="#2271b1" color="#fff" size="medium" borderRadius={6} />,
    },
    {
      label: "Hero",
      icon: "H",
      element: <HeroComponent title="Welcome" subtitle="Drag & drop to build" background="#2271b1" color="#fff" />,
    },
    {
      label: "Image",
      icon: "Img",
      element: <ImageComponent src="https://placehold.co/600x400/e2e8f0/64748b?text=Image" alt="Placeholder" width="100%" borderRadius={8} />,
    },
  ];

  return (
    <div className="p-3">
      <h3 className="text-xs font-semibold text-gray-500 uppercase tracking-wider mb-3">
        Components
      </h3>
      <div className="flex flex-col gap-1.5">
        {items.map((item) => (
          <div
            key={item.label}
            ref={(ref) => {
              if (ref) connectors.create(ref, item.element);
            }}
            className="flex items-center gap-2 px-3 py-2 bg-white border border-gray-200 rounded-md cursor-grab hover:border-[#2271b1] hover:shadow-sm transition-all text-sm text-gray-700 active:cursor-grabbing"
          >
            <span className="w-7 h-7 flex items-center justify-center bg-gray-100 rounded text-xs font-mono font-bold text-gray-500">
              {item.icon}
            </span>
            {item.label}
          </div>
        ))}
      </div>
    </div>
  );
}

/* ------------------------------------------------------------------ */
/*  Settings Panel — edit the selected component                      */
/* ------------------------------------------------------------------ */
function SettingsPanel() {
  const { selected, selectedNodeName } = useEditor((state) => {
    const currentNodeId = state.events.selected
      ? Array.from(state.events.selected)[0]
      : undefined;

    let selectedNodeName = "";
    if (currentNodeId) {
      selectedNodeName =
        state.nodes[currentNodeId]?.data?.displayName ||
        state.nodes[currentNodeId]?.data?.name ||
        "";
    }

    return {
      selected: currentNodeId,
      selectedNodeName,
    };
  });

  const { actions, related } = useEditor((state, query) => {
    const currentNodeId = state.events.selected
      ? Array.from(state.events.selected)[0]
      : undefined;

    return {
      related: currentNodeId ? query.node(currentNodeId).get()?.related : undefined,
    };
  });

  if (!selected) {
    return (
      <div className="p-4 text-sm text-gray-400 text-center">
        Click on a component to edit its properties
      </div>
    );
  }

  return (
    <div>
      <div className="px-3 pt-3 pb-2 border-b border-gray-200">
        <h3 className="text-xs font-semibold text-gray-500 uppercase tracking-wider">
          {selectedNodeName} Settings
        </h3>
      </div>
      {related?.settings && React.createElement(related.settings)}
      <div className="px-3 pb-3">
        <button
          onClick={() => {
            if (selected) actions.delete(selected);
          }}
          className="w-full mt-2 px-3 py-1.5 text-xs text-red-600 bg-red-50 hover:bg-red-100 border border-red-200 rounded cursor-pointer transition-colors"
        >
          Delete
        </button>
      </div>
    </div>
  );
}

/* ------------------------------------------------------------------ */
/*  Top bar with save/load/undo/redo                                  */
/* ------------------------------------------------------------------ */
function TopBar() {
  const { actions, query, canUndo, canRedo } = useEditor((state, query) => ({
    canUndo: query.history.canUndo(),
    canRedo: query.history.canRedo(),
  }));

  const [status, setStatus] = useState("");

  const showStatus = useCallback((msg: string, duration = 2500) => {
    setStatus(msg);
    setTimeout(() => setStatus(""), duration);
  }, []);

  const saveToApi = useCallback(
    async (published: boolean) => {
      const craftState = query.serialize();
      showStatus(published ? "Publishing..." : "Saving draft...");
      try {
        const res = await fetch("/api/craft-editor", {
          method: "PUT",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ craftState, published }),
        });
        if (!res.ok) throw new Error("Save failed");
        showStatus(published ? "Published!" : "Draft saved!");
      } catch {
        showStatus("Error saving");
      }
    },
    [query, showStatus]
  );

  // Load saved state from API on mount
  useEffect(() => {
    (async () => {
      try {
        const res = await fetch("/api/craft-editor");
        if (!res.ok) return;
        const data = await res.json();
        if (data.craftState) {
          actions.deserialize(data.craftState);
        }
      } catch {
        // No saved data
      }
    })();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  return (
    <div className="flex items-center justify-between px-4 py-2 bg-white border-b border-gray-200 shrink-0">
      <div className="flex items-center gap-3">
        <a
          href="/console/appearance/themes"
          className="text-sm text-gray-500 hover:text-gray-800 no-underline"
        >
          &larr; Back
        </a>
        <span className="text-sm font-semibold text-gray-700">
          CraftJS Site Editor
        </span>
        {status && (
          <span
            className={`text-xs px-2 py-0.5 rounded ${
              status.includes("Error")
                ? "bg-red-100 text-red-700"
                : status.includes("...")
                  ? "bg-yellow-100 text-yellow-700"
                  : "bg-green-100 text-green-700"
            }`}
          >
            {status}
          </span>
        )}
      </div>
      <div className="flex items-center gap-2">
        <button
          onClick={() => actions.history.undo()}
          disabled={!canUndo}
          className="px-2.5 py-1 text-xs border border-gray-300 rounded bg-white hover:bg-gray-50 disabled:opacity-40 disabled:cursor-not-allowed cursor-pointer"
        >
          Undo
        </button>
        <button
          onClick={() => actions.history.redo()}
          disabled={!canRedo}
          className="px-2.5 py-1 text-xs border border-gray-300 rounded bg-white hover:bg-gray-50 disabled:opacity-40 disabled:cursor-not-allowed cursor-pointer"
        >
          Redo
        </button>
        <button
          onClick={() => saveToApi(false)}
          className="px-3 py-1 text-xs text-gray-700 bg-gray-100 hover:bg-gray-200 border border-gray-300 rounded cursor-pointer"
        >
          Save Draft
        </button>
        <button
          onClick={() => saveToApi(true)}
          className="px-3 py-1 text-xs text-white bg-[#2271b1] hover:bg-[#135e96] border-0 rounded cursor-pointer"
        >
          Publish
        </button>
        <a
          href="/site"
          target="_blank"
          className="px-3 py-1 text-xs text-gray-600 bg-white hover:bg-gray-50 border border-gray-300 rounded no-underline"
        >
          View Site
        </a>
      </div>
    </div>
  );
}

/* ------------------------------------------------------------------ */
/*  Main CraftEditor                                                  */
/* ------------------------------------------------------------------ */
export default function CraftEditor() {
  return (
    <div className="flex flex-col h-full w-full bg-gray-50" style={{ fontFamily: "Inter, sans-serif" }}>
      <Editor
        resolver={{
          TextComponent,
          ContainerComponent,
          ButtonComponent,
          HeroComponent,
          ImageComponent,
        }}
      >
        <TopBar />
        <div className="flex flex-1 overflow-hidden">
          {/* Left panel — Toolbox */}
          <div className="w-[220px] bg-gray-50 border-r border-gray-200 overflow-y-auto shrink-0">
            <Toolbox />
          </div>

          {/* Canvas */}
          <div className="flex-1 overflow-auto p-6 bg-[#e8e8e8]">
            <div
              className="mx-auto bg-white rounded-lg shadow-sm min-h-[600px]"
              style={{ maxWidth: "900px" }}
            >
              <Frame>
                <Element
                  is={ContainerComponent}
                  canvas
                  background="#ffffff"
                  padding={30}
                  borderRadius={0}
                >
                  <HeroComponent
                    title="Welcome to My Site"
                    subtitle="Drag components from the left panel to build your page"
                    background="#2271b1"
                    color="#ffffff"
                  />
                  <Element
                    is={ContainerComponent}
                    canvas
                    background="#f9fafb"
                    padding={20}
                    borderRadius={8}
                  >
                    <TextComponent
                      text="This is a CraftJS editor. Click any element to edit its properties in the right panel. Drag components from the left toolbox to add them here."
                      fontSize={16}
                      color="#555"
                      textAlign="center"
                      fontWeight="normal"
                    />
                  </Element>
                  <ButtonComponent
                    label="Get Started"
                    background="#2271b1"
                    color="#ffffff"
                    size="large"
                    borderRadius={6}
                  />
                </Element>
              </Frame>
            </div>
          </div>

          {/* Right panel — Settings */}
          <div className="w-[240px] bg-white border-l border-gray-200 overflow-y-auto shrink-0">
            <SettingsPanel />
          </div>
        </div>
      </Editor>
    </div>
  );
}
