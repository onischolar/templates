#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body-real=has("body") and seq(s("body")).any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let mode=meta.at("attachment",default:"working")
  let working=mode=="working"
  let research=mode in ("","statement","working")
  let impact=mode in ("impact","working")
  let refs=mode in ("references","working")
  let english=not meta.lang.starts-with("zh")
  let lang=if english{"en"}else{"zh"}
  let heading-text(en,zh)=if english{en}else{zh}
  let bib-entries=slots.at("bib_entries",default:())
  let cite-targets=bib-entries.map(e=>label(e.target))
  set document(title:meta.title)
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:6pt,below:6pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:6pt,p.captions)
    }
    if p.note!=none{block(above:3pt,align(left,p.note))}
    p.footnotes
  })
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:if english{latin-serif}else{zh-serif},size:12pt,lang:lang,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:4pt,justify:false)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:7pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  // Citations in a separately uploaded statement cannot link to a different file.
  // Preserve the visible citation; normal internal cross-references remain links.
  show link:l=>if not refs and l.dest in cite-targets{l.body}else{l}
  let head(t)=heading(t,numbering:none,outlined:false)
  let statement()={
    head(heading-text([Research Project Statement],[研究計劃正文]))
    if not body-real and meta.title!=""{meta.title;parbreak()}
    if has("body"){s("body")}
    if has("timetable"){
      parbreak()
      head(heading-text([Project timetable / Gantt chart],[計劃時間表／甘特圖]))
      s("timetable")
    }
    if has("figures"){
      pagebreak(weak:true)
      parbreak()
      s("figures")
    }
  }
  if working{
    block(width:100%,align(center,emph(heading-text([Combined review draft — not for submission. Select each required attachment separately.],[完整核對稿，請勿提交。申請時請分別匯出所需附件。]))))
    if meta.title!=""{head(meta.title)}
    if not meta.is_blind and meta.authors.len()>0{
      meta.authors.map(a=>a.name).join(", ")
      parbreak()
    }
    if has("abstract"){head(heading-text([Project Abstract],[計劃摘要]));s("abstract")}
  }
  if research{statement()}
  if impact and (not working or has("impact")){
    if working{pagebreak(weak:true)}
    head(heading-text([Pathways to Impact Statement],[影響路徑說明]))
    if has("impact"){s("impact")}else if not working{s("body")}
  }
  if refs and (not working or has("bibliography") or has("bib_manual") or bib-entries.len()>0){
    if working{pagebreak(weak:true)}
    head(heading-text([References],[參考文獻]))
    if (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0){if s("bibliography") not in (none,"",[],[ ],()){render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:4pt)}else{s("bib_manual")}}
  }
  if mode in ("statement",) and slots.at("abstract", default: none) not in (none, "", [], [ ], ()) {
    let lang = meta.at("lang", default: "en-GB")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "此匯出件不包含摘要，提交前請切換至「合併備稿」查看並依申請規定處理。" }
      else if code == "zh" { "此导出件不包含摘要，提交前请切换至“合併備稿”查看并按申请规定处理。" }
      else if code == "ja" { "この出力には要約が含まれていません。提出前に「Combined working draft」へ切り替えて確認してください。" }
      else if code == "fr" { "Résumé ne figure pas dans cet export — choisissez Combined working draft pour le vérifier avant soumission." }
      else { "Abstract not included in this export — choose Combined working draft to review it before submission." }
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
  if mode in ("statement", "impact",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    omitted("References are submitted separately. Select “References” in the export options to create the reference list.", "参考文献需另交，请在导出选项中选择“参考文献”生成文献表。", "參考文獻須另行提交，請在匯出選項中選擇「參考文獻」產生文獻表。", "参考文献は別途提出します。出力設定で「References」を選択してください。", "Les références sont à fournir séparément. Sélectionnez « References » dans les options d’export pour créer la liste.")
  }
  if mode in ("statement",) and (has("impact")) {
    omitted("This section is submitted separately. Select “Pathways to Impact” in the export options to create it.", "此部分需另交，请在导出选项中选择“影响路径”生成。", "此部分須另行提交，請在匯出選項中選擇「影響路徑」產生。", "この部分は別途提出します。出力設定で「Pathways to Impact」を選択してください。", "Cette section est à fournir séparément. Sélectionnez « Pathways to Impact » dans les options d’export.")
  }
}
