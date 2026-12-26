#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{[Research Plan]})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10.5pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:5.25pt,spacing:10.5pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:10.5pt,below:5.25pt,sticky:true)
  set figure(gap:7pt)
  show figure.caption:set text(size:10.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show table.cell:set par(leading:5.25pt,spacing:5.25pt)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(leading:5.25pt,spacing:5.25pt)
  if has(m("title")){block(text(size:12pt,weight:"bold",m("title")))}
  let sec(n,t,k)=if has(s(k)){heading(level:1,[#n #t]);s(k)}
  let summary-fields=(("summary-background",[Background]),("summary-aims",[Aims]),("summary-methods",[Methods]),("summary-results",[Results]),("summary-impact",[Impact]))
  if has(s("abstract")) or summary-fields.any(x=>has(s(x.first()))){
    heading(level:1,[1. Summary of the research plan])
    if has(s("abstract")){s("abstract")}
    for (k,t) in summary-fields {
      if has(s(k)){heading(level:2,t);s(k)}
    }
  }
  let plan=if has(s("research-plan")){s("research-plan");if has(s("body")){parbreak();s("body")}}else{s("body")}
  if ("state-of-research","own-research","research-plan","body","schedule","impact","career-development").any(k=>has(s(k))){
    heading(level:1,[2. Research project])
    let sub(n,t,part)=if has(part){heading(level:2,[#n #t]);part}
    sub("2.1.",[Current state of research in the field],s("state-of-research"))
    sub("2.2.",[Current state of own research and professional competences for the project],s("own-research"))
    sub("2.3.",[Detailed research plan],plan)
    sub("2.4.",[Schedule and milestones],s("schedule"))
    sub("2.5.",[Relevance and impact of the research],s("impact"))
    sub("2.6.",[Relevance for personal career development, including mentoring from the host],s("career-development"))
  }
  if has(s("bibliography")){
    pagebreak(weak:true)
    heading(level:1,[3. Bibliography])
    render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
  }
}
