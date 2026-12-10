import { Article } from "@/components/pages/home/ArticlesSection";
import Container from "@/components/ui/Container";
import axiosInstance from "@/utils/axiosInstance";
import { Box, Heading, Image, Link as CLink, Text } from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import { MTitle, sheet } from "@/components/mobile/pages/ui";
import { Metadata } from "next";
import { notFound } from "next/navigation";

type Props = { params: Promise<{ slug: string }> };

async function load(slug: string): Promise<Article | null> {
  try {
    return (await axiosInstance<{ data: Article }>(`articles/${encodeURIComponent(slug)}`)).data.data;
  } catch {
    return null;
  }
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const a = await load((await params).slug);
  return a ? { title: a.title, description: a.excerpt ?? undefined, openGraph: { images: a.cover ? [a.cover] : [] } } : {};
}

const youtubeId = (u: string) => u.match(/(?:youtu\.be\/|youtube\.com\/(?:watch\?v=|embed\/|shorts\/))([\w-]{11})/)?.[1];

export default async function ArticlePage({ params }: Props) {
  const a = await load((await params).slug);
  if (!a) notFound();
  const yt = a.video_url ? youtubeId(a.video_url) : undefined;
  const t = await getTranslations("newHome");
  const tm = await getTranslations("mobilePages");
  const rtl = (await getLocale()) === "ar";
  return (
    <>
    <MTitle rtl={rtl} title={t("articlesTitle")} back="/articles" backLabel={tm("back")} />
    <Container {...sheet}>
      <Box
        as="article"
        bg={{ base: "white", lg: "transparent" }}
        p={{ base: "16px", lg: "0" }}
        rounded={{ base: "16px", lg: "0" }}
        border={{ base: "1px solid #E7E7EA", lg: "none" }}
        maxW={{ base: "720px", lg: "none" }}
        mx={{ base: "auto", lg: "0" }}
      >
        <Heading as="h1" fontWeight="800" fontSize={{ base: "24px", md: "40px" }} mb="16px">{a.title}</Heading>
        {a.cover && <Image src={a.cover} alt={a.title} w="full" maxH="420px" objectFit="cover" rounded={{ base: "12px", lg: "24px" }} mb={{ base: "16px", lg: "24px" }} />}
        {yt ? (
          <iframe
            title={a.title} width="100%" style={{ aspectRatio: "16/9", border: 0, borderRadius: 24, marginBottom: 24 }}
            src={`https://www.youtube-nocookie.com/embed/${yt}`} allowFullScreen loading="lazy"
          />
        ) : a.video_url ? (
          /\.(mp4|webm)(\?|$)/i.test(a.video_url) ? (
            <video src={a.video_url} controls style={{ width: "100%", borderRadius: 24, marginBottom: 24 }} />
          ) : (
            <CLink href={a.video_url} target="_blank" rel="noopener noreferrer" color="primary" fontWeight="bold" display="block" mb="24px">▶ {a.video_url}</CLink>
          )
        ) : null}
        {/* plain text only (pre-line): admin content is never injected as HTML */}
        <Text fontSize={{ base: "15px", md: "18px" }} lineHeight="2" whiteSpace="pre-line">{a.body}</Text>
      </Box>
    </Container>
    </>
  );
}
