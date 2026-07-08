# tmux + Neovim 설정

이 저장소는 tmux와 Neovim을 함께 쓰기 위한 기본 설정입니다. tmux는 세션/패널 관리, Neovim은 LSP/검색/포맷팅 중심의 개발 환경으로 구성했습니다.

## 설치

필수 도구:

- `git`
- `tmux`
- `neovim`
- `ripgrep`: Telescope 문자열 검색용
- `make`: Telescope fzf native 빌드용
- 선택: `lazygit`, `node`, `python3`
- Java/Spring 사용 시: JDK 17 이상 권장

설정 적용:

```bash
chmod +x install.sh
./install.sh
```

설치 스크립트는 아래 심볼릭 링크를 만듭니다.

```text
~/.tmux.conf -> ./tmux.conf
~/.config/nvim -> ./nvim
```

이미 기존 설정이 있다면 먼저 백업하세요.

```bash
mv ~/.tmux.conf ~/.tmux.conf.backup
mv ~/.config/nvim ~/.config/nvim.backup
```

## tmux 사용법

tmux는 터미널 안에서 여러 작업 공간을 관리하는 도구입니다. 터미널을 닫아도 tmux 세션은 남아 있을 수 있어서, 서버 실행 로그나 편집 환경을 다시 이어서 사용할 수 있습니다.

tmux의 기본 단위는 3개입니다.

```text
session: 작업 묶음. 예: backend, study, aws
window : session 안의 탭. 예: code, docker, ec2, git
pane   : window 안에서 나눈 화면. 예: nvim, server, logs
```

이 설정의 prefix는 tmux 기본값인 `Ctrl-b`입니다.

`Ctrl-b r`처럼 적힌 키는 `Ctrl-b`를 누른 뒤 손을 떼고 `r`을 누르라는 뜻입니다. `Ctrl-h`처럼 적힌 키는 `Ctrl`을 누른 채 `h`를 누르라는 뜻입니다.

### tmux 처음 시작하기

새 세션을 만듭니다.

```bash
tmux new -s backend
```

이미 만든 세션 목록을 봅니다.

```bash
tmux ls
```

기존 세션으로 다시 들어갑니다.

```bash
tmux attach -t backend
```

현재 세션에서 잠시 빠져나옵니다. 실행 중인 서버나 Neovim은 tmux 안에 그대로 남습니다.

```text
Ctrl-b d
```

세션을 완전히 종료하려면 tmux 안에서 모든 shell을 `exit` 하거나 아래 명령을 사용합니다.

```bash
tmux kill-session -t backend
```

### tmux 화면 나누기

처음에는 아래 흐름만 익히면 됩니다.

```text
Ctrl-b |    좌우로 나누기
Ctrl-b -    위아래로 나누기
Ctrl-h      왼쪽 pane으로 이동
Ctrl-j      아래 pane으로 이동
Ctrl-k      위 pane으로 이동
Ctrl-l      오른쪽 pane으로 이동
exit        현재 pane 닫기
```

예를 들어 백엔드 프로젝트에서는 이렇게 씁니다.

```text
왼쪽 큰 pane   : nvim
오른쪽 위 pane : ./gradlew bootRun
오른쪽 아래   : tail -f logs/app.log
```

### tmux window 사용하기

window는 브라우저 탭처럼 생각하면 됩니다.

```text
Ctrl-b c    새 window 만들기
Ctrl-b n    다음 window
Ctrl-b p    이전 window
Ctrl-b 1    1번 window로 이동
Ctrl-b ,    window 이름 바꾸기
Ctrl-b &    현재 window 닫기
```

추천 이름:

```text
code
docker
ec2
git
db
```

### tmux 자주 쓰는 키

| 동작 | 키 |
| --- | --- |
| prefix | `Ctrl-b` |
| 세션에서 빠져나오기 | `Ctrl-b d` |
| 새 window | `Ctrl-b c` |
| 다음/이전 window | `Ctrl-b n`, `Ctrl-b p` |
| 설정 다시 불러오기 | `Ctrl-b r` |
| 세로 분할 | `Ctrl-b \|` |
| 가로 분할 | `Ctrl-b -` |
| pane 이동 | `Ctrl-b h/j/k/l` |
| tmux/Neovim 통합 이동 | `Ctrl-h/j/k/l` |
| pane 크기 조절 | `Ctrl-b H/J/K/L` |
| copy mode | `Ctrl-b [` |
| tmux 플러그인 설치 | `Ctrl-b I` |

처음 tmux를 연 뒤 `Ctrl-b I`를 눌러 TPM 플러그인을 설치하세요.

포함된 tmux 플러그인:

- `tmux-sensible`: 기본 동작 개선
- `tmux-resurrect`: 세션 저장/복원
- `tmux-continuum`: 세션 자동 저장/복원
- `vim-tmux-navigator`: tmux와 Neovim 사이 이동 통합

## Neovim 사용법

Neovim은 Vim 계열 에디터라서 모드가 있습니다. 처음 쓰면 이 부분이 가장 헷갈립니다.

```text
Normal mode : 이동, 검색, 명령 실행
Insert mode : 글자 입력
Visual mode : 블록 선택
Command mode: 저장, 종료 같은 : 명령 실행
```

Neovim을 엽니다.

```bash
nvim
```

특정 파일을 열 수도 있습니다.

```bash
nvim src/main/java/com/example/App.java
```

처음 `nvim`을 실행하면 `lazy.nvim`이 자동 설치되고 플러그인을 내려받습니다.

### Neovim 기본 조작

처음에는 이 키만 알아도 편집할 수 있습니다.

| 동작 | 키 |
| --- | --- |
| 입력 시작 | `i` |
| 입력 종료 / Normal mode로 돌아가기 | `Esc` |
| 저장 | `Space w` 또는 `:w` |
| 종료 | `Space q` 또는 `:q` |
| 저장하고 종료 | `:wq` |
| 강제 종료 | `:q!` |
| 한 줄 삭제 | `dd` |
| 복사 | `yy` |
| 붙여넣기 | `p` |
| 실행 취소 | `u` |
| 다시 실행 | `Ctrl-r` |

가장 기본 흐름은 아래와 같습니다.

```text
1. nvim으로 파일 열기
2. i를 눌러 입력
3. Esc로 Normal mode 복귀
4. Space w로 저장
5. Space q로 종료
```

### Neovim 이동

방향키도 되지만 Vim 방식은 아래 키를 많이 씁니다.

```text
h    왼쪽
j    아래
k    위
l    오른쪽
gg   파일 맨 위
G    파일 맨 아래
0    줄 맨 앞
$    줄 맨 뒤
```

검색은 `/`를 사용합니다.

```text
/검색어    아래 방향 검색
n         다음 검색 결과
N         이전 검색 결과
Esc       검색 하이라이트 해제
```

### 파일 열기와 검색

이 설정에서는 `Space`가 leader 키입니다. `Space ff`는 `Space`를 누른 뒤 `f`, `f`를 차례대로 누르라는 뜻입니다.

주요 키:

| 동작 | 키 |
| --- | --- |
| leader | `Space` |
| 저장 | `Space w` |
| 종료 | `Space q` |
| 파일 탐색 | `Space e` |
| 파일 검색 | `Space ff` |
| 문자열 검색 | `Space fg` |
| 최근 파일 | `Space fr` |
| 버퍼 검색 | `Space fb` |
| 도움말 검색 | `Space fh` |
| Git UI | `Space gg`, `Space gs` |
| 포맷 | `Space lf` |
| 이전/다음 진단 | `[d`, `]d` |
| 현재 줄 진단 | `Space ld` |

LSP가 붙은 파일에서는 아래 키도 사용할 수 있습니다.

| 동작 | 키 |
| --- | --- |
| 정의로 이동 | `gd` |
| 참조 찾기 | `gr` |
| 구현으로 이동 | `gI` |
| 문서 보기 | `K` |
| 이름 변경 | `Space lr`, `Space rn` |
| 코드 액션 | `Space la` |

### 파일 탐색기 사용

`Space e`를 누르면 VS Code 왼쪽 사이드바처럼 파일 트리가 열립니다. 다시 `Space e`를 누르면 닫힙니다.

```text
Enter    파일/폴더 열기
h        열린 폴더 접기
l        폴더 펼치기 또는 파일 열기
a        새 파일/폴더 만들기
d        삭제
r        이름 바꾸기
R        새로고침
q        파일 탐색기 닫기
```

파일을 수정하다가 왼쪽 파일 트리로 다시 가려면:

```text
Esc       입력 모드에서 Normal mode로 나오기
Ctrl-h    왼쪽 파일 트리로 이동
Ctrl-l    파일 트리에서 코드 편집 화면으로 돌아가기
```

마우스를 켜둔 터미널이라면 파일 트리 영역을 클릭해서 이동해도 됩니다.

### 코드 검색 예시

프로젝트 안에서 파일 이름으로 찾기:

```text
Space ff
```

프로젝트 안에서 특정 문자열 찾기:

```text
Space fg
```

최근 열었던 파일 찾기:

```text
Space fr
```

### LSP 기능 사용 예시

Java, Python, TypeScript 파일을 열면 LSP가 자동으로 붙습니다.

```text
gd        함수/클래스 정의로 이동
gr        참조 목록 보기
K         문서/타입 설명 보기
Space rn 이름 변경
Space la 코드 액션
[d        이전 오류
]d        다음 오류
```

### tmux와 Neovim 같이 쓰기

이 설정은 tmux pane과 Neovim split 사이를 같은 키로 이동합니다.

```text
Ctrl-h    왼쪽
Ctrl-j    아래
Ctrl-k    위
Ctrl-l    오른쪽
```

Neovim 안에 split이 있으면 split 사이를 이동하고, 더 이상 갈 곳이 없으면 tmux pane으로 넘어갑니다.

## 포함된 Neovim 플러그인

- `lazy.nvim`: 플러그인 매니저
- `tokyonight.nvim`: 컬러 테마
- `lualine.nvim`: 상태바
- `which-key.nvim`: 키맵 안내
- `telescope.nvim`: 파일/문자열 검색
- `nvim-treesitter`: 문법 파싱/하이라이트
- `mason.nvim`: LSP 설치 관리
- `nvim-lspconfig`: LSP 연결
- `blink.cmp`: 자동완성
- `nvim-autopairs`: 괄호/따옴표 자동완성
- `conform.nvim`: 포맷팅
- `nvim-lint`: lint 실행
- `neo-tree.nvim`: VS Code 스타일 파일 트리
- `gitsigns.nvim`: Git 변경 표시
- `lazygit.nvim`: lazygit 연동
- `vim-tmux-navigator`: tmux/Neovim 이동 통합

## 언어 서버와 포맷터

기본 LSP:

- Lua: `lua_ls`
- Java/Spring: `jdtls`
- TypeScript/JavaScript: `ts_ls`
- Python: `pyright`

기본 포맷터:

- Lua: `stylua`
- JS/TS/JSON/Markdown: `prettier` 또는 `prettierd`
- Python: `ruff_format` 또는 `black`

기본 linter:

- Python: `ruff`

Neovim에서 `:Mason`을 실행하면 LSP, formatter, linter 설치 상태를 확인하고 추가 설치할 수 있습니다.

## 추천 작업 흐름

1. 터미널에서 `tmux new -s work`로 작업 세션을 엽니다.
2. `Ctrl-b |`, `Ctrl-b -`로 필요한 pane을 나눕니다.
3. 한 pane에서 `nvim`을 실행합니다.
4. Neovim 안에서는 `Space ff`, `Space fg`로 파일과 코드를 찾습니다.
5. tmux pane과 Neovim window 사이는 `Ctrl-h/j/k/l`로 이동합니다.
6. 작업이 끝나도 tmux 세션은 유지되며, resurrect/continuum이 세션 복원을 도와줍니다.

## VS Code 대체용 tmux 레이아웃

VS Code 대신 Neovim을 메인 편집기로 쓰고, 오른쪽에는 `opencode`나 `claude` 같은 AI 터미널을 띄우는 레이아웃입니다.

```text
dev
└── window 1: code
    ├── 왼쪽 위   : nvim
    ├── 왼쪽 아래 : lazygit
    └── 오른쪽    : opencode 또는 claude
```

프로젝트 루트에서 실행합니다.

```bash
/Users/hong-yeonghwan/Desktop/tmux\ \&\ neovim/scripts/dev-session.sh
```

기본 동작:

- 왼쪽 위 65% 영역에서 `nvim` 실행
- 오른쪽 35% 영역에서 `opencode` 실행, 없으면 `claude` 실행
- 왼쪽 아래 25% 영역에서 `lazygit` 실행, 없으면 `git status` 표시

Neovim 안에서는 `Space e`로 VS Code 사이드바 같은 파일 트리를 열고 닫습니다.

처음부터 파일 트리를 열고 싶으면 `NVIM_CMD`를 바꿉니다.

```bash
NVIM_CMD="nvim -c 'Neotree toggle left'" \
/Users/hong-yeonghwan/Desktop/tmux\ \&\ neovim/scripts/dev-session.sh
```

AI 터미널을 직접 지정하고 싶으면 `AI_CMD`를 넘깁니다.

```bash
AI_CMD="claude" \
/Users/hong-yeonghwan/Desktop/tmux\ \&\ neovim/scripts/dev-session.sh
```

git 영역도 원하는 명령으로 바꿀 수 있습니다.

```bash
GIT_CMD="git log --oneline --graph --decorate --all -n 30" \
/Users/hong-yeonghwan/Desktop/tmux\ \&\ neovim/scripts/dev-session.sh
```

다른 이름의 세션을 만들고 싶으면 `SESSION_NAME`을 바꿉니다.

```bash
SESSION_NAME=my-app \
/Users/hong-yeonghwan/Desktop/tmux\ \&\ neovim/scripts/dev-session.sh
```

이미 `dev` 세션이 있으면 기존 세션으로 이동합니다. 레이아웃을 새로 만들고 싶을 때만 아래처럼 실행합니다.

```bash
RESET_SESSION=1 \
/Users/hong-yeonghwan/Desktop/tmux\ \&\ neovim/scripts/dev-session.sh
```

주의: `RESET_SESSION=1`은 기존 `dev` tmux 세션을 종료합니다. 그 안에서 실행 중이던 Neovim, AI 터미널, git 화면도 같이 닫힙니다.

## 백엔드 개발용 tmux 레이아웃

Spring Boot, Docker, DB, EC2를 같이 다룰 때는 보통 세션 하나를 이렇게 씁니다.

```text
backend
├── window 1: code
│   ├── nvim
│   ├── ./gradlew bootRun
│   └── tail -f logs
├── window 2: docker-db
│   ├── docker ps
│   ├── mysql 또는 psql
│   └── redis-cli
├── window 3: ec2
│   └── ssh EC2
└── window 4: git
    └── lazygit
```

처음 시작 예시:

```bash
tmux new -s backend
```

첫 window에서 `Ctrl-b |`, `Ctrl-b -`로 pane을 나누고, 필요하면 `Ctrl-b c`로 Docker/EC2/Git용 window를 추가합니다.

### 백엔드 레이아웃 자동 생성

매번 손으로 나누기 귀찮으면 이 저장소의 스크립트를 프로젝트 루트에서 실행하면 됩니다.

```bash
/Users/hong-yeonghwan/Desktop/tmux\ \&\ neovim/scripts/backend-session.sh
```

그러면 현재 폴더를 기준으로 아래 tmux 세션이 만들어집니다.

```text
backend
├── code
│   ├── nvim
│   ├── server
│   └── logs
├── docker-db
│   ├── docker ps
│   └── db shell
├── ec2
│   └── ssh
└── git
    └── lazygit 또는 git status
```

Spring Boot 실행과 로그 tail까지 자동으로 하고 싶으면 환경변수로 명령을 넘깁니다.

```bash
APP_CMD="./gradlew bootRun" \
LOG_CMD="tail -f logs/app.log" \
/Users/hong-yeonghwan/Desktop/tmux\ \&\ neovim/scripts/backend-session.sh
```

DB나 EC2도 자동으로 열 수 있습니다.

```bash
APP_CMD="./gradlew bootRun" \
LOG_CMD="tail -f logs/app.log" \
DB_CMD="redis-cli" \
EC2_CMD="ssh ubuntu@your-ec2-host" \
/Users/hong-yeonghwan/Desktop/tmux\ \&\ neovim/scripts/backend-session.sh
```

다른 이름의 세션을 만들고 싶으면 `SESSION_NAME`을 바꿉니다.

```bash
SESSION_NAME=order-api \
APP_CMD="./gradlew bootRun" \
/Users/hong-yeonghwan/Desktop/tmux\ \&\ neovim/scripts/backend-session.sh
```

이미 `backend` 세션이 있으면 새로 만들지 않고 기존 세션으로 이동합니다. tmux 안에서 실행하면 `attach` 대신 `switch-client`를 사용하므로 중첩 tmux 경고가 나지 않습니다.

기존 `backend` 세션이 이미 있으면 레이아웃이 바뀌지 않습니다. 기존 세션을 지우고 위 레이아웃으로 다시 만들고 싶을 때만 아래처럼 실행합니다.

```bash
RESET_SESSION=1 \
/Users/hong-yeonghwan/Desktop/tmux\ \&\ neovim/scripts/backend-session.sh
```

주의: `RESET_SESSION=1`은 기존 `backend` tmux 세션을 종료합니다. 그 안에서 실행 중이던 서버, 로그, 편집 중인 작업도 같이 닫힙니다.
