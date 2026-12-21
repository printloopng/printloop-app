import type { Metadata } from "next";
import Link from "next/link";
import { Button, Card } from "@printloop/ui";

export const metadata: Metadata = { title: "Editing · Coming soon" };

export default async function EditReviewPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  return (
    <div className="max-w-2xl mx-auto">
      <Card>
        <div className="editorial-label mb-2">Editing · Coming soon</div>
        <h1 className="font-serif text-3xl font-bold">We're bringing editing back soon</h1>
        <p className="text-fog mt-3">
          Shop editing is paused while we finish the next version. Your job wasn't charged, and you can
          print the original document right away.
        </p>
        <div className="mt-6 flex gap-3">
          <Link href={`/jobs/${id}`}>
            <Button arrow>Back to job</Button>
          </Link>
          <Link href="/jobs">
            <Button variant="ghost">All jobs</Button>
          </Link>
        </div>
      </Card>
    </div>
  );
}
