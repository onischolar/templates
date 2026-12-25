#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none {d}else{x}}
  let s(k)=slots.at(k,default:[])
  let blind=m("is_blind",d:false)
  let names=if blind {()}else{m("authors",d:()).map(a=>a.name)}
  let author=names.join(", ")
  let title=m("title")
  let form=m("kind",d:"dissertation")
  let chair=if blind {""}else{m("chair")}
  let members=if blind {()}else{m("committee").split("\n").map(str.trim).filter(x=>x!="")}
  let ok=m("approvals_confirmed",d:false)
  let date=m("graduation")
  let year=if m("copyright_year")!="" {m("copyright_year")}else{date.split(" ").last(default:"")}
  let flipped()=pagebreak(weak:true)
  let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt);c}
  let flat(c)={set par(first-line-indent:0pt);c}
  let row(c)=block(width:100%,above:0pt,below:0pt,align(center,single(c)))
  set document(title:title,author:names)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",binding:left,margin:(inside:1.5in,outside:1in,top:1in,bottom:1in),header:none,footer:none)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:2):h=>align(center,h)
  show heading.where(level:3):h=>underline(h)
  show heading.where(level:4):h=>pad(left:36pt,underline(h))
  v(89.2pt)
  row(upper(title));v(15.6pt);row([by]);v(15.6pt);row(author)
  v(1fr)
  row(flat({set par(leading:15.6pt,spacing:15.6pt);[A #form\ submitted in partial fulfillment\ of the requirements for the degree of\ #m("degree")\ Boise State University]}))
  v(39.6pt);row(date);v(3pt)
  flipped()
  if not blind and author not in (none, "") {
    v(1fr);row([© #year]);v(15.6pt);row(author);v(15.6pt);row([ALL RIGHTS RESERVED]);v(20pt)
    flipped()
  }
  {
    row(text(size:14pt,weight:"bold",[BOISE STATE UNIVERSITY GRADUATE COLLEGE]))
    v(26.1pt)
    row(text(size:14pt,weight:"bold",[DEFENSE COMMITTEE AND FINAL READING APPROVALS]))
    v(24.2pt)
    row([of the #form submitted by]);v(25.8pt);row(author);v(25.8pt)
    single({
      grid(columns:(2in,1fr),column-gutter:0pt,row-gutter:12pt,align:left+top,
        [#if form=="thesis" { [Thesis] } else { [Dissertation] } Title:],title,
        [Date of Final Oral Examination:],if blind {[]}else{m("defense_date") })
      if ok and not blind and author not in (none, "") and chair!="" {
        v(13.8pt)
        [The following individuals read and discussed the #form submitted by student #author, and they evaluated the student’s presentation and response to questions during the final oral examination. They found that the student passed the final oral examination.]
      }
      if chair!="" or members.len()>0 {
        v(13.8pt)
        grid(columns:(1fr,1fr),column-gutter:0pt,row-gutter:13.8pt,align:left+top,
          ..if chair!="" {(chair,[Chair, Supervisory Committee])}else{()},
          ..members.map(x=>(x,[Member, Supervisory Committee])).flatten())
      }
      if ok and not blind and chair!="" {
        v(13.8pt)
        [The final reading approval of the #form was granted by #chair, Chair of the Supervisory Committee. The #form was approved by the Graduate College.]
      }
    })
  }
  flipped()
  let folio(fmt)=context {
    let origin=locate(if fmt=="i" {<b-roman>}else{<b-arabic>})
    let n=here().page() - origin.page()+if fmt=="i"{4}else{1}
    numbering(fmt,n)
  }
  let front-footer=context {
    let a=if calc.rem(here().page(),2)==1 {-18pt}else{18pt}
    align(center,move(dx:a,folio("i")))
  }
  set page(numbering:"i",footer:front-footer,footer-descent:21.4pt)
  counter(page).update(4)
  [#metadata(none) <b-roman>]
  let front-head(c,listed:true)={
    v(72pt)
    align(center,heading(level:1,numbering:none,outlined:listed,c))
  }
  let front(t,c,listed:true)={front-head(t,listed:listed);c;flipped()}
  if not blind and s("dedication")!=[]{front([DEDICATION],s("dedication"))}
  if not blind and s("acknowledgements")!=[]{front([ACKNOWLEDGMENTS],s("acknowledgements"))}
  if not blind and s("ai-disclosure")!=[]{front([AI USE DISCLOSURE STATEMENT],s("ai-disclosure"))}
  front([ABSTRACT],if m("abstract_spacing")=="single"{single(s("abstract"))}else{s("abstract")})
  let outlines(target, depth:4)={
    show outline.entry:i=>block(width:100%,above:0pt,below:15.6pt,breakable:false,single(i))
    outline(title:none,target:target,depth:depth,indent:36pt)
  }
  front([TABLE OF CONTENTS],{ v(13.8pt);outlines(heading.where(outlined:true)) },listed:false)
  context {
    let tb=figure.where(kind:table)
    let fg=figure.where(kind:image)
    if query(tb).any(f=>f.outlined){front([LIST OF TABLES],{v(13.8pt);outlines(tb,depth:none)})}
    if query(fg).any(f=>f.outlined){front([LIST OF FIGURES],{v(13.8pt);outlines(fg,depth:none)})}
  }
  if s("abbreviations")!=[]{front([LIST OF ABBREVIATIONS],s("abbreviations"))}
  if s("symbols")!=[]{front([LIST OF SYMBOLS],s("symbols"))}
  let top-folio=m("body_folio")=="top"
  set page(numbering:"1",footer:if top-folio {none}else{context{
    let a=if calc.rem(here().page(),2)==1 {-18pt}else{18pt}
    align(center,move(dx:a,folio("1")))
  }},header:if top-folio{context align(right,folio("1"))}else{none},header-ascent:24.8pt)
  counter(page).update(1)
  [#metadata(none) <b-arabic>]
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set figure(gap:8pt)
  set figure.caption(separator:h(36pt))
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(if c.kind==table{left}else{center},single(strong(c))))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):f=>context{
    if f.placement==none {block(above:27.6pt,below:27.6pt,f)}
    else {set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
  }
  {
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1 {[CHAPTER #("ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT","NINE","TEN","ELEVEN","TWELVE","THIRTEEN","FOURTEEN","FIFTEEN","SIXTEEN","SEVENTEEN","EIGHTEEN","NINETEEN","TWENTY").at(a.first() - 1, default:str(a.first())):]}else{[]}
    })
    counter(heading).update(0)
    show heading.where(level:1):h=>{flipped();v(72pt);align(center,upper(h))}
    s("body")
  }
  if (slots.at("bibliography", default: none) not in (none, [], [ ])){
    flipped();front-head([REFERENCES]);flat(render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt))
  }
  if s("appendix")!=[]{
    flipped()
    set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1 {[APPENDIX #numbering("A",a.first()):]}else{[]}})
    counter(heading).update(0)
    show heading.where(level:1):h=>{flipped();v(72pt);align(center,upper(h))}
    let doc=s("appendix")
    let xs=if doc.func()==[].func(){doc.children}else{(doc,)}
    let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
    let k=xs.position(root)
    if k==none{heading([]);xs.join()}
    else if k>0{
      let pre=xs.slice(0,k)
      let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
      (anchor+(xs.at(k),)+pre+xs.slice(k+1)).join()
    }else{xs.join()}
  }
}
