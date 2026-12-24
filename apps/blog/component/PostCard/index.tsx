import Link from 'next/link'
import { type Post } from '@/types/post'
import { getYYYYMMDD } from '@/utils/date'
import { Badge } from '@common-ui'
import { TypographyH3, TypographyP } from '@common-ui'

export const PostCard = ({ post }: { post: Post }) => {
  return (
    <li
      className="border border-gray-200 dark:border-gray-500 p-4 rounded-md hover:bg-gray-50 dark:hover:bg-gray-800 
       transition-transform duration-200 ease-in-out"
      key={post.frontMatter.title}
    >
      <article>
        <Link href={`/posts/${post.slug}`} className="block mb-4">
          <TypographyH3 className="">{post.frontMatter.title}</TypographyH3>
        </Link>
        <ul className="flex flex-wrap gap-2 mt-3 list-none">
          <li>
            <TypographyP>
              <time dateTime={post.frontMatter.date.toISOString()}>{getYYYYMMDD(post.frontMatter.date)}</time>
            </TypographyP>
          </li>
          {/* admin 전용 포스팅이면 "admin-only" 태그 추가 */}
          {post.frontMatter.adminOnly && (
            <li key="admin-only">
              <Link href="/?tag=admin-only" className="hover:underline">
                <Badge variant="secondary">admin-only</Badge>
              </Link>
            </li>
          )}
          {/* 일반 태그 표시 */}
          {post.frontMatter.tags.map((tag) => (
            <li key={tag}>
              <Link href={`/?tag=${encodeURIComponent(tag)}`} className="hover:underline">
                <Badge variant="secondary">{tag}</Badge>
              </Link>
            </li>
          ))}
        </ul>
        {/* 제목 링크와 같은 곳으로 가므로, 키보드와 스크린 리더에서는 한 번만 거치도록 숨긴다. */}
        <Link href={`/posts/${post.slug}`} className="block" tabIndex={-1} aria-hidden="true">
          <TypographyP className="mt-3">{post.frontMatter.description}</TypographyP>
        </Link>
      </article>
    </li>
  )
}
