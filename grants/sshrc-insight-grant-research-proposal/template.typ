#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let src(k)=slots.at(k,default:[])
  let present(k)=has(src(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let part=meta.at("attachment",default:"working")
  let title=meta.at("title",default:"")
  let lng=meta.at("lang",default:"en-CA").split("-").first()
  let fr=lng=="fr"
  let tr(en,fr-text)=if fr{fr-text}else{en}
  let bib=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  set document(title:title,author:())
  set page(paper:"us-letter",margin:.75in,numbering:none,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,fill:black,lang:lng,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:5pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show link:set text(fill:black)
  set table(align:left+top)
  show table.cell:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set figure(gap:7pt)
  show figure:set block(above:5pt,below:5pt)
  show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,{
    set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
    it
  }))
  show footnote.entry:it=>{
    set text(size:12pt)
    set par(leading:2pt,first-line-indent:0pt)
    it
  }
  let section(k,c)=if present(k){
    if not seq(src(k)).any(major){heading(level:1,numbering:none,c)}
    src(k)
  }
  let standalone(k,c)={
    if present(k){section(k,c)}
    else if present("body"){heading(level:1,numbering:none,c);src("body")}
    else if has(title){strong(title)}
  }
  let review-note=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){[完整核對稿，請勿提交。申請時請分別匯出所需附件。]}
    else if meta.at("lang_code",default:"en")=="zh"{[完整核对稿，请勿提交。申请时请分别导出所需附件。]}
    else if meta.at("lang_code",default:"en")=="fr"{[Brouillon de vérification — ne pas soumettre. Exportez séparément les pièces requises pour la demande.]}
    else{[Combined review draft — not for submission. Select the appropriate separate attachment when applying.]}
  let print-refs()=if bib{
    heading(level:1,numbering:none,tr([List of references or bibliography],[Liste des références ou bibliographie]))
    if present("bibliography"){render-bib(src("bibliography"),size:12pt,leading:2pt,entry-spacing:5pt)}else{src("bib_manual")}
  }
  if part=="references"{
    if bib{print-refs()}else if has(title){strong(title)}
  }else if part=="summary"{
    standalone("abstract",tr([Summary of proposal],[Résumé de la proposition]))
  }else if part=="mobilization"{
    standalone("knowledge-mobilization",tr([Knowledge mobilization plan],[Plan de mobilisation des connaissances]))
  }else if part=="budget"{
    standalone("budget-justification",tr([Budget justification],[Justification du budget]))
  }else if part=="team"{
    if ("research-team","previous-output","student-training","body").any(present){
      heading(level:1,numbering:none,tr([Research team, previous output and student training],[Équipe de recherche, résultats les plus récents et formation des étudiantes et étudiants]))
      section("research-team",tr([A. Description of the research team],[A. Description de l’équipe de recherche]))
      section("previous-output",tr([B. Description of previous and ongoing research results],[B. Description des résultats de recherche les plus récents ou en cours]))
      section("student-training",tr([C. Description of proposed student training strategies],[C. Description des stratégies proposées de formation des étudiantes et étudiants]))
      if present("body"){src("body")}
    }else if has(title){strong(title)}
  }else{
    if part=="working"{block(width:100%,align(center,emph(review-note)))}
    if has(title){block(width:100%,sticky:true,below:8pt,strong(title))}
    section("objectives",tr([Objectives],[Objectifs]))
    section("context",tr([Context (including literature review and theoretical approach)],[Contexte (y compris la revue de littérature et l’approche théorique)]))
    section("methodology",tr([Methodology],[Méthodologie]))
    if present("introduction"){src("introduction")}
    if present("body"){src("body")}
    if present("conclusion"){src("conclusion")}
    if present("appendix"){src("appendix")}
    if part=="working"{
      section("abstract",tr([Summary of proposal],[Résumé de la proposition]))
      section("knowledge-mobilization",tr([Knowledge mobilization plan],[Plan de mobilisation des connaissances]))
      section("research-team",tr([A. Description of the research team],[A. Description de l’équipe de recherche]))
      section("previous-output",tr([B. Description of previous and ongoing research results],[B. Résultats de recherche récents ou en cours]))
      section("student-training",tr([C. Description of proposed student training strategies],[C. Stratégies proposées de formation]))
      section("budget-justification",tr([Budget justification],[Justification du budget]))
      print-refs()
    }
  }
  if part in ("description",) and slots.at("abstract", default: none) not in (none, "", [], [ ], ()) {
    let lang = meta.at("lang", default: "en-CA")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "此匯出件不包含摘要，提交前請切換至「摘要備稿」查看並依申請規定處理。" }
      else if code == "zh" { "此导出件不包含摘要，提交前请切换至“摘要草稿”查看并按申请规定处理。" }
      else if code == "ja" { "この出力には要約が含まれていません。提出前に「Summary draft」へ切り替えて確認してください。" }
      else if code == "fr" { "Résumé ne figure pas dans cet export — choisissez Summary draft pour le vérifier avant soumission." }
      else { "Abstract not included in this export — choose Summary draft to review it before submission." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,breakable:true,text(weight:"bold",notice))
  }
  let omitted(msg, cn, tw, ja, fr) = {
    let lang = meta.at("lang", default: "en")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
      else if code == "zh" { cn }
      else if code == "ja" { ja }
      else if code == "fr" { fr }
      else { msg }
    block(width: 100%, above: 5pt, below: 3pt, inset: 5pt, stroke: .5pt, text(notice))
  }
  if part in ("description", "summary", "mobilization", "team", "budget",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    omitted("References are submitted separately. Select “List of references or bibliography” in the export options to create the reference list.", "参考文献需另交，请在导出选项中选择“参考文献”生成文献表。", "參考文獻須另行提交，請在匯出選項中選擇「參考文獻」產生文獻表。", "参考文献は別途提出します。出力設定で「List of references or bibliography」を選択してください。", "Les références sont à fournir séparément. Sélectionnez « List of references or bibliography » dans les options d’export pour créer la liste.")
  }
  if part in ("description",) and (present("knowledge-mobilization")) {
    omitted("This section is submitted separately. Select “Knowledge mobilization plan” in the export options to create it.", "此部分需另交，请在导出选项中选择“知识推广计划”生成。", "此部分須另行提交，請在匯出選項中選擇「知識推廣計畫」產生。", "この部分は別途提出します。出力設定で「Knowledge mobilization plan」を選択してください。", "Cette section est à fournir séparément. Sélectionnez « Knowledge mobilization plan » dans les options d’export.")
  }
  if part in ("description",) and (("research-team","previous-output","student-training").any(present)) {
    omitted("This section is submitted separately. Select “Research team and training” in the export options to create it.", "此部分需另交，请在导出选项中选择“研究团队与培养”生成。", "此部分須另行提交，請在匯出選項中選擇「研究團隊與培養」產生。", "この部分は別途提出します。出力設定で「Research team and training」を選択してください。", "Cette section est à fournir séparément. Sélectionnez « Research team and training » dans les options d’export.")
  }
  if part in ("description",) and (present("budget-justification")) {
    omitted("This section is submitted separately. Select “Budget justification” in the export options to create it.", "此部分需另交，请在导出选项中选择“预算说明”生成。", "此部分須另行提交，請在匯出選項中選擇「預算說明」產生。", "この部分は別途提出します。出力設定で「Budget justification」を選択してください。", "Cette section est à fournir séparément. Sélectionnez « Budget justification » dans les options d’export.")
  }
}
