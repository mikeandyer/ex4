'use client';

import { useEffect, useRef, useState } from 'react';
import grapesjs, { Editor } from 'grapesjs';
import 'grapesjs/dist/css/grapes.min.css';

/** Block type from API */
interface BlockType {
  name: string;
  title: string;
  category: string;
}

/** Page data from API */
interface PageData {
  id: string;
  title: { raw: string; rendered: string };
  status: string;
  content: { raw: string; rendered: string };
}

interface PageBuilderEditorProps {
  pageId: string;
}

export default function PageBuilderEditor({ pageId }: PageBuilderEditorProps) {
  const editorRef = useRef<HTMLDivElement>(null);
  const gjsRef = useRef<Editor | null>(null);
  const [blockTypes, setBlockTypes] = useState<BlockType[]>([]);
  const [pageData, setPageData] = useState<PageData | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  // ── 認證檢查 ──
  useEffect(() => {
    const token = localStorage.getItem('authToken');
    if (!token) {
      window.location.href = '/login';
    }
  }, []);

  // ── 載入資料 ──
  useEffect(() => {
    async function loadData() {
      try {
        const token = localStorage.getItem('authToken');
        if (!token) return; // 未認證，由上方 effect 處理導向
        const headers: Record<string, string> = token
          ? { Authorization: `Bearer ${token}` }
          : {};

        const [pageRes, blockTypesRes] = await Promise.all([
          fetch(`/api/pages/${pageId}`, { headers }),
          fetch('/api/block-types', { headers }),
        ]);

        if (pageRes.status === 404) {
          setError('頁面不存在');
          setLoading(false);
          return;
        }

        const page: PageData = await pageRes.json();
        const types: BlockType[] = await blockTypesRes.json();

        setPageData(page);
        setBlockTypes(types);
        setLoading(false);
      } catch {
        setError('載入失敗');
        setLoading(false);
      }
    }

    loadData();
  }, [pageId]);

  // ── 初始化 GrapeJS ──
  useEffect(() => {
    if (loading || error || !editorRef.current || gjsRef.current) return;

    const editor = grapesjs.init({
      container: editorRef.current,
      fromElement: false,
      height: '100%',
      width: 'auto',
      storageManager: false,
      panels: { defaults: [] },
      blockManager: {
        appendTo: '#block-panel',
      },
    });

    // 載入頁面內容（解析 WordPress block 格式）
    if (pageData?.content?.raw) {
      const html = parseWpBlocks(pageData.content.raw);
      editor.setComponents(html);
    }

    // 註冊區塊類型到面板
    for (const bt of blockTypes) {
      const shortName = bt.name.split('/')[1] ?? bt.name;
      editor.Blocks.add(bt.name, {
        label: bt.title,
        category: bt.category,
        content: getBlockContent(shortName),
        attributes: { 'data-block-name': bt.name },
      });
    }

    gjsRef.current = editor;

    // 暴露 editor 實例供測試存取
    (window as Record<string, unknown>).__gjsEditor = editor;

    return () => {
      editor.destroy();
      gjsRef.current = null;
      delete (window as Record<string, unknown>).__gjsEditor;
    };
  }, [loading, error, blockTypes, pageData]);

  if (loading) {
    return <div data-testid="page-builder-editor">Loading...</div>;
  }

  if (error) {
    return (
      <div data-testid="page-builder-editor">
        <p>{error}</p>
      </div>
    );
  }

  return (
    <div data-testid="page-builder-editor" style={{ display: 'flex', height: '100vh' }}>
      {/* 區塊面板（左側） */}
      <div
        id="block-panel"
        data-testid="block-panel"
        style={{ width: '250px', overflow: 'auto', borderRight: '1px solid #ccc' }}
      />
      {/* 畫布（右側） */}
      <div style={{ flex: 1 }}>
        <div ref={editorRef} data-testid="editor-canvas" style={{ height: '100%' }} />
      </div>
    </div>
  );
}

/** 根據區塊類型名稱產生對應的 HTML 內容 */
function getBlockContent(shortName: string): string {
  switch (shortName) {
    case 'paragraph':
      return '<p data-block-type="paragraph">段落文字</p>';
    case 'heading':
      return '<h2 data-block-type="heading">標題文字</h2>';
    case 'image':
      return '<img data-block-type="image" src="https://via.placeholder.com/350x150" alt="placeholder" />';
    case 'button':
      return '<button data-block-type="button">按鈕</button>';
    default:
      return `<div data-block-type="${shortName}">${shortName}</div>`;
  }
}

/**
 * 解析 WordPress block 格式，提取 HTML 內容並加上 data-block-type 屬性。
 *
 * 輸入: <!-- wp:paragraph --><p>text</p><!-- /wp:paragraph -->
 * 輸出: <p data-block-type="paragraph">text</p>
 */
function parseWpBlocks(raw: string): string {
  if (!raw.trim()) return '';

  // 匹配 WordPress block 註解格式
  const blockRegex = /<!-- wp:(\w+)(?:\s[^]*?)? -->([\s\S]*?)<!-- \/wp:\1 -->/g;

  let result = '';
  let match;
  let hasBlocks = false;

  while ((match = blockRegex.exec(raw)) !== null) {
    hasBlocks = true;
    const blockType = match[1];
    const content = match[2].trim();

    // 在第一個 HTML 標籤上加入 data-block-type
    const withAttr = content.replace(
      /^<(\w+)/,
      `<$1 data-block-type="${blockType}"`,
    );
    result += withAttr;
  }

  // 若無 WP block 標記，直接回傳原始內容
  return hasBlocks ? result : raw;
}
