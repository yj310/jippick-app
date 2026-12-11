import '../models/term.dart';

/// 용어 사전의 문구를 한 파일에 모았어요. **검수 전**이에요.
///
/// - `summary`와 융자금의 모든 문구는 Figma에 적힌 그대로예요.
/// - 융자금이 아닌 용어의 `reason`과 `question`은 Figma에 없어서 새로 썼어요 (// 새 문구).
///   `meaning`은 용어 사전의 설명을 그대로 넣었어요.
abstract final class SampleTerms {
  static const all = <Term>[
    // ── 돈
    Term(
      id: 'loan',
      name: '융자금',
      category: TermCategory.money,
      summary: '집주인이 이 집을 담보로 빌린 돈',
      meaning: '이 화면에서는 집주인이 이 집을 담보로 빌린 돈을 뜻해요.',
      reason: '집에 잡힌 담보는 보증금을 돌려받는 데 영향을 줄 수 있어요. 미기재는 대출이 없다는 뜻이 아니니 따로 물어보세요.',
      question: '등기사항증명서에서 근저당권이 설정돼 있는지 함께 볼 수 있나요?',
      prepMemo: '방문할 때 등기사항증명서를 같이 보기',
    ),
    Term(
      id: 'deposit',
      name: '보증금',
      category: TermCategory.money,
      summary: '계약이 끝나면 돌려받기로 하고 맡기는 돈',
      meaning: '계약이 끝나면 돌려받기로 하고 맡기는 돈',
      reason: '계약이 끝나고 돌려받을 돈이라, 금액과 돌려받는 날을 계약서에서 확인해요.', // 새 문구
      question: '보증금은 계약이 끝나는 날 바로 돌려받을 수 있나요?', // 새 문구
    ),
    Term(
      id: 'maintenance',
      name: '관리비',
      category: TermCategory.money,
      summary: '월세와 따로 내는 공용 비용',
      meaning: '월세와 따로 내는 공용 비용',
      reason: '집마다 포함되는 항목이 달라요. 따로 내는 요금이 있는지 물어보세요.', // 새 문구
      question: '관리비에 포함된 항목과 따로 내는 요금을 알려 주실 수 있나요?', // 새 문구
    ),
    Term(
      id: 'guarantee-insurance',
      name: '보증보험',
      category: TermCategory.money,
      summary: '보증금을 못 돌려받을 때 대신 받는 보험',
      meaning: '보증금을 못 돌려받을 때 대신 받는 보험',
      reason: '가입할 수 없는 집도 있어요. 계약하기 전에 가입할 수 있는지 확인해요.', // 새 문구
      question: '이 집은 보증보험에 가입할 수 있나요?', // 새 문구
    ),
    // ── 권리
    Term(
      id: 'mortgage',
      name: '근저당',
      category: TermCategory.rights,
      summary: '빌린 돈을 못 갚으면 집으로 갚겠다는 약속',
      meaning: '빌린 돈을 못 갚으면 집으로 갚겠다는 약속',
      reason: '근저당이 많으면 보증금을 돌려받기 어려울 수 있어요. 얼마가 잡혀 있는지 확인해요.', // 새 문구
      question: '이 집에 설정된 근저당이 얼마인지 알 수 있나요?', // 새 문구
    ),
    Term(
      id: 'registry',
      name: '등기사항증명서',
      category: TermCategory.rights,
      summary: '집의 주인과 빚이 적혀 있는 공식 문서',
      meaning: '집의 주인과 빚이 적혀 있는 공식 문서',
      reason: '집주인이 누구인지, 집에 빚이 있는지 여기서 확인해요.', // 새 문구
      question: '오늘 뗀 등기사항증명서를 함께 볼 수 있나요?', // 새 문구
    ),
    Term(
      id: 'fixed-date',
      name: '확정일자',
      category: TermCategory.rights,
      summary: '계약서에 날짜를 공식으로 남기는 도장',
      meaning: '계약서에 날짜를 공식으로 남기는 도장',
      reason: '확정일자를 받아 두면 보증금을 돌려받는 순서를 지키는 데 도움이 돼요.', // 새 문구
      question: '계약한 뒤 확정일자는 어디서 받으면 되나요?', // 새 문구
    ),
    Term(
      id: 'move-in-report',
      name: '전입신고',
      category: TermCategory.rights,
      summary: '이 집에 산다고 주민센터에 알리는 일',
      meaning: '이 집에 산다고 주민센터에 알리는 일',
      reason: '전입신고를 해야 세입자로서 보호받을 수 있어요. 신고할 수 있는 집인지 확인해요.', // 새 문구
      question: '이 집에 전입신고를 할 수 있나요?', // 새 문구
    ),
    // ── 계약
    Term(
      id: 'down-payment',
      name: '계약금',
      category: TermCategory.contract,
      summary: '계약할 때 먼저 내는 돈',
      meaning: '계약할 때 먼저 내는 돈',
      reason: '계약을 취소하면 돌려받지 못할 수 있어요. 금액과 조건을 먼저 확인해요.', // 새 문구
      question: '계약금은 얼마이고, 어떤 경우에 돌려받을 수 있나요?', // 새 문구
    ),
    Term(
      id: 'balance',
      name: '잔금',
      category: TermCategory.contract,
      summary: '입주하는 날 내는 나머지 돈',
      meaning: '입주하는 날 내는 나머지 돈',
      reason: '잔금을 내기 전에 집 상태와 등기사항증명서를 한 번 더 확인해요.', // 새 문구
      question: '잔금을 내는 날 등기사항증명서를 다시 확인할 수 있나요?', // 새 문구
    ),
    Term(
      id: 'special-terms',
      name: '특약',
      category: TermCategory.contract,
      summary: '계약서에 따로 적어 두는 약속',
      meaning: '계약서에 따로 적어 두는 약속',
      reason: '말로 한 약속은 남지 않아요. 중요한 약속은 특약으로 적어 달라고 해요.', // 새 문구
      question: '말씀하신 내용을 계약서 특약에 적어 주실 수 있나요?', // 새 문구
    ),
    Term(
      id: 'brokerage-fee',
      name: '중개보수',
      category: TermCategory.contract,
      summary: '중개사에게 내는 수수료',
      meaning: '중개사에게 내는 수수료',
      reason: '금액은 계약 전에 정해 두는 게 좋아요. 얼마인지 미리 물어봐요.', // 새 문구
      question: '중개보수는 얼마인가요?', // 새 문구
    ),
  ];

  /// Figma 용어 사전에 없는 용어. 예시 데이터를 늘리려고 새로 썼어요. **전부 새 문구이고 검수 전**이에요.
  static const extra = <Term>[
    // ── 돈
    Term(
      id: 'jeonse',
      name: '전세',
      category: TermCategory.money,
      summary: '월세 없이 큰 보증금을 맡기고 사는 방식',
      meaning: '다달이 내는 돈 없이 큰 보증금을 맡기고 사는 방식이에요.',
      reason: '맡기는 돈이 커서, 집에 잡힌 빚과 보증보험을 먼저 확인해요.',
      question: '전세 보증금을 지키려면 어떤 서류를 확인하면 되나요?',
    ),
    Term(
      id: 'semi-jeonse',
      name: '반전세',
      category: TermCategory.money,
      summary: '보증금을 높이고 월세를 낮춘 방식',
      meaning: '보증금을 높이는 대신 월세를 낮춘 방식이에요.',
      reason: '보증금과 월세를 얼마나 바꿀 수 있는지는 집마다 달라요.',
      question: '보증금을 올리면 월세를 얼마나 낮출 수 있나요?',
    ),
    Term(
      id: 'utilities',
      name: '공과금',
      category: TermCategory.money,
      summary: '전기·수도·가스처럼 쓴 만큼 내는 요금',
      meaning: '전기·수도·가스처럼 쓴 만큼 내는 요금이에요.',
      reason: '관리비에 들어 있지 않으면 다달이 따로 내야 해요.',
      question: '전기·수도·가스 요금은 한 달에 보통 얼마쯤 나오나요?',
    ),
    // ── 권리
    Term(
      id: 'opposing-power',
      name: '대항력',
      category: TermCategory.rights,
      summary: '집주인이 바뀌어도 계속 살 수 있는 힘',
      meaning: '집주인이 바뀌어도 계약한 기간 동안 계속 살 수 있는 힘이에요.',
      reason: '이사하고 전입신고를 해야 생겨요. 전입신고를 할 수 있는 집인지 확인해요.',
      question: '이사하는 날 바로 전입신고를 할 수 있나요?',
    ),
    Term(
      id: 'priority-repayment',
      name: '우선변제권',
      category: TermCategory.rights,
      summary: '집이 넘어가도 보증금을 먼저 돌려받는 권리',
      meaning: '집이 경매로 넘어가도 보증금을 먼저 돌려받을 수 있는 권리예요.',
      reason: '전입신고와 확정일자를 둘 다 갖춰야 생겨요.',
      question: '확정일자를 받는 데 필요한 서류가 있나요?',
    ),
    Term(
      id: 'senior-deposit',
      name: '선순위 보증금',
      category: TermCategory.rights,
      summary: '나보다 먼저 돌려받는 다른 세입자의 보증금',
      meaning: '같은 건물에서 나보다 먼저 돌려받는 다른 세입자의 보증금이에요.',
      reason: '먼저 나가는 돈이 많으면 내 보증금을 돌려받기 어려울 수 있어요.',
      question: '이 건물에 저보다 먼저 들어온 세입자의 보증금이 얼마인지 알 수 있나요?',
    ),
    // ── 계약
    Term(
      id: 'implicit-renewal',
      name: '묵시적 갱신',
      category: TermCategory.contract,
      summary: '서로 말이 없으면 계약이 그대로 이어지는 것',
      meaning: '계약이 끝날 때 서로 말이 없으면 같은 조건으로 이어지는 것을 말해요.',
      reason: '나가거나 조건을 바꾸려면 언제까지 말해야 하는지 알아 둬요.',
      question: '계약을 이어 가지 않으려면 언제까지 말씀드려야 하나요?',
    ),
    Term(
      id: 'restoration',
      name: '원상복구',
      category: TermCategory.contract,
      summary: '나갈 때 집을 처음 상태로 돌려놓는 일',
      meaning: '나갈 때 집을 들어올 때의 상태로 돌려놓는 일이에요.',
      reason: '어디까지 돌려놓아야 하는지 미리 정해 두면 나갈 때 다툼이 줄어요.',
      question: '나갈 때 제가 고쳐 놓아야 하는 범위가 어디까지인가요?',
      prepMemo: '들어가는 날 벽과 바닥 사진 찍어 두기',
    ),
    Term(
      id: 'renewal-right',
      name: '계약갱신요구권',
      category: TermCategory.contract,
      summary: '계약을 한 번 더 이어 가자고 요구할 권리',
      meaning: '계약이 끝날 때 한 번 더 이어 가자고 요구할 수 있는 권리예요.',
      reason: '쓸 수 있는 때와 횟수가 정해져 있어요.',
      question: '계약이 끝날 때 같은 조건으로 한 번 더 살 수 있나요?',
    ),
  ];

  /// 분류 순서대로 합친 것.
  static final demo = <Term>[
    for (final c in TermCategory.values) ...[
      for (final t in all)
        if (t.category == c) t,
      for (final t in extra)
        if (t.category == c) t,
    ],
  ];
}
