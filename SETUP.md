# 설치 안내

## 1. 패키지 설치

```
npm install
```

`package.json`에 있는 아래 패키지가 전부 설치돼요.

### 실행에 필요한 패키지 (dependencies)
- `react`, `react-dom` — 화면 UI
- `react-router-dom` — 페이지 라우팅
- `express` — 곤충 사진 분류(iNaturalist)·AI 챗봇(OpenAI) 프록시 서버(`server/index.js`)
- `cors` — 프록시 서버 CORS 허용
- `multer` — 사진 업로드(멀티파트) 처리
- `pg` — 계정/친구/진행도 저장용 Supabase(Postgres) 연결
- `dotenv` — `.env` 환경변수 로드
- `openai` — AI 말벗 챗봇(`/chat`)에서 OpenAI API 호출
- `framer-motion` — 목장 대객체 진입 시 존 배너 효과 애니메이션
- `@capacitor/core`, `@capacitor/android`, `@capacitor/app` — 같은 웹 코드를 안드로이드 앱으로 감싸기(7번), 하드웨어 뒤로가기 처리

### 개발용 패키지 (devDependencies)
- `vite`, `@vitejs/plugin-react` — 개발 서버·빌드
- `@capacitor/cli` — `npx cap sync`/`cap open` 등 앱 빌드 명령
- `concurrently` — `npm run dev` 실행 시 vite(프론트)와 프록시 서버(API)를 동시에 실행
- `tailwindcss`, `postcss`, `autoprefixer` — 스타일
- `eslint`, `eslint-plugin-react`, `eslint-plugin-react-hooks` — 코드 검사

## 2. 환경변수 설정

`.env`에 들어있는 키(`INATURALIST_JWT`, `VITE_GOOGLE_MAPS_API_KEY`, `OPENAI_API_KEY` 등)는 팀 공용 테스트 키예요.
**새로 발급받을 필요 없이, 프로젝트를 받을 때 `.env` 파일이 같이 왔는지만 확인하면 돼요.**

주의: `.env`는 `.gitignore`에 들어있어서 git으로는 자동으로 따라가지 않아요. zip으로 통째로 전달하면 같이 포함되지만,
나중에 git으로 옮기게 되면 `.env`는 별도 경로(사내 메신저, 시크릿 매니저 등)로 따로 전달해야 해요.

혹시 `.env` 파일이 없다면 `.env.example`을 복사해서 값을 채워주세요.

```
cp .env.example .env
```

| 변수 | 용도 | 없으면 |
|---|---|---|
| `DATABASE_URL` | 계정/친구/진행도 저장용 Supabase(Postgres) 연결 문자열 (Session pooler 권장) | 서버는 뜨지만 로그인 등 DB 기능이 503 |
| `INAT_OAUTH_ACCESS_TOKEN` | 탐험 사진 분석(iNaturalist) — 서버가 JWT를 자동 갱신 (6번 참고) | `INATURALIST_JWT`를 사용 |
| `INATURALIST_JWT` | 탐험 사진 분석(iNaturalist) — 매일 손으로 갱신하는 예전 방식. 위 값이 있으면 무시 | 둘 다 없으면 사진 등록 시 서버 에러 |
| `PORT` | 프록시 서버 포트 (기본 5174) | 기본값 사용 |
| `VITE_GOOGLE_MAPS_API_KEY` | 탐험 화면 동네 생태 지도 | 지도가 로드되지 않음 |
| `OPENAI_API_KEY` | AI 말벗 챗봇(`/chat`) | 챗봇이 서버 응답 대신 로컬 대체 답변만 사용 |
| `OPENAI_MODEL` | 챗봇에 쓸 OpenAI 모델 (기본 `gpt-4o-mini`) | 기본값 사용 |
| `CLIP_ENABLED` | `false`면 그림 판별(CLIP) 기능을 끔 | 켜짐 |
| `CLIP_PRELOAD` | `true`면 서버 시작 시 CLIP 모델을 미리 불러옴 | 첫 그림 판별 요청 때 불러옴 |
| `CLIP_DTYPE` | CLIP 모델 정밀도 (`q8`/`fp32`) | `q8` (Render 무료 512MB용) |

## 3. 실행

```
npm run dev
```

vite(프론트, 5173)와 프록시 서버(API, 5174)가 동시에 뜹니다. 두 개 다 있어야 사진 인식·챗봇이 동작해요.

## 4. 배포 운영 메모 (Vercel + Render + Supabase 무료 플랜)

- **Supabase 무료 프로젝트는 일주일쯤 안 쓰면 자동으로 일시정지돼요.** 그러면 로그인이 안 됩니다.
  Supabase 대시보드에서 프로젝트를 Restore하면 돌아와요(새 프로젝트를 만들면 기존 계정이 사라지니 주의).
- **Render 무료 서버는 15분간 요청이 없으면 잠들어요.** 잠든 뒤 첫 요청은 1분 가까이 걸려요.
  로그인 화면이 열릴 때 서버를 미리 깨우도록 해뒀어요.
- **서버 깨우기 (2026-12-29부터)**: Supabase 안의 예약 작업(pg_cron)이 **5분마다**
  `https://little-biologist2.onrender.com/api/health`를 불러 서버가 잠들지 않게 해요.
  이 주소는 DB까지 한 번 다녀오니, DB에도 주기적인 접속이 생겨요.
  - 설정 SQL: [`scripts/supabase-wake-render.sql`](scripts/supabase-wake-render.sql). 새 Supabase 프로젝트로 옮기면
    SQL Editor에서 이 파일을 다시 실행하세요.
  - 확인: Supabase 대시보드 > Integrations > Cron에서 `wake-render-api` 작업의 실행 기록을 보세요.
  - 끄기: SQL Editor에서 `select cron.unschedule('wake-render-api');`
  - 잠든 서버를 깨우는 요청은 Render 앞단에서 `429 Too Many Requests`로 거절될 때가 있어요(실행 기록의 응답 코드).
    그래도 다음 호출에서 깨어나니, 한두 번의 429는 신경 쓰지 않아도 돼요. 서버가 깨어 있을 때 429가 이어지면 다시 살펴보세요.
  - Render 무료 시간은 작업 공간마다 한 달 750시간이고, 서버 하나를 계속 켜 두면 최대 744시간이에요.
    Render에 무료 웹 서비스를 하나 더 만들면 시간이 모자라니 이 작업을 끄거나 간격을 다시 정하세요.
  - Supabase가 일시정지되면 이 작업도 함께 멈춰요. 일시정지 알림을 받으면 먼저 Restore하세요.
  - GitHub Actions 예약 실행은 저장소에 60일간 활동이 없으면 자동으로 꺼지니 이 용도로는 쓰지 마세요.
- **상태 확인 주소**
  - `/healthz` — 서버 프로세스만 확인
  - `/api/health` — DB 연결까지 확인 (`{"ok":true,"db":"up"}`이면 정상, 503이면 DB 문제)
  - Render > Settings > Health Check Path는 **비워두세요**. 서버가 바로 포트를 열기 때문에 기본 검사로 충분하고,
    무료(0.1 CPU)에서 그림 판별(CLIP)이 계산하는 동안 HTTP 검사가 실패하면 Render가 서버를 재시작해버려요.
- **그림 판별(CLIP)**: Render 무료에서는 서버가 깰 때마다 모델(약 150MB)을 새로 받아 준비하느라 첫 판별에
  몇 분 걸리고, 그동안 서버 전체가 느려질 수 있어요. 로그인 등이 자꾸 느려지면 `CLIP_ENABLED=false`로 끄세요.
  `CLIP_PRELOAD=true`는 무료 플랜에서 쓰지 마세요(깨울 때마다 로그인이 느려져요).
- **로그인이 안 될 때**: Render > Logs에서 `[db] schema init failed`를 찾아 뒤에 붙은 에러를 보세요.
  `Tenant or user not found`면 Supabase 일시정지/잘못된 프로젝트, `28P01`/`password authentication failed`면
  `DATABASE_URL`의 비밀번호가 바뀐 것이에요.

## 5. Supabase 프로젝트 연결/교체

1. Supabase 대시보드에서 프로젝트를 열고 상단 **Connect** → **Session pooler** 탭의 연결 문자열을 복사해요.
   (`postgresql://postgres.<프로젝트ref>:[YOUR-PASSWORD]@aws-?-<리전>.pooler.supabase.com:5432/postgres`)
   - Render는 IPv4만 되므로 **Direct connection(db.<ref>.supabase.co)은 쓰면 안 돼요.**
   - `[YOUR-PASSWORD]`는 프로젝트를 만들 때 정한 DB 비밀번호예요(대괄호도 지워요). 모르면 Project Settings >
     Database에서 재설정해요. 비밀번호에 `# / ? % @`가 있으면 URL 인코딩해야 하니, 영문+숫자로만 만드는 게 편해요.
   - `?sslmode=...`는 붙이지 마세요. 암호화(TLS)는 서버가 Supabase 인증서(`server/supabase-ca.crt`)로 직접 켜요.
2. **예전 프로젝트의 계정/진행도를 옮기려면 이 단계 전에** 해야 해요(새 DB가 완전히 비어 있을 때).
   예전 프로젝트를 Restore한 뒤 `pg_dump --schema=public --no-owner --no-privileges "<예전 URL>" | psql "<새 URL>"`.
   옮기지 않으면 새 프로젝트는 빈 DB라서 모두 새로 가입해야 해요.
3. Render > 서비스 > Environment의 `DATABASE_URL`을 이 값으로 바꾸고 저장해요(로컬은 `.env`).
4. 서버가 다시 뜨면 테이블, 기준 데이터(서식지 5 / 종 79 / 미션 82), 보안 설정(RLS)을 **자동으로** 만들어요.
   Render Logs에 `[seed] 빈 DB — ...`와 `[db] schema ready`가 찍히면 끝이에요. 따로 SQL을 실행할 필요 없어요.
   - 기준 데이터는 테이블이 완전히 비어 있을 때만 자동으로 채워요. 나중에 `src/data`의 미션/종을 고치면
     `node scripts/seed-supabase.js`로 직접 반영해요(서버 로그에 `[seed] 기준 데이터가 데이터 파일보다 적음`이 보이면 이걸 실행).

## 6. iNaturalist 토큰 자동 갱신

사진 분석에 쓰는 iNaturalist JWT는 24시간마다 만료돼요. OAuth 앱의 액세스 토큰(만료 없음)을 한 번 넣어두면
서버가 만료 1시간 전에 새 JWT를 알아서 받아와서, 매일 복사할 필요가 없어져요.

1. **앱 소유자 신청** — https://www.inaturalist.org/oauth/app_owner_application
   - 조건: 가입 2개월 이상 + 최근 한 달 동안 다른 사람 관찰에 "improving" 동정 10개 이상.
   - iNaturalist 직원이 직접 검토해서 승인까지 시간이 걸리고, 거절될 수도 있어요. 어린이 교육용 곤충 판별 앱이고
     서버에서 computervision/score_image를 부른다는 점, 하루 예상 호출 수를 솔직하게 적으세요.
   - 컴퓨터 비전 API는 공개 API가 아니라서, 사용 허락을 help@inaturalist.org에 따로 문의해두는 게 안전해요.
   - **승인 전까지는 지금처럼 `INATURALIST_JWT`를 매일 넣으면 그대로 동작해요.**
2. **앱 등록** — 승인되면 https://www.inaturalist.org/oauth/applications/new 에서
   Name `Little Biologist`, Redirect URI `https://little-biologist2.onrender.com/`, Confidential 체크 →
   Application ID와 Secret을 복사해요.
3. **액세스 토큰 받기 (내 PC에서 한 번만)**
   ```
   $env:INAT_APP_ID='앱ID'; $env:INAT_APP_SECRET='시크릿'; $env:INAT_USERNAME='아이디'; $env:INAT_PASSWORD='비밀번호'
   node scripts/inat-get-token.mjs
   Remove-Item Env:INAT_PASSWORD, Env:INAT_APP_SECRET
   ```
   구글/애플 로그인으로만 가입한 계정은 iNaturalist 설정에서 비밀번호를 먼저 만들어야 해요.
4. 출력된 값을 Render > Environment의 `INAT_OAUTH_ACCESS_TOKEN`에 넣고, 이제 필요 없는 `INATURALIST_JWT`는
   지우고 저장해요(비밀번호/시크릿은 넣지 마세요). 서버가 다시 뜨면 바로 JWT를 한 번 받아와요.
   `https://little-biologist2.onrender.com/api/health`에서 `inat`이 `"mode":"oauth"`, `"lastRefreshOk":true`이고
   `expiresAt`이 약 24시간 뒤면 성공이에요. `lastRefreshOk`가 `false`면 Render Logs의 `[inat-auth] JWT 갱신 실패`를 보세요.
5. 토큰이 유출되면 https://www.inaturalist.org/oauth/authorized_applications 에서 취소하고 3번을 다시 해요.

## 7. 안드로이드 앱 빌드

같은 웹 코드(`src/`)를 [Capacitor](https://capacitorjs.com/)로 감싼 안드로이드 앱이에요. 왜 이렇게 만들었는지는
[개발 기록 001](docs/devlog/001-web-to-android-app.md)에 정리돼 있어요.

### 가장 쉬운 방법: 자동 빌드된 APK 받기

1. GitHub 저장소 > **Actions** > **Android 디버그 APK**에서 가장 최근 실행(초록색 체크)을 열어요.
   - 앱에 영향을 주는 파일(`src/`, `public/`, `android/` 등)을 푸시하면 자동으로 빌드돼요.
   - 직접 돌리려면 **Run workflow**를 눌러요. 이 버튼은 워크플로가 `main` 브랜치에 합쳐진 뒤부터 보여요.
2. 아래쪽 **Artifacts**의 `app-debug.apk`를 받아요. GitHub에 로그인해야 받을 수 있고, 14일 동안 보관돼요.
3. 폰으로 옮겨 설치해요. 처음이면 "출처를 알 수 없는 앱 설치"를 허용해야 해요.

### 내 PC에서 빌드하기 (Android Studio)

준비물
- Node.js 22 이상
- [Android Studio](https://developer.android.com/studio) Otter(2025.2.1) 이상. JDK와 Android SDK가 함께 설치돼요.
- 테스트할 안드로이드 폰(개발자 옵션 > **USB 디버깅** 켜기) 또는 Android Studio의 에뮬레이터

```
npm install
npm run app:android
```

1. `npm run app:android`는 웹 빌드 → `android/`로 복사(`cap sync`) → Android Studio 열기를 한 번에 해요.
2. Android Studio가 처음 열리면 Gradle 동기화가 끝날 때까지 기다려요.
3. 위쪽에서 기기를 고르고 ▶ **Run**을 누르면 폰에 설치돼요.
4. 웹 코드를 고친 뒤에는 `npm run app:sync`를 실행하고 다시 ▶ **Run**을 눌러요.
   - 복사된 웹 파일(`android/app/src/main/assets/public`)은 git에 올라가지 않으니, 받은 직후에도 한 번은 꼭 sync해야 해요.

### 앱이 웹과 다르게 동작하는 부분

| 항목 | 웹 | 앱 | 관련 코드 |
|---|---|---|---|
| 서버 주소 | `/api` 상대 경로(Vercel 리라이트·vite 프록시) | `https://little-biologist2.onrender.com` 직접 호출(`VITE_API_BASE_URL`로 변경 가능) | `src/api/base.js` |
| 로그인 유지 | 탭을 닫으면 로그아웃(`sessionStorage`) | 앱을 껐다 켜도 유지(`localStorage`) | `src/router/AuthContext.jsx` |
| 출석 일수 | 로그인할 때 +1 | 로그인을 유지하므로 화면이 열릴 때 하루 한 번 출석 체크(`POST /api/users/:uid/attendance`) | 같은 파일, `server/index.js` |
| 화면 방향 | 자유 | 가로 고정. 태블릿도 유지되도록 `appCategory="game"` | `android/app/src/main/AndroidManifest.xml` |
| 뒤로가기 버튼 | 브라우저 기능 | 목장·로그인에서 두 번 누르면 종료, 그 밖에는 이전 화면 | `src/components/common/AndroidBackButtonHandler.jsx` |

### 설정 체크리스트

- **서버 배포**: 출석 체크 API는 Render 서버 코드에 들어 있어요. 이 변경이 Render에 배포돼야 앱에서 출석 일수가 올라요. 배포 전에는 출석만 멈추고 나머지는 정상이에요.
- **Google Maps 키**: 앱에서 동네 생태 지도가 뜨게 하려면 두 가지가 필요해요.
  - Google Cloud 콘솔 > API 키 > 웹사이트 제한에 `https://localhost/*`(Android)를 추가해요. iOS를 만들면 `capacitor://localhost/*`도 추가해요.
  - 자동 빌드 APK에 키를 넣으려면 저장소 Settings > Secrets and variables > Actions에 `VITE_GOOGLE_MAPS_API_KEY`를 등록해요. 키가 없어도 지도만 안 뜨고 나머지는 정상이에요.
- **Render 무료 서버**: 15분 동안 요청이 없으면 잠들어서, 앱에서도 첫 로그인이 1분 가까이 걸릴 수 있어요(4번 참고).
- **앱 ID와 이름**: 지금은 `com.littlebiologist.app` / `리틀 바이올로지스트`예요.
  - 앱 ID는 스토어에 처음 올린 뒤에는 바꿀 수 없어요.
  - 바꾸려면 출시 전에 아래를 함께 수정해요.
    - `capacitor.config.json`의 `appId`
    - `android/app/build.gradle`의 `namespace`·`applicationId`
    - `MainActivity.java`의 패키지 경로

## 8. 아이폰에서 플레이하기

iOS 앱을 빌드하려면 Mac과 Xcode가 필요해요. 그래서 아이폰은 먼저 **홈 화면 웹 앱**으로 플레이해요.
왜 이렇게 정했는지는 [개발 기록 003](docs/devlog/003-iphone-home-screen-app.md)에 있어요.

### 홈 화면 앱으로 설치하기 (무료, Mac 불필요)

1. 아이폰 **Safari**로 운영 주소 `https://little-biologist2.vercel.app`을 열어요.
2. 주소창 오른쪽 **⋯** 버튼 → **공유** → 아래로 내려서 **홈 화면에 추가**를 눌러요.
   - iOS 26 기준이에요. 이전 버전은 아래쪽 공유 버튼을 바로 누르면 돼요.
   - "웹 앱으로 열기(Open as Web App)"가 기본으로 켜져 있어요. 켜진 채로 추가해요.
   - 이름이 길어서 잘리면 여기서 바꿀 수 있어요.
3. 홈 화면에 생긴 알 아이콘을 누르면 주소창 없이 앱처럼 열려요.
4. 휴대폰을 **가로로** 돌려서 플레이해요.
   - 세로로 들면 "가로로 돌려 주세요" 안내가 떠요.
   - 화면이 돌아가지 않으면 제어 센터에서 화면 방향 잠금(자물쇠 모양 버튼)을 꺼요.

알아둘 점
- **배포가 먼저 필요해요.** 아이콘·로그인 유지·회전 안내는 이 변경이 `main`에 합쳐져 Vercel 운영 주소에 배포된 뒤부터 적용돼요.
- **처음 한 번은 로그인해야 해요.** 홈 화면 앱은 Safari와 저장 공간이 따로라서 그래요. 그다음부터는 앱을 닫았다 열어도 로그인이 유지돼요(웹 브라우저 탭은 기존처럼 탭을 닫으면 로그아웃).
- **사진·위치는 첫 사용 때 권한을 물어요.** 사진은 "사진 보관함 / 사진 찍기 / 파일 선택" 중에서 고를 수 있어요.

### 네이티브 iOS 앱으로 만들려면 (Capacitor iOS)

안드로이드 앱과 같은 코드로 진짜 iOS 앱을 만들 수 있어요. 방법은 두 가지예요.

| 방법 | 필요한 것 | 설치 방법 | 비고 |
|---|---|---|---|
| Mac에서 직접 빌드 | Mac + Xcode 26 이상, 무료 Apple ID | Xcode에서 내 아이폰으로 바로 설치 | 무료 계정은 7일마다 다시 설치해야 해요 |
| Mac 없이 클라우드 빌드 | Apple Developer Program(연 99달러), GitHub Actions(macOS) | TestFlight 앱으로 설치 | 인증서·프로비저닝 설정이 필요하고, 테스트 빌드는 90일 동안 쓸 수 있어요. 그대로 App Store 출시로 이어져요 |

Mac에서 플랫폼을 추가하는 방법
```
npm i @capacitor/ios
npx cap add ios
npx cap open ios
```
- `ios/App/App/Info.plist`에 권한 설명 문구를 넣어야 해요.
  - `NSCameraUsageDescription`: 없으면 사진 찍기를 누르는 순간 앱이 꺼져요.
  - `NSPhotoLibraryUsageDescription`
  - `NSLocationWhenInUseUsageDescription`
- Xcode에서 화면 방향을 Landscape만 체크해요.
- Google Maps 키 웹사이트 제한에 `capacitor://localhost/*`도 추가해요.
