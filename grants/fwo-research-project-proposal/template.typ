#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{[Project Outline]})
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:5pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:7pt,below:4pt)
  set figure(gap:7pt)
  show figure.caption:set text(size:11pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:3pt)
  show table.cell:set text(size:11pt)
  let typ=m("project_type",d:"junior")
  block(text(weight:"bold",[APPLICATION RESEARCH PROJECT (#typ)]))
  block(text(weight:"bold",[PROJECT OUTLINE (MAX. 10 A4 pages)]))
  let section(label,it)=if has(it){heading(level:1,label);it}
  section([Rationale and positioning with regard to the state-of-the-art],s("rationale"))
  section([Scientific research objectives.],s("objectives"))
  section([Research methodology and work plan.],if has(s("methodology")){s("methodology");if has(s("body")){parbreak();s("body")}}else{s("body")})
  if has(s("bibliography")){
    heading(level:1,[References])
    render-bib(s("bibliography"),size:11pt,leading:2pt,entry-spacing:5pt)
  }
}
