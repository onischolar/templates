#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let src(k)=slots.at(k,default:[])
  let present(k)=has(src(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let attachment=meta.at("attachment",default:"working")
  let title=meta.at("title",default:"")
  let bib=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  set document(title:if has(title){title}else{"NIH Research Plan Attachments"},author:())
  set page(paper:"us-letter",margin:.5in,numbering:none,header:none,footer:none)
  set text(font:latin-sans,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show link:set text(fill:black)
  set table(align:left+top)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set figure(gap:7pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,{
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
    it
  }))
  show footnote.entry:it=>{
    set text(size:11pt)
    set par(leading:3pt,first-line-indent:0pt)
    it
  }
  let section(k,c)=if present(k){
    if not seq(src(k)).any(major){heading(level:1,numbering:none,c)}
    src(k)
  }
  let heading-line(c)=heading(level:1,numbering:none,c)
  let refs()=if bib{
    heading-line([Bibliography & References Cited])
    if present("bibliography"){render-bib(src("bibliography"),size:12pt,leading:3pt,entry-spacing:6pt)}else{src("bib_manual")}
  }
  if attachment=="references"{
    if bib{refs()}else if has(title){strong(title)}
  }else if attachment=="r15-resources"{
    if has(title){block(width:100%,sticky:true,below:8pt,strong(title))}
    heading-line([Facilities & Other Resources])
    section("student-profile",[Student profile and outcomes])
    section("research-opportunities",[Student research opportunities])
    section("institution-characteristics",[Institutional characteristics])
    section("environment-impact",[Impact on the institutional research environment])
    section("institution-resources",[Available resources])
    section("other-sites",[Other performance sites and access])
    if present("body"){src("body")}
  }else if attachment=="aims"{
    if present("specific-aims"){
      section("specific-aims",[Specific Aims])
    }else if present("abstract") or present("body"){
      if has(title){block(width:100%,sticky:true,below:8pt,strong(title))}
      heading-line([Specific Aims])
      if present("abstract"){src("abstract")}
      if present("body"){src("body")}
    }else if has(title){strong(title)}
  }else{
    if attachment=="working"{block(width:100%,align(center,emph[Combined review draft — not for submission. Select the appropriate separate attachment when applying.]))}
    if has(title){block(width:100%,sticky:true,below:8pt,strong(title))}
    if attachment=="working"{section("specific-aims",[Specific Aims])}
    if present("abstract"){src("abstract")}
    if present("introduction"){src("introduction")}
    section("significance",[Significance])
    section("innovation",[Innovation])
    section("approach",[Approach])
    if attachment in ("r15-strategy","working"){
      section("student-participation",[Student participation in research])
      section("supervision",[Research supervision])
      section("safety",[Laboratory safety])
    }
    if present("body"){src("body")}
    if present("conclusion"){src("conclusion")}
    if present("appendix"){src("appendix")}
    if attachment=="working" {
      section("student-profile",[Student profile and outcomes])
      section("research-opportunities",[Student research opportunities])
      section("institution-characteristics",[Institutional characteristics])
      section("environment-impact",[Impact on the institutional research environment])
      section("institution-resources",[Available resources])
      section("other-sites",[Other performance sites and access])
      refs()
    }
  }
  if attachment in ("strategy", "aims", "r15-strategy", "r15-resources",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「參考文獻」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“参考文献”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « Bibliography & References Cited » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「Bibliography & References Cited」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “Bibliography & References Cited” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
