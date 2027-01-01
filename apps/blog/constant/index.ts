export const ADMIN_COOKIE_NAME = 'blog-auth'
export const ADMIN_COOKIE_MAX_AGE = 60 * 60 * 24 * 7 // 7일

/** @description 모든 페이지가 공유하는 Open Graph 값. 페이지에서 openGraph를 정의하면 layout 값과 병합되지 않고 통째로 교체되므로 펼쳐서 사용한다. */
export const BASE_OPEN_GRAPH = {
  siteName: 'Hyunwoo Dev Blog',
  locale: 'ko_KR',
  images: [
    {
      url: '/opengraph-image.jpg',
      width: 1200,
      height: 630,
      alt: 'Hyunwoo Blog OpenGraph Image',
    },
  ],
}
