import PageBuilderEditor from '@/components/page-builder/PageBuilderEditor';

interface PageProps {
  params: Promise<{ id: string }>;
}

export default async function PageBuilderEditorPage({ params }: PageProps) {
  const { id } = await params;
  return <PageBuilderEditor pageId={id} />;
}
