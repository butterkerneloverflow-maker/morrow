# morrow

아이폰과 맥에서 함께 쓰는 개인 캘린더. TimeTree처럼 월간 달력에 일정 바를 보여주고, 날짜를 누르면 그날의 일정과 할 일(세부항목 포함)을 볼 수 있어요.

- 홈 화면(아이폰)·Dock(맥)에 설치해서 브라우저 주소창 없이 앱처럼 열려요.
- 한 번 열고 나면 앱 파일이 기기에 저장돼서 바로 뜨고, 인터넷이 끊겨도 열려요.
- 같은 계정으로 로그인한 기기끼리 일정·할 일·태그가 자동으로 동기화돼요 (Supabase).
- 인터넷이 끊긴 동안 바꾼 내용은 기기에 보관했다가 다시 연결되면 저장돼요.

## 처음 한 번 설정

### 1. Supabase 프로젝트 (동기화 저장소, 무료)
1. https://supabase.com 에서 가입 → **New project** (Region: Northeast Asia (Seoul)).
2. 왼쪽 **SQL Editor** → `supabase/schema.sql` 내용을 붙여넣고 **Run**.
3. **Authentication → Sign In / Providers → Email**에서 **Confirm email**을 끄면 가입하자마자 바로 로그인돼요.
4. **Project Settings → API**(또는 Data API)에서 **Project URL**과 **anon / publishable key**를 복사해 `config.js`에 넣어요.
5. 아이폰·맥에서 계정을 만든 뒤에는 **Authentication → Sign In / Providers**에서 **Allow new users to sign up**을 꺼두면 다른 사람이 가입할 수 없어요.

### 2. GitHub Pages로 배포
저장소 **Settings → Pages → Build and deployment**: Source를 **Deploy from a branch**, Branch를 `main` / `/ (root)`로 두고 저장. 몇 분 뒤 `https://<계정>.github.io/morrow/`에서 열려요.

### 3. 기기에 설치
- **아이폰**: 사파리로 주소를 열고 공유 버튼 → **홈 화면에 추가**.
- **맥**: 사파리로 열고 메뉴 **파일 → Dock에 추가** (또는 크롬 주소창의 설치 아이콘).

### 4. 예전 기록 옮기기
Claude 아티팩트에서 쓰던 기록은 `morrow-backup.json` 파일로 받아뒀어요. 로그인한 뒤 왼쪽 위 메뉴(☰) → **기존 기록 가져오기**로 한 번만 불러오면 돼요. (개인 기록이라 이 저장소에는 올리지 않아요.)

## 파일 구성

| 파일 | 내용 |
| --- | --- |
| `index.html` | 앱 전체 (화면·스타일·스크립트가 한 파일) |
| `config.js` | Supabase 주소와 공개 키 |
| `sw.js` | 앱 파일 캐시 (빠른 실행·오프라인) |
| `manifest.webmanifest`, `icons/` | 홈 화면 앱 정보와 아이콘 |
| `vendor/supabase.js` | Supabase 클라이언트 (supabase-js 2.110.0) |
| `supabase/schema.sql` | 데이터베이스 테이블과 권한 |

## 로컬에서 실행
```sh
python3 -m http.server 8000
```
→ http://localhost:8000

## 업데이트가 기기에 반영되는 방식
앱은 저장된 파일로 먼저 뜨고, 뒤에서 새 파일을 받아요. 그래서 배포한 변경은 **한 번 더 열 때** 보여요. 바로 모든 기기에 적용하고 싶으면 `sw.js`의 `VERSION`을 올려요.
