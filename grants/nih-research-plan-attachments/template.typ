#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let src(k)=slots.at(k,default:[])
  let present(k)=has(src(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let attachment=meta.at("attachment",default:"strategy")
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
  show link:it=>if type(it.dest)==str{it.body}else{it}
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
  if attachment=="references"{
    if bib{
      heading-line([Bibliography & References Cited])
      render-bib(src("bibliography"),size:12pt,leading:3pt,entry-spacing:6pt)
    }else if has(title){strong(title)}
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
    if has(title){block(width:100%,sticky:true,below:8pt,strong(title))}
    if present("abstract"){src("abstract")}
    if present("introduction"){src("introduction")}
    section("significance",[Significance])
    section("innovation",[Innovation])
    section("approach",[Approach])
    if attachment=="r15-strategy"{
      section("student-participation",[Student participation in research])
      section("supervision",[Research supervision])
      section("safety",[Laboratory safety])
    }
    if present("body"){src("body")}
    if present("conclusion"){src("conclusion")}
    if present("appendix"){src("appendix")}
  }
}
