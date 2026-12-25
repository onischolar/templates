#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let src(k)=slots.at(k,default:[])
  let present(k)=has(src(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let part=meta.at("attachment",default:"description")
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
  if part=="references"{
    if bib{
      heading(level:1,numbering:none,tr([List of references or bibliography],[Liste des références ou bibliographie]))
      render-bib(src("bibliography"),size:12pt,leading:2pt,entry-spacing:5pt)
    }else if has(title){strong(title)}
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
    if has(title){block(width:100%,sticky:true,below:8pt,strong(title))}
    section("objectives",tr([Objectives],[Objectifs]))
    section("context",tr([Context (including literature review and theoretical approach)],[Contexte (y compris la revue de littérature et l’approche théorique)]))
    section("methodology",tr([Methodology],[Méthodologie]))
    if present("introduction"){src("introduction")}
    if present("body"){src("body")}
    if present("conclusion"){src("conclusion")}
    if present("appendix"){src("appendix")}
  }
}
