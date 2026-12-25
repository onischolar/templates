#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

 show:oni-academic-defaults
 let m(k,d:"")={let a=meta.at(k,default:d);if a==none{d}else{a}}
 let s(k)={let a=slots.at(k,default:[]);if a==none{[]}else{a}}
 let blind=m("is_blind",d:false)
 let names=if blind{()}else{m("authors",d:()).map(a=>a.name)}
 let name=if names.len()>0{names.join(", ")}else{""}
 let title=m("title")
 let form=if m("kind",d:"dissertation")=="thesis"{"Thesis"}else{"Dissertation"}
 let degree=m("degree")
 let yr=m("graduation_year")
 let month=m("graduation_month")
 let advisor=if blind{""}else{m("advisor")}
 let near=15.6pt
 let one(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let two(c)={set par(first-line-indent:0pt,leading:near,spacing:near,justify:false);c}
 let flip()=pagebreak(weak:true)
 let centered(c)=block(width:100%,above:0pt,below:0pt,align(center,two(c)))
 let left-edge=if m("binding",d:false){108pt}else{72pt}
 let aw=540pt - left-edge
 let bytop=m("folio",d:"bottom")=="top"
 let pnum(n)=context {
  let a=counter(page).display(n)
  if bytop{align(right,a)}else{align(center,a)}
 }
 let folio-front=<uga-front>
 let folio-body=<uga-body>
 let topfolio(mark,fmt,first)=context align(right,numbering(fmt,here().page() - locate(mark).page() + first))
 let h(t,listed:true,old:none)=align(center,tagged-h(old,heading(level:1,numbering:none,outlined:listed,t)))
 let section(t,c,listed:true)={v(54pt);h(t,listed:listed);c;flip()}
 let lines(x)=x.split("\n").map(str.trim).filter(z=>z!="")
 set document(title:title,author:names)
 set page(paper:"us-letter",margin:(left:left-edge,right:72pt,top:72pt,bottom:72pt),header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),leading:near,spacing:near,justify:false)
 show link:set text(fill:black)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:near,below:near,sticky:true)
 v(54pt);centered(upper(title));v(near);centered([by])
 if name!=""{v(near);centered(upper(name))}
 if advisor!=""{v(near);centered([(Under the Direction of #advisor)])}
 v(near);h([ABSTRACT],listed:false)
 s("abstract")
 let keywords=m("keywords_list",d:())
 if keywords.len()>0{
  v(43.2pt)
  pad(left:36pt,grid(columns:(108pt,1fr),align:left+top,two([INDEX WORDS:]),two(keywords.join(", "))))
 }
 flip()
 v(54pt);centered(upper(title));v(43.2pt);centered([by])
 if name!=""{v(43.2pt);centered(upper(name))}
 if not blind{
  for a in lines(m("previous_degrees")){v(near);centered(a)}
 }
 v(1fr)
 centered([A #form Submitted to the Graduate Faculty of The University of Georgia in Partial Fulfillment of the Requirements for the Degree])
 if degree!=""{v(43.2pt);centered(upper(degree))}
 v(43.2pt);centered([ATHENS, GEORGIA])
 if yr!=""{v(near);centered(str(yr))}
 v(16pt);flip()
 if not blind and name!=""{
  v(1fr)
  centered([© #yr\ #name\ All Rights Reserved])
  v(84.8pt)
 }else{
  // The school reserves the copyright leaf as page ii, even though review omits its identifying line.
  v(1fr);centered([All Rights Reserved]);v(72pt)
 }
 flip()
 v(54pt);centered(upper(title));v(43.2pt);centered([by])
 if name!=""{v(43.2pt);centered(upper(name))}
 v(1fr)
 if not blind {
  let team=lines(m("committee")).filter(x=>x!=advisor).dedup()
  if advisor!="" or team.len()>0{
   let li=if team.len()>0{([Committee:],one(team.join(linebreak())),)}else{()}
   let pi=if advisor!=""{([Major Professor:],advisor,)}else{()}
   pad(left:aw*.5 - 18pt,grid(columns:(103pt,1fr),row-gutter:1.8pt,align:left+top,..(pi+li).map(one)))
  }
  v(1fr)
  two({
   [Electronic Version Approved:];linebreak()
   if m("dean")!=""{m("dean");linebreak()}
   if m("dean_role")!=""{m("dean_role");linebreak()}
   [The University of Georgia]
   if month!="" or yr!=""{linebreak();[#month #yr]}
  })
  v(12pt)
 }else{v(1fr)}
 flip()
 set page(numbering:"i",header:if bytop{topfolio(folio-front,"i",4)}else{none},footer:if bytop{none}else{pnum("i")},footer-descent:21.4pt)
 counter(page).update(4)
 [#metadata(none)#folio-front]
 if not blind and s("dedication")!=[]{section([DEDICATION],s("dedication"),listed:false)}
 if not blind and s("acknowledgements")!=[]{section([ACKNOWLEDGEMENTS],s("acknowledgements"))}
 if s("preface")!=[]{section([PREFACE],s("preface"))}
 let first(c)={
  let flat(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(flat).join()}else if c.has("body"){flat(c.body)}else{""}
  let parts=flat(c).split(". ")
  if parts.len()>1 {parts.first()+"."}else{c}
 }
 let entries(sel,depth:none,k:none)={
  align(right,one([Page]));v(near)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show outline.entry:e=>context{
   let el=e.element;let loc=el.location()
   let t=if k==table{first(el.caption.body)}else{e.body()}
   let body=[#t #box(width:1fr,repeat[.]) #e.page()]
   block(width:100%,above:0pt,below:7pt,breakable:false,one(link(loc,e.indented(e.prefix(),body))))
  }
  outline(title:none,target:sel,depth:depth,indent:12pt)
 }
 section([TABLE OF CONTENTS],entries(heading,depth:if m("contents_depth")=="section"{2}else{1}),listed:false)
 let fl(k,t)=context{
  let sel=figure.where(kind:k)
  if query(sel).any(x=>x.outlined){section(t,entries(sel,k:k))}
 }
 fl(table,[LIST OF TABLES]);fl(image,[LIST OF FIGURES])
 if not blind and s("ai-disclosure")!=[]{section([GENERATIVE AI USE DISCLOSURE],s("ai-disclosure"))}
 set page(numbering:"1",header:if bytop{topfolio(folio-body,"1",1)}else{none},footer:if bytop{none}else{pnum("1")},footer-descent:21.4pt)
 counter(page).update(1)
 [#metadata(none)#folio-body]
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 set figure(gap:8pt)
 set figure.caption(separator:[. ])
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,one(c)))
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(above:27.6pt,below:27.6pt,breakable:true)
 show figure.where(kind:image):f=>if f.placement==none{block(above:27.6pt,below:27.6pt,f)}else{f}
 show heading.where(level:2):f=>align(center,f)
 show heading.where(level:3):set text(weight:"bold")
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show quote.where(block:true):f=>one(f)
 let chapter-numbers=m("object_numbering",d:"chapter")=="chapter"
 let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
 let top(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
 let scoped(prefix,seq)={
  if chapter-numbers {
   counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
   set figure(numbering:n=>prefix+"."+str(n))
   set math.equation(numbering:n=>[(#prefix.#n)])
   seq.join()
  }else{set math.equation(numbering:"(1)");seq.join()}
 }
 let group(raw,appendix:false)={
  let all=seq(raw)
  let heads=all.enumerate().filter(x=>top(x.last())).map(x=>x.first())
  if heads.len()==0{
   if appendix{v(54pt);h([APPENDIX])}
   scoped(if appendix{"A"}else{"1"},all)
  }else{
   if not appendix and heads.first()>0{let before=all.slice(0,heads.first());if before.any(x=>x.func() not in (parbreak,[ ].func())){scoped("1",before)}}
   for (i,a) in heads.enumerate() {
    let z=heads.at(i+1,default:all.len())
    let t=all.at(a)
    let n=if appendix{numbering("A",i+1)}else{str(i+1)}
    flip();v(54pt)
    let intro=if appendix and i==0 and a>0{all.slice(0,a)}else{()}
    let anchor=intro.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor}
    h(if appendix {[APPENDIX #n: #t.body]}else{[CHAPTER #n #t.body]},old:t)
    for q in (if anchored{intro.slice(0,-1)}else{intro}){q}
    scoped(n,all.slice(a+1,z))
   }
  }
 }
 group(s("body"))
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  flip();v(54pt);h([REFERENCES]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if s("appendix")!=[]{flip();group(s("appendix"),appendix:true)}
 for (k,t) in (("glossary",[GLOSSARY]),("index",[INDEX]),("biography",[VITA])){
  if s(k)!=[]{flip();v(54pt);h(t);s(k)}
 }
}
