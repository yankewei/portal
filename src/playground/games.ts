export const games = [
  {
    slug: "twin-cats",
    title: "双猫开饭",
    englishTitle: "Twin Cats",
    category: "益智解谜",
    description:
      "一次滑动，两只猫同步移动。借助障碍物和机关，让它们同时到达各自的饭碗。共 36 关。",
    instructions:
      "拖动棋盘（电脑也可用方向键），让两只猫同时回到同色饭碗。进度保存在本机浏览器。",
    cover: "/image/play/twin-cats.jpg",
  },
  {
    slug: "hotpot",
    title: "火锅最佳时机",
    englishTitle: "Hot Pot Timing",
    category: "时机挑战",
    description:
      "观察白圈与金圈重合的瞬间，及时捞出食材。挑战五道食材或一锅齐涮。",
    instructions:
      "点击食材开始，等白圈与金圈重合时再点击。游戏中的时间仅供互动体验，并非真实烹饪时间。",
    cover: "/image/play/hotpot.jpg",
  },
  {
    slug: "fair-share",
    title: "一碗水端平",
    englishTitle: "Fair Share",
    category: "休闲益智",
    description:
      "两只猫等着开饭！一刀切开食物，尽量让橘猫和灰猫分到一样重的两份，挑战五道菜。",
    instructions:
      "在食物上按住并划过（电脑用鼠标拖动），松手后自动称重。分得一样重，两只猫都会开心。点击换菜或重试，挑战五道菜全部平分。",
    cover: "/image/play/fair-share.jpg",
  },
] as const;
