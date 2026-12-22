# 이음 (IEUM) — HUFS Exchange Community

한국외대 교환학생을 위한 커뮤니티 MVP. React + Vite + Supabase 기반.

## 현재 구현
- 반응형 랜딩 페이지 및 모바일 내비게이션
- 교환학생 준비 가이드 / 국가별 정보 / 커뮤니티 게시판
- 카테고리 및 키워드 검색, 게시글 상세 화면
- 게시글 작성, 좋아요·스크랩 UI
- `@hufs.ac.kr` 도메인 제한 회원가입 UI
- Supabase Auth 및 게시글 DB 연결 코드
- Supabase SQL 트리거와 RLS 정책으로 도메인·계정별 접근 제어
- Supabase 미설정 시 로컬 미리보기 모드 (실제 보안 인증이 아님)

## 로컬 실행
```bash
npm install
cp .env.example .env.local
npm run dev
```

Supabase를 연결하지 않으면 로컬 미리보기 계정으로 화면을 확인할 수 있습니다. 이 모드는 브라우저 localStorage 기반 데모이며 실제 회원 인증이나 개인정보 보호를 제공하지 않습니다.

## 실제 서비스로 배포하기
1. Supabase 프로젝트를 생성합니다.
2. Supabase SQL Editor에서 `supabase/schema.sql` 전체를 실행합니다.
3. Authentication → Providers에서 Email을 활성화하고 이메일 확인(Confirm email)을 켭니다.
4. Authentication → URL Configuration에 배포 도메인과 로컬 개발 URL을 등록합니다.
5. 프로젝트의 Project URL과 anon/publishable key를 `.env.local`에 설정합니다.
   - `VITE_SUPABASE_URL=...`
   - `VITE_SUPABASE_ANON_KEY=...`
6. `npm run build`로 빌드한 뒤 Vercel 또는 Netlify에 배포합니다. 빌드 명령은 `npm run build`, 출력 디렉터리는 `dist`입니다.
7. 배포 플랫폼 환경 변수에도 같은 두 값을 등록하고 재배포합니다.

## 인증·보안 메모
- 화면에서 이메일 도메인을 검사하지만, 이것만으로는 보안이 되지 않습니다.
- 실제 도메인 제한은 SQL의 `auth.users` 트리거와 RLS 정책에서 강제합니다.
- 이메일 인증 링크를 실제로 소유자가 확인하도록 Supabase Confirm email을 반드시 켜세요.
- 운영 전 비밀번호 재설정, 신고/차단, 댓글, 이미지 업로드, 개인정보 처리방침 및 이용약관, 관리자 권한·콘텐츠 관리 기능을 추가하는 것을 권장합니다.
- Supabase `service_role` 키는 절대 브라우저 환경 변수(`VITE_` 접두사)에 넣지 마세요.

## 참고
현재 국가별 대학 데이터와 게시글은 화면 검토를 위한 샘플 콘텐츠입니다. 실제 파견 대학 목록·게시글은 운영 데이터로 교체해야 합니다.
