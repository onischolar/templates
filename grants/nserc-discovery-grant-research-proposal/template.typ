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
  set heading(numbering:none,bookmarked:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show link:it=>it.body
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
    if not seq(src(k)).any(major){heading(level:1,numbering:none,bookmarked:false,c)}
    src(k)
  }
  let review-note=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){[完整核對稿，請勿提交。申請時請分別匯出所需附件。]}
    else if meta.at("lang_code",default:"en")=="zh"{[完整核对稿，请勿提交。申请时请分别导出所需附件。]}
    else if meta.at("lang_code",default:"en")=="fr"{[Brouillon de vérification — ne pas soumettre. Exportez séparément les pièces requises pour la demande.]}
    else{[Combined review draft — not for submission. Select the appropriate separate attachment when applying.]}
  let print-refs()=if bib{
    heading(level:1,numbering:none,bookmarked:false,tr([List of references],[Liste de références]))
    if present("bibliography"){render-bib(src("bibliography"),size:12pt,leading:2pt,entry-spacing:5pt)}else{src("bib_manual")}
  }
  if part=="references"{
    if bib{print-refs()}else if has(title){strong(title)}
  }else if part=="budget"{
    if present("budget-justification"){
      section("budget-justification",tr([Budget justification],[Justification du budget]))
    }else if present("body"){
      heading(level:1,numbering:none,bookmarked:false,tr([Budget justification],[Justification du budget]))
      src("body")
    }else if has(title){strong(title)}
  }else if part=="french-supplement"{
    if present("french-supplement"){
      src("french-supplement")
    }else if present("body"){src("body")}
    else if has(title){strong(title)}
  }else{
    if part=="working"{block(width:100%,align(center,emph(review-note)))}
    if has(title){block(width:100%,sticky:true,below:8pt,strong(title))}
    if present("abstract"){src("abstract")}
    section("recent-progress",tr([Recent progress],[Progrès réalisés récemment]))
    section("objectives",tr([Objectives],[Objectifs]))
    section("literature-review",tr([Literature review],[Revue de la littérature]))
    section("methodology",tr([Methodology],[Méthodologie]))
    section("impact",tr([Impact],[Incidence]))
    if present("introduction"){src("introduction")}
    if present("body"){src("body")}
    if present("conclusion"){src("conclusion")}
    if present("appendix"){src("appendix")}
    if part=="working"{
      section("budget-justification",tr([Budget justification],[Justification du budget]))
      section("french-supplement",tr([French supplement],[Supplément en français]))
      print-refs()
    }
  }
  if part in ("proposal", "budget", "french-supplement",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en-CA")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「參考文獻」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“参考文献”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « List of references » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「List of references」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “List of references” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
