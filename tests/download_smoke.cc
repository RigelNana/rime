#include <rime_api.h>
#include <iostream>
#include <stdexcept>
#include <string>
#include <utility>
#include <vector>

int main(int argc, char** argv) {
  if (argc != 3) return 2;
  auto* api = rime_get_api();
  RIME_STRUCT(RimeTraits, traits);
  const char* modules[] = {"default", "lua", nullptr};
  traits.user_data_dir = argv[1];
  traits.shared_data_dir = argv[2];
  traits.app_name = "rime.download-check";
  traits.modules = modules;
  traits.min_log_level = 2;
  api->setup(&traits);
  api->initialize(&traits);
  auto session = api->create_session();
  int result = 0;
  try {
    auto select = [&](const char* schema) {
      api->clear_composition(session);
      if (!api->select_schema(session, schema))
        throw std::runtime_error(std::string("Cannot load schema: ") + schema);
      for (const auto* option : {"ascii_mode", "pinyin", "emoji_cn", "simplification",
                                 "charset_comment_filter", "udpf_switch"})
        api->set_option(session, option, false);
      api->set_option(session, "extended_char", true);
    };
    auto check = [&](const char* keys, const char* expected, const char* comment = "") {
      api->clear_composition(session);
      api->simulate_key_sequence(session, keys);
      std::vector<std::pair<std::string, std::string>> candidates;
      RIME_STRUCT(RimeContext, context);
      if (api->get_context(session, &context)) {
        for (int i = 0; i < context.menu.num_candidates; ++i) {
          const auto& c = context.menu.candidates[i];
          candidates.emplace_back(c.text ? c.text : "", c.comment ? c.comment : "");
        }
        api->free_context(&context);
      }
      std::string committed;
      RIME_STRUCT(RimeCommit, commit);
      if (api->get_commit(session, &commit)) {
        committed = commit.text ? commit.text : "";
        api->free_commit(&commit);
      }
      bool found = !*expected ? candidates.empty() && committed.empty()
                             : !*comment && committed == expected;
      for (const auto& c : candidates)
        found |= *expected && c.first == expected && c.second.find(comment) != std::string::npos;
      if (!found)
        throw std::runtime_error(std::string("Unexpected candidates for ") + keys + ": expected " + expected);
    };
    auto candidates_for = [&](const char* input) {
      api->clear_composition(session);
      api->set_input(session, input);
      std::vector<std::string> words;
      RimeCandidateListIterator iterator{};
      if (api->candidate_list_begin(session, &iterator)) {
        while (api->candidate_list_next(&iterator))
          words.emplace_back(iterator.candidate.text);
        api->candidate_list_end(&iterator);
      }
      return words;
    };
    auto exact = [&](const char* input, const std::vector<std::string>& expected) {
      if (candidates_for(input) != expected)
        throw std::runtime_error(std::string("Wrong full candidate list for ") + input);
    };
    RimeSchemaList schemas{};
    if (!api->get_schema_list(&schemas)) throw std::runtime_error("Cannot list schemas");
    bool expected_schemas = schemas.size == 5;
    for (size_t i = 0; i < schemas.size; ++i) {
      std::string id(schemas.list[i].schema_id);
      expected_schemas &= (id != "tigress" && id != "qj_mingyu" && id != "qj_heming" &&
                           id != "qj_meta" && id != "qj_cf");
    }
    api->free_schema_list(&schemas);
    if (!expected_schemas)
      throw std::runtime_error("Expected five visible schemas without internal dependencies");

    select("flypy");
    if (api->get_option(session, "flypy_big")) throw std::runtime_error("Flypy should default to standard dict");
    check("ni", "你");
    check("nirx", "你");
    check(";w", "？");
    check("mhwv", "");
    // 从真正的 Rime switcher 展开选项并切到大词库。
    check("{F4}2", "标准词库", "大词库");
    api->simulate_key_sequence(session, "4");
    if (!api->get_option(session, "flypy_big")) throw std::runtime_error("Switcher did not toggle Flypy big dict");
    check("mhwv", "门户网站");
    check("gdyg", "孤独摇滚");
    check("ni", "你");
    api->set_option(session, "flypy_big", false);
    check("mhwv", "");
    check("&hguu", "丁");
    check("&xxve", "\U000323b0");
    check("aary", "");
    check("tiga", "");
    check("aary{Control+h}", "𠼞");
    check("aary", "𠼞");
    exact("tiga", {"體", "䪆"});
    api->set_option(session, "charset_comment_filter", true);
    api->set_option(session, "udpf_switch", true);
    check("aar`", "𠼞", "[扩B] U+20F1E");
    api->set_option(session, "extended_char", true);
    check("aar`", "");
    check("tiga", "");
    check("ni``", "泥", "nidb");
    check("jx``", "夹", "jxan");
    check("~ni", "你", "nirx");
    select("tiger");
    if (!api->get_option(session, "dz_ci")) throw std::runtime_error("Tiger should default to characters");
    check("n", "在");
    exact("djd", {"哈", "呌"});
    // 从真正的 Rime switcher 展开选项并切到字词混输。
    check("{F4}2", "纯单字", "字词混输");
    api->simulate_key_sequence(session, "4");
    if (api->get_option(session, "dz_ci")) throw std::runtime_error("Switcher did not toggle Tiger");
    check("n", "现在");
    check("neng{space}", "现在");  // 词库独有编码也必须能正常逐键输入。
    exact("djd", {"呌", "哈"});
    check("n{Control+Shift+D}{space}", "在");
    exact("djd", {"哈", "呌"});
    check("`ni", "你");
    check("=1+1", "1+1=2");
    select("lansanguanfang");
    if (api->get_option(session, "dz_ci")) throw std::runtime_error("Lansan should default to mixed");
    check("n", "你");
    exact("aipg", {"演示", "淙", "泳帽"});
    check("{F4}2", "字词混输", "纯单字");
    api->simulate_key_sequence(session, "4");
    if (!api->get_option(session, "dz_ci")) throw std::runtime_error("Switcher did not toggle Lansan");
    exact("aipg", {"淙"});
    check("aipg{space}", "淙");
    check("`ni", "你", "nri");
    check("=1+1", "1+1=2");
    check("'hello", "hellos");
    // 扩展字是一个 Unicode 字符，不能按 UTF-8 字节数误删。
    api->set_option(session, "extended_char", false);
    exact("weiu", {"𫃕"});
    check("iboa{space}", "鿍");
    check("vcmd{space}", "鿬");
    check("uyll", "鿿");
    api->set_option(session, "extended_char", true);
    exact("weiu", {});
    check("aipg{Control+Shift+D}{space}", "演示");
    // 空格提交首选，覆盖新词频排序，也覆盖“未按主观喜好改频”的同码组。
    check("tjaf{space}", "魔法");
    check("dmjv{space}", "屋子");
    check("obwc{space}", "格式");
    check("hjsm{space}", "就不是");
    check("eohn{space}", "询问");
    check("nrnd{space}", "唱着");
    // 未触及前三选约束的单字维持原位置。
    check("tonm{space}", "狗");
    check("komb{space}", "侵");
    check("hofq{space}", "朵");
    check("hepi{space}", "豆蔻");
    check("aipg;", "淙");  // 演示、淙、泳帽：淙仍是二选。
    // 词频可跨单字；GB2312 最简码保持前三，不再强制旧配对关系。
    exact("alyw", {"法国人", "河南人", "泅", "湖南人", "欺人"});
    check("alyw'", "泅");
    exact("ofrm", {"那一日", "橹", "氇", "本日", "栢"});
    check("ofrm'", "氇");
    check("afin'", "泫");
    check("oavv'", "椹");
    check("yeyw'", "赅");
    check("fjsm{space}", "而不是");
    api->set_option(session, "extended_char", false);
    check("afin'", "泫");
    check("oavv'", "椹");
    check("ofrm'", "氇");
    check("yeyw'", "赅");
    api->set_option(session, "extended_char", true);
    // 无更短码的字保留原关系；有简码的全码后置，纯单字开关再隐藏词组。
    check("eiiu{space}", "慈");
    check("yjjw{space}", "身正不怕影子斜");
    check("yjjw{Control+Shift+D}{space}", "个");
    select("qingjian");
    if (api->get_option(session, "dz_ci")) throw std::runtime_error("Qingjian should default to mixed");
    if (api->get_option(session, "qj_heming")) throw std::runtime_error("Qingjian should default to Mingyu");
    if (api->get_option(session, "qj_jianci")) throw std::runtime_error("Qingjian should default to jianci off");
    check("i", "你");
    check("ie", "体");
    check("iw", "但");
    check("gsgs", "宝宝");
    check("gsgs{BackSpace}", "");
    check("qrj", "");
    api->set_option(session, "qj_jianci", true);
    check("qrj", "在一个");
    api->set_option(session, "qj_jianci", false);
    api->set_option(session, "dz_ci", true);
    check("gsgs", "");
    api->set_option(session, "dz_ci", false);
    check("drch", "");
    api->set_option(session, "extended_char", false);
    check("drch", "㐀");
    api->set_option(session, "extended_char", true);
    api->set_option(session, "chaifen", true);
    check("va", "清", "〔氵青 · vasq · 简va〕");
    api->set_option(session, "chaifen", false);
    check("`che", "車", "cch");
    api->set_option(session, "qj_heming", true);
    check("qch", "車");
    check("`che", "車", "qch");
    api->set_option(session, "qj_heming", false);
    check("=1+1", "1+1=2");
    check("'hello", "hellos");
    select("jaroomaji");
    check("nihon", "日本");
    std::cout << "PASS: five schemas, Qingjian/Tiger/Lansan switcher and character modes, phrase order, Flypy charset, reverse lookup and Unicode comments\n";
  } catch (const std::exception& error) {
    std::cerr << error.what() << '\n';
    result = 1;
  }
  api->destroy_session(session);
  api->finalize();
  return result;
}
